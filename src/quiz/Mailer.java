package quiz;

import javax.net.ssl.SSLSocket;
import javax.net.ssl.SSLSocketFactory;
import java.io.*;
import java.nio.charset.StandardCharsets;
import java.util.Base64;

/** Tiny SMTP client (SSL, port 465, AUTH LOGIN). No external mail jar needed. */
public class Mailer {

    public static void send(String to, String subject, String body) throws Exception {
        String host = Config.get("smtp.host", "smtp.gmail.com");
        int port = Integer.parseInt(Config.get("smtp.port", "465"));
        String user = Config.get("smtp.user", ""), pass = Config.get("smtp.pass", "");
        String from = Config.get("smtp.from", user);
        try (SSLSocket s = (SSLSocket) SSLSocketFactory.getDefault().createSocket(host, port)) {
            s.setSoTimeout(15000);
            BufferedReader in = new BufferedReader(new InputStreamReader(s.getInputStream(), StandardCharsets.UTF_8));
            BufferedWriter out = new BufferedWriter(new OutputStreamWriter(s.getOutputStream(), StandardCharsets.UTF_8));
            read(in, "220");
            cmd(out, in, "EHLO quizpro", "250");
            cmd(out, in, "AUTH LOGIN", "334");
            cmd(out, in, b64(user), "334");
            cmd(out, in, b64(pass), "235");
            cmd(out, in, "MAIL FROM:<" + from + ">", "250");
            cmd(out, in, "RCPT TO:<" + to + ">", "250");
            cmd(out, in, "DATA", "354");
            String msg = "From: QuizPro <" + from + ">\r\nTo: " + to + "\r\nSubject: " + subject
                    + "\r\nMIME-Version: 1.0\r\nContent-Type: text/plain; charset=UTF-8\r\n\r\n"
                    + body.replace("\r\n.", "\r\n..") + "\r\n.";
            cmd(out, in, msg, "250");
            cmd(out, in, "QUIT", "221");
        }
    }

    private static String b64(String s) {
        return Base64.getEncoder().encodeToString(s.getBytes(StandardCharsets.UTF_8));
    }

    private static void cmd(BufferedWriter out, BufferedReader in, String line, String expect) throws IOException {
        out.write(line + "\r\n");
        out.flush();
        read(in, expect);
    }

    private static void read(BufferedReader in, String expect) throws IOException {
        String line;
        do {
            line = in.readLine();
            if (line == null) throw new IOException("SMTP server closed the connection");
        } while (line.length() > 3 && line.charAt(3) == '-');
        if (!line.startsWith(expect)) throw new IOException("SMTP error: " + line);
    }
}
