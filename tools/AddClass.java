import com.jpexs.decompiler.flash.SWF;
import com.jpexs.decompiler.flash.abc.ABC;
import com.jpexs.decompiler.flash.abc.avm2.parser.script.ActionScript3Parser;
import com.jpexs.decompiler.flash.configuration.Configuration;
import com.jpexs.decompiler.flash.tags.ABCContainerTag;
import com.jpexs.decompiler.flash.tags.Tag;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;

/**
 * Adds a new AS3 class to the SWF's single ABC, the same way FFDec's GUI
 * "Add class" action does (ActionScript3Parser.addScript on the existing ABC).
 *
 * usage: AddClass <playerglobal.swc> <in.swf> <Class.as> <out.swf>
 */
public class AddClass {
    public static void main(String[] args) throws Exception {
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
        swf.getAbcIndex().selectAbc(abc);
        ActionScript3Parser parser = new ActionScript3Parser(swf.getAbcIndex());
        parser.addScript(source, src.getFileName().toString(), 0, 0, swf.getDocumentClass(), abc);
        ((Tag) container).setModified(true);
        swf.clearAllCache();
        swf.setModified(true);
        try (FileOutputStream out = new FileOutputStream(args[3])) {
            swf.saveTo(out);
        }
        System.out.println("added " + src.getFileName() + " -> " + args[3]);
    }
}
