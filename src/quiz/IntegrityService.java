package quiz;

/** Anti-cheating / integrity scoring helpers (web-compatible, no Swing/Java 9+ APIs). */
public class IntegrityService {

    public static void report(Integer attemptId, int userId, String type, String detail) {
        try {
            DB.update("INSERT INTO violations (attempt_id, user_id, type, detail) VALUES (?,?,?,?)",
                    attemptId, userId, type, detail);
        } catch (Exception ignored) { }
    }

    public static int weight(String type) {
        if ("BANNED_APP".equals(type)) return 30;
        if ("EXTRA_MONITOR".equals(type)) return 20;
        if ("FAST_ANSWERS".equals(type)) return 20;
        if ("SCREENSHOT_KEY".equals(type)) return 15;
        return 8; // FOCUS_LOST, TAB_SWITCH, FULLSCREEN_EXIT, COPY_ATTEMPT
    }

    public static String severity(String type) {
        int w = weight(type);
        return w >= 20 ? "High" : w >= 12 ? "Medium" : "Low";
    }

    public static int score(int userId) {
        int lost = 0;
        for (Object[] r : DB.query("SELECT type, COUNT(*) FROM violations WHERE user_id=? GROUP BY type", userId)) {
            lost += weight(DB.s(r[0])) * DB.i(r[1]);
        }
        return Math.max(0, 100 - lost);
    }

    public static String label(int score) {
        return score >= 90 ? "Excellent" : score >= 75 ? "Good" : score >= 50 ? "Warning" : "Risk";
    }

    public static String actionSeverity(String action) {
        if ("VIOLATION".equals(action) || "POLICY_UPDATE".equals(action)
                || "USER_DELETE".equals(action) || "FORCE_LOGOUT".equals(action)) return "High";
        if ("LOGIN_FAILED".equals(action) || "DOUBLE_LOGIN_BLOCKED".equals(action)
                || "PASSWORD_RESET".equals(action) || "PASSWORD_CHANGED".equals(action)
                || "QUIZ_DELETE".equals(action) || "PROCTOR_WARNING".equals(action)) return "Medium";
        return "Info";
    }
}
