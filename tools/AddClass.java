import com.jpexs.decompiler.flash.SWF;
import com.jpexs.decompiler.flash.abc.ABC;
import com.jpexs.decompiler.flash.abc.avm2.AVM2ConstantPool;
import com.jpexs.decompiler.flash.abc.avm2.parser.script.ActionScript3Parser;
import com.jpexs.decompiler.flash.abc.types.InstanceInfo;
import com.jpexs.decompiler.flash.abc.types.Multiname;
import com.jpexs.decompiler.flash.abc.types.Namespace;
import com.jpexs.decompiler.flash.configuration.Configuration;
import com.jpexs.decompiler.flash.tags.ABCContainerTag;
import com.jpexs.decompiler.flash.tags.Tag;
import java.io.FileInputStream;
import java.io.OutputStream;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.LinkOption;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;
import java.nio.file.attribute.PosixFilePermissions;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

/**
 * Adds a new AS3 class to the SWF's single ABC, the same way FFDec's GUI
 * "Add class" action does (ActionScript3Parser.addScript on the existing ABC).
 *
 * Fails without writing anything unless the ABC ends up with exactly one new
 * class definition (not an interface) that it didn't already contain. File-
 * private helper classes count as definitions.
 *
 * The output must be a new path or an existing regular file; symlinks and
 * special files are refused. It is written to a temporary file next to it
 * and moved into place, so a failed save never leaves a partial file. A new
 * output is requested as rw-r--r--, subject to the umask and any default
 * ACL. Replacing an existing output copies its nine rwx permission bits
 * (not setuid/setgid/sticky bits or ACL entries); the staged file stays
 * owner-only until then. Assumes nothing else changes the output path while
 * it runs.
 *
 * usage: AddClass <playerglobal.swc> <in.swf> <Class.as> <out.swf>
 */
public class AddClass {
    private static final String USAGE = "usage: AddClass <playerglobal.swc> <in.swf> <Class.as> <out.swf>";

    /** One ABC class or interface definition; {@code id} is its namespace kind, namespace name, private index and local name. */
    private static final class Definition {
        final List<Object> id;
        final boolean isInterface;

        Definition(List<Object> id, boolean isInterface) {
            this.id = id;
            this.isInterface = isInterface;
        }

        @Override
        public boolean equals(Object o) {
            return o instanceof Definition && ((Definition) o).id.equals(id) && ((Definition) o).isInterface == isInterface;
        }

        @Override
        public int hashCode() {
            return id.hashCode() * 31 + (isInterface ? 1 : 0);
        }

        @Override
        public String toString() {
            return (isInterface ? "interface " : "class ") + Namespace.kindToStr((Integer) id.get(0))
                    + " \"" + id.get(1) + "\" " + id.get(3);
        }
    }

    public static void main(String[] args) throws Exception {
        if (args.length != 4) {
            System.err.println(USAGE);
            System.exit(2);
        }
        Path out = Path.of(args[3]).toAbsolutePath();
        if (Files.exists(out, LinkOption.NOFOLLOW_LINKS) && !Files.isRegularFile(out, LinkOption.NOFOLLOW_LINKS)) {
            fail(out + " must be a new path or a regular file, not a symlink, directory or special file");
        }
        Configuration.playerLibLocation.set(args[0]);
        SWF swf;
        try (FileInputStream in = new FileInputStream(args[1])) {
            swf = new SWF(in, false);
        }
        if (swf.getAbcList().size() != 1) {
            throw new IllegalStateException("expected exactly one ABC container, got " + swf.getAbcList().size());
        }
        ABCContainerTag container = swf.getAbcList().get(0);
        ABC abc = container.getABC();
        Path src = Path.of(args[2]);
        String source = Files.readString(src, StandardCharsets.UTF_8);

        List<Definition> before = definitions(abc);
        swf.getAbcIndex().selectAbc(abc);
        ActionScript3Parser parser = new ActionScript3Parser(swf.getAbcIndex());
        parser.addScript(source, src.getFileName().toString(), 0, 0, swf.getDocumentClass(), abc);
        ((Tag) container).setModified(true);
        swf.clearAllCache();
        swf.setModified(true);
        Definition added = singleAddedClass(before, definitions(abc), src);

        write(swf, out);
        System.out.println("added " + added + " from " + src.getFileName() + " -> " + args[3]);
    }

    /**
     * Every class and interface definition in the ABC. Private namespaces are
     * distinct per constant-pool entry, so their id carries the namespace
     * index; the indices of existing entries don't change when a script is
     * appended. Other kinds use -1 there.
     */
    private static List<Definition> definitions(ABC abc) {
        AVM2ConstantPool pool = abc.constants;
        List<Definition> defs = new ArrayList<>();
        for (InstanceInfo info : abc.instance_info) {
            Multiname name = pool.getMultiname(info.name_index);
            Namespace ns = name.getNamespace(pool);
            int privateIndex = ns.kind == Namespace.KIND_PRIVATE ? name.namespace_index : -1;
            List<Object> id = Arrays.asList(ns.kind, ns.getRawName(pool), privateIndex, pool.getString(name.name_index));
            defs.add(new Definition(id, info.isInterface()));
        }
        return defs;
    }

    /** Returns the one class the add introduced, or exits with an error. */
    private static Definition singleAddedClass(List<Definition> before, List<Definition> after, Path src) {
        List<Definition> added = new ArrayList<>(after);
        for (Definition def : before) {
            added.remove(def);
        }
        if (after.size() != before.size() + 1 || added.size() != 1) {
            fail(src + " must define exactly one new class; definitions went from "
                    + before.size() + " to " + after.size() + ", new entries: " + added);
        }
        Definition def = added.get(0);
        if (def.isInterface) {
            fail(src + " defines " + def + ", not a class");
        }
        for (Definition existing : before) {
            if (existing.id.equals(def.id)) {
                fail(def + " from " + src + " already exists in the SWF");
            }
        }
        return def;
    }

    /** Saves through a sibling temporary file so a failed save leaves the output untouched. */
    private static void write(SWF swf, Path out) throws Exception {
        boolean replacing = Files.exists(out, LinkOption.NOFOLLOW_LINKS);
        Path tmp = null;
        if (!replacing) {
            try {
                tmp = Files.createTempFile(out.getParent(), ".AddClass-", ".tmp",
                        PosixFilePermissions.asFileAttribute(PosixFilePermissions.fromString("rw-r--r--")));
            } catch (UnsupportedOperationException e) {
                // Not a POSIX filesystem; fall through to the default temporary file.
            }
        }
        if (tmp == null) {
            // Replacing: stay owner-only (createTempFile's default) until the old mode bits are copied over.
            tmp = Files.createTempFile(out.getParent(), ".AddClass-", ".tmp");
        }
        try {
            try (OutputStream os = Files.newOutputStream(tmp)) {
                swf.saveTo(os);
            }
            if (replacing) {
                try {
                    Files.setPosixFilePermissions(tmp, Files.getPosixFilePermissions(out, LinkOption.NOFOLLOW_LINKS));
                } catch (UnsupportedOperationException e) {
                    // Not a POSIX filesystem; keep the temporary file's permissions.
                }
            }
            Files.move(tmp, out, StandardCopyOption.REPLACE_EXISTING, StandardCopyOption.ATOMIC_MOVE);
        } finally {
            Files.deleteIfExists(tmp);
        }
    }

    private static void fail(String message) {
        System.err.println("AddClass: " + message + ". Nothing was written.");
        System.exit(1);
    }
}
