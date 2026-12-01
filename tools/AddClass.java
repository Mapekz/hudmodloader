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
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;
import java.nio.file.attribute.PosixFilePermission;
import java.nio.file.attribute.PosixFilePermissions;
import java.util.ArrayList;
import java.util.List;
import java.util.Set;

/**
 * Adds a new AS3 class to the SWF's single ABC, the same way FFDec's GUI
 * "Add class" action does (ActionScript3Parser.addScript on the existing ABC).
 *
 * Fails without writing anything unless the ABC ends up with exactly one new
 * class definition (not an interface) that it didn't already contain. File-
 * private helper classes count as definitions. The output is written to a
 * temporary file next to it and moved into place, so a failed save never
 * leaves a partial file at the output path. An existing output keeps its
 * permissions; a symlink at the output path is written through.
 *
 * usage: AddClass <playerglobal.swc> <in.swf> <Class.as> <out.swf>
 */
public class AddClass {
    private static final String USAGE = "usage: AddClass <playerglobal.swc> <in.swf> <Class.as> <out.swf>";

    private record Definition(String key, boolean isInterface) {}

    public static void main(String[] args) throws Exception {
        if (args.length != 4) {
            System.err.println(USAGE);
            System.exit(2);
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
        String added = singleAddedClass(before, definitions(abc), src);

        write(swf, Path.of(args[3]));
        System.out.println("added " + added + " from " + src.getFileName() + " -> " + args[3]);
    }

    /**
     * Every class and interface definition in the ABC, keyed by namespace kind,
     * namespace name and local name. Private namespaces are distinct per
     * constant-pool entry, so their key also carries the namespace index; the
     * indices of existing entries don't change when a script is appended.
     */
    private static List<Definition> definitions(ABC abc) {
        AVM2ConstantPool pool = abc.constants;
        List<Definition> defs = new ArrayList<>();
        for (InstanceInfo info : abc.instance_info) {
            Multiname name = pool.getMultiname(info.name_index);
            Namespace ns = name.getNamespace(pool);
            String key = ns.getKindStr() + ":" + ns.getRawName(pool)
                    + (ns.kind == Namespace.KIND_PRIVATE ? "#" + name.namespace_index : "")
                    + "::" + pool.getString(name.name_index);
            defs.add(new Definition(key, info.isInterface()));
        }
        return defs;
    }

    /** Returns the one class the add introduced, or exits with an error. */
    private static String singleAddedClass(List<Definition> before, List<Definition> after, Path src) {
        List<Definition> added = new ArrayList<>(after);
        for (Definition def : before) {
            added.remove(def);
        }
        if (after.size() != before.size() + 1 || added.size() != 1) {
            fail(src + " must define exactly one new class; definitions went from "
                    + before.size() + " to " + after.size() + ", new entries: " + added);
        }
        Definition def = added.get(0);
        if (def.isInterface()) {
            fail(src + " defines interface " + def.key() + ", not a class");
        }
        for (Definition existing : before) {
            if (existing.key().equals(def.key())) {
                fail("class " + def.key() + " from " + src + " already exists in the SWF");
            }
        }
        return def.key();
    }

    /** Saves through a sibling temporary file so a failed save leaves the output untouched. */
    private static void write(SWF swf, Path requested) throws Exception {
        Path out = Files.isSymbolicLink(requested) ? requested.toRealPath() : requested.toAbsolutePath();
        Path tmp = Files.createTempFile(out.getParent(), ".AddClass-", ".tmp");
        try {
            try (OutputStream os = Files.newOutputStream(tmp)) {
                swf.saveTo(os);
            }
            try {
                Set<PosixFilePermission> perms = Files.exists(out)
                        ? Files.getPosixFilePermissions(out)
                        : PosixFilePermissions.fromString("rw-r--r--");
                Files.setPosixFilePermissions(tmp, perms);
            } catch (UnsupportedOperationException e) {
                // Not a POSIX filesystem; keep the temporary file's default permissions.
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
