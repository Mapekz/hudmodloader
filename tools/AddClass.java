import com.jpexs.decompiler.flash.SWF;
import com.jpexs.decompiler.flash.abc.ABC;
import com.jpexs.decompiler.flash.abc.ScriptPack;
import com.jpexs.decompiler.flash.abc.avm2.parser.script.ActionScript3Parser;
import com.jpexs.decompiler.flash.abc.types.traits.Trait;
import com.jpexs.decompiler.flash.configuration.Configuration;
import com.jpexs.decompiler.flash.tags.ABCContainerTag;
import com.jpexs.decompiler.flash.tags.Tag;
import java.io.FileInputStream;
import java.io.OutputStream;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

/**
 * Adds a new AS3 class to the SWF's single ABC, the same way FFDec's GUI
 * "Add class" action does (ActionScript3Parser.addScript on the existing ABC).
 *
 * Fails without writing anything unless the SWF ends up with exactly one new
 * class that it didn't already contain. The output is written to a temporary
 * file next to it and moved into place, so a failed save never leaves a
 * partial file at the output path.
 *
 * usage: AddClass <playerglobal.swc> <in.swf> <Class.as> <out.swf>
 */
public class AddClass {
    private static final String USAGE = "usage: AddClass <playerglobal.swc> <in.swf> <Class.as> <out.swf>";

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

        List<String> before = classNames(swf);
        swf.getAbcIndex().selectAbc(abc);
        ActionScript3Parser parser = new ActionScript3Parser(swf.getAbcIndex());
        parser.addScript(source, src.getFileName().toString(), 0, 0, swf.getDocumentClass(), abc);
        ((Tag) container).setModified(true);
        swf.clearAllCache();
        swf.setModified(true);
        String added = singleAddedClass(before, classNames(swf), src);

        Path out = Path.of(args[3]).toAbsolutePath();
        Path tmp = Files.createTempFile(out.getParent(), out.getFileName().toString(), ".tmp");
        try {
            try (OutputStream os = Files.newOutputStream(tmp)) {
                swf.saveTo(os);
            }
            Files.move(tmp, out, StandardCopyOption.REPLACE_EXISTING, StandardCopyOption.ATOMIC_MOVE);
        } finally {
            Files.deleteIfExists(tmp);
        }
        System.out.println("added " + added + " from " + src.getFileName() + " -> " + args[3]);
    }

    /** Names of the script packs that define a class; empty scripts and namespaces don't count. */
    private static List<String> classNames(SWF swf) {
        List<String> names = new ArrayList<>();
        for (ScriptPack pack : swf.getAS3Packs()) {
            Trait trait = pack.getPublicTrait();
            if (trait != null && trait.kindType == Trait.TRAIT_CLASS) {
                names.add(pack.getClassPath().toRawString());
            }
        }
        return names;
    }

    /** Returns the one class the add introduced, or exits with an error. */
    private static String singleAddedClass(List<String> before, List<String> after, Path src) {
        List<String> remaining = new ArrayList<>(after);
        for (String name : before) {
            remaining.remove(name);
        }
        if (after.size() != before.size() + 1 || remaining.size() != 1) {
            fail(src + " must define exactly one new class; class count went from "
                    + before.size() + " to " + after.size() + ", new entries: " + remaining);
        }
        String added = remaining.get(0);
        if (before.contains(added) || Collections.frequency(after, added) != 1) {
            fail("class " + added + " from " + src + " already exists in the SWF");
        }
        return added;
    }

    private static void fail(String message) {
        System.err.println("AddClass: " + message + ". Nothing was written.");
        System.exit(1);
    }
}
