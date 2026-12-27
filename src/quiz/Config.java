package quiz;

import java.io.FileInputStream;
import java.io.InputStream;
import java.util.Properties;

/** Reads config.properties from classpath (WEB-INF/classes) or working directory. */
public class Config {
    private static final Properties P = new Properties();
    static {
        try (InputStream in = Config.class.getClassLoader().getResourceAsStream("config.properties")) {
            if (in != null) P.load(in);
        } catch (Exception ignored) { }
        if (P.isEmpty()) {
            try (InputStream in = new FileInputStream("config.properties")) { P.load(in); } catch (Exception ignored) { }
        }
    }

    public static String get(String key, String def) {
        String v = P.getProperty(key);
        return v == null || v.trim().isEmpty() ? def : v.trim();
    }

    public static boolean smtpReady() {
        return !get("smtp.user", "").isEmpty() && !get("smtp.pass", "").isEmpty();
    }
}
