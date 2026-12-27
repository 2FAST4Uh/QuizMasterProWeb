package quiz;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.List;
import java.util.UUID;

/** Authentication, registration, password reset, single-session check, and activity logging. */
public class AuthService {

    public static final int SESSION_TIMEOUT_SEC = 90;
    private static final String SEL = "SELECT id, username, full_name, role, course_id, semester, section, active, "
            + "session_token, TIMESTAMPDIFF(SECOND, last_seen, NOW()), email FROM users ";

    public static String hash(String text) {
        try {
            byte[] b = MessageDigest.getInstance("SHA-256").digest(text.getBytes(StandardCharsets.UTF_8));
            StringBuilder sb = new StringBuilder();
            for (byte x : b) sb.append(String.format("%02x", x));
            return sb.toString();
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }

    public static void log(Integer userId, String ip, String action, String details) {
        try {
            DB.update("INSERT INTO activity_log (user_id, action, details, ip) VALUES (?,?,?,?)",
                    (userId == null || userId == 0) ? null : userId, action, details, ip == null ? "127.0.0.1" : ip);
        } catch (Exception ignored) { }
    }

    public static boolean validEmail(String e) {
        return e != null && e.matches("^[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(\\.[A-Za-z0-9-]+)*\\.[A-Za-z]{2,}$");
    }

    public static String passwordError(String p) {
        if (p == null || p.length() < 8) return "Password must be at least 8 characters.";
        boolean letter = false, digit = false;
        for (char c : p.toCharArray()) {
            if (Character.isLetter(c)) letter = true;
            if (Character.isDigit(c)) digit = true;
        }
        return letter && digit ? null : "Password must contain letters and numbers.";
    }

    public static class LoginResult {
        public final UserSession session;
        public final String error;
        public final String pending2faEmail;
        public LoginResult(UserSession session, String error, String pending2faEmail) {
            this.session = session;
            this.error = error;
            this.pending2faEmail = pending2faEmail;
        }
    }

    public static LoginResult authenticate(String id, String password, String ip, boolean skip2fa) {
        List<Object[]> r = DB.query(SEL + "WHERE (username=? OR email=?) AND password=?",
                id.trim(), id.trim().toLowerCase(), hash(password));
        if (r.isEmpty()) {
            log(null, ip, "LOGIN_FAILED", "id=" + id);
            return new LoginResult(null, "Wrong username/email or password.", null);
        }
        Object[] u = r.get(0);
        String role = DB.s(u[3]);
        if (DB.i(u[7]) == 0) {
            String msg = "faculty".equals(role)
                    ? "Your faculty account is waiting for admin approval."
                    : "This account is disabled. Contact admin.";
            return new LoginResult(null, msg, null);
        }
        if (u[8] != null && u[9] != null && DB.i(u[9]) < SESSION_TIMEOUT_SEC) {
            log(null, ip, "DOUBLE_LOGIN_BLOCKED", "id=" + id);
            return new LoginResult(null, "This account is already logged in on another device/browser. Logout there or wait ~90s (or ask admin to force logout).", null);
        }
        if (!skip2fa && Policy.on("staff_2fa") && ("admin".equals(role) || "faculty".equals(role))) {
            String email = DB.s(u[10]);
            if (!email.isEmpty()) {
                return new LoginResult(null, null, email);
            }
        }
        String token = UUID.randomUUID().toString();
        int uid = DB.i(u[0]);
        DB.update("UPDATE users SET session_token=?, last_seen=NOW() WHERE id=?", token, uid);

        UserSession s = new UserSession();
        s.id = uid;
        s.username = DB.s(u[1]);
        s.fullName = DB.s(u[2]);
        s.role = role;
        s.courseId = u[4] == null ? null : DB.i(u[4]);
        s.semester = u[5] == null ? null : DB.i(u[5]);
        s.section = u[6] == null ? null : DB.s(u[6]);
        s.token = token;
        s.ip = ip;
        log(uid, ip, "LOGIN", "role=" + role);
        return new LoginResult(s, null, null);
    }

    public static String register(String name, String email, String roll, Integer courseId, Integer sem,
                                  String sec, String pass, String role, String ip) {
        if (DB.i(DB.one("SELECT COUNT(*) FROM users WHERE email=?", email)) > 0)
            return "This email is already registered. Please sign in.";
        String username = roll.isEmpty() ? email : roll;
        if (DB.i(DB.one("SELECT COUNT(*) FROM users WHERE username=?", username)) > 0)
            return "This roll number / username is already registered.";
        DB.update("INSERT INTO users (username,password,full_name,role,roll_no,course_id,semester,section,email,active) "
                        + "VALUES (?,?,?,?,?,?,?,?,?,?)",
                username, hash(pass), name, role, roll.isEmpty() ? null : roll,
                courseId, sem, sec, email, "faculty".equals(role) ? 0 : 1);
        log(null, ip, "REGISTER", "role=" + role + " email=" + email);
        return null;
    }

    public static boolean emailExists(String email) {
        return DB.i(DB.one("SELECT COUNT(*) FROM users WHERE email=?", email)) > 0;
    }

    public static void resetPassword(String email, String newPass, String ip) {
        DB.update("UPDATE users SET password=?, session_token=NULL WHERE email=?", hash(newPass), email);
        log(null, ip, "PASSWORD_RESET", email);
    }

    public static String changePassword(UserSession s, String oldPass, String newPass) {
        if (DB.i(DB.one("SELECT COUNT(*) FROM users WHERE id=? AND password=?", s.id, hash(oldPass))) == 0)
            return "Current password is wrong.";
        String pe = passwordError(newPass);
        if (pe != null) return pe;
        DB.update("UPDATE users SET password=? WHERE id=?", hash(newPass), s.id);
        log(s.id, s.ip, "PASSWORD_CHANGED", "by user");
        return null;
    }

    public static void logout(UserSession s) {
        if (s == null || s.id == 0) return;
        try {
            log(s.id, s.ip, "LOGOUT", "");
            DB.update("UPDATE users SET session_token=NULL WHERE id=? AND session_token=?", s.id, s.token);
        } catch (Exception ignored) { }
    }

    public static boolean heartbeat(UserSession s) {
        if (s == null || s.id == 0) return false;
        Object t = DB.one("SELECT session_token FROM users WHERE id=?", s.id);
        if (t == null || !t.toString().equals(s.token)) return false;
        DB.update("UPDATE users SET last_seen=NOW() WHERE id=?", s.id);
        return true;
    }
}
