package askdo;

import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Arrays;
import java.util.Base64;

/** Run against the distributed jar, without Stata, Python, or provider credentials. */
public final class PortableFileTest {
    public static void main(String[] args) throws Exception {
        Path dir = Files.createTempDirectory(Path.of(args[0]), "study files é ");
        byte[] pdf = "%PDF-1.7\nsample\n".getBytes(StandardCharsets.US_ASCII);
        Path document = Files.write(dir.resolve("question.pdf"), pdf);
        var part = DirectAttachment.snapshot(document, "pdf").getAsJsonArray("parts").get(0).getAsJsonObject();
        if (!part.get("mime").getAsString().equals("application/pdf") ||
                !Arrays.equals(pdf, Base64.getDecoder().decode(part.get("data").getAsString())))
            throw new AssertionError("PDF bytes changed");
        // Some Windows accounts require elevated rights to create symlinks. Unix test these by name and content.
        if (!System.getProperty("os.name").toLowerCase(java.util.Locale.ROOT).startsWith("windows")) {
            Path target = Files.write(dir.resolve("original.data"), pdf);
            Path pdfLink = Files.createSymbolicLink(dir.resolve("selected.pdf"), target);
            Path imageLink = Files.createSymbolicLink(dir.resolve("wrong.png"), target);
            Path manifest = dir.resolve("alias-manifest.json");
            DirectAttachment.prepareFile(pdfLink, manifest, null);
            if (!Files.readString(manifest).contains("application/pdf")) throw new AssertionError("Selected PDF alias type was lost");
            try {
                DirectAttachment.prepareFile(imageLink, manifest, null);
                throw new AssertionError("Mismatched image alias was accepted");
            } catch (DirectAttachment.InputError expected) { /* The PNG signature was checked. */ }
        }
        Path note = Files.write(dir.resolve("instructions.txt"), "Summarize café prices.".getBytes(StandardCharsets.UTF_16));
        var text = DirectAttachment.snapshot(note, "txt").getAsJsonArray("parts").get(0).getAsJsonObject();
        if (!text.get("data").getAsString().equals("Summarize café prices.")) throw new AssertionError("Unicode text changed");
        Path key = dir.resolve("openai.key");
        String dummy = "sk-local-test-" + java.util.UUID.randomUUID();
        Files.writeString(key, "\ufeff" + dummy + "\r\n", StandardCharsets.UTF_8);
        Credentials.importFile(Provider.OPENAI, key);
        if (!dummy.equals(Credentials.key(Provider.OPENAI))) throw new AssertionError("Key import failed");
        Path alias = Files.createLink(dir.resolve("info.txt"), key);
        try {
            Credentials.protectFile(alias, null);
            throw new AssertionError("Credential alias was accepted as an attachment");
        } catch (OpenAI.Problem expected) { /* Native file identity protected the credential. */ }
        System.out.println("Portable PDF, Unicode text, key import and credential alias tests passed.");
    }
}
