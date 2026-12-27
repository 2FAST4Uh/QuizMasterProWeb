package quiz;

import java.security.SecureRandom;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/** 6-digit email verification codes (valid 10 minutes). */
public class OtpService {
    private static final Map<String, Object[]> codes = new ConcurrentHashMap<String, Object[]>();
    private static final SecureRandom RND = new SecureRandom();

    /** Sends OTP. Returns null if emailed; returns the code in DEMO mode (SMTP not configured). */
    public static String send(String email, String purpose) throws Exception {
        String code = String.format("%06d", RND.nextInt(1000000));
        codes.put(email.toLowerCase(), new Object[]{code, System.currentTimeMillis() + 10 * 60 * 1000L});
        if (!Config.smtpReady()) return code;
        Mailer.send(email, "QuizPro verification code",
                "Your QuizPro code for " + purpose + " is: " + code + "\n\nIt is valid for 10 minutes.\n"
                        + "If you did not request this, ignore this email.");
        return null;
    }

    public static boolean check(String email, String code) {
        if (email == null || code == null) return false;
        Object[] o = codes.get(email.toLowerCase());
        if (o == null || System.currentTimeMillis() > (Long) o[1] || !o[0].equals(code.trim())) return false;
        codes.remove(email.toLowerCase());
        return true;
    }
}
