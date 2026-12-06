package askdo;

import java.nio.file.Path;

/** Offline test entry into exactly the converter used by Stata's javacall. */
public final class AttachmentReaderProbe {
    public static void main(String[] args) throws Exception {
        if (args.length < 2 || args.length > 3) throw new IllegalArgumentException("Expected SOURCE MANIFEST [TRANSCRIPT]");
        DirectAttachment.prepareFile(Path.of(args[0]), Path.of(args[1]), args.length == 3 ? Path.of(args[2]) : null);
    }
}
