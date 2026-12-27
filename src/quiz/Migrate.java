package quiz;

/** Upgrades an older database automatically (safe to run every time on Tomcat startup). */
public class Migrate {

    private static void addCol(String table, String col, String def) {
        if (DB.i(DB.one("SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=? AND COLUMN_NAME=?", table, col)) == 0)
            DB.update("ALTER TABLE " + table + " ADD COLUMN " + col + " " + def);
    }

    public static void run() {
        try {
            addCol("users", "email", "VARCHAR(100) NULL UNIQUE");
            addCol("users", "auth_provider", "VARCHAR(10) NOT NULL DEFAULT 'local'");
            DB.update("CREATE TABLE IF NOT EXISTS violations (id INT AUTO_INCREMENT PRIMARY KEY, attempt_id INT NULL, user_id INT NOT NULL, "
                    + "type VARCHAR(30) NOT NULL, detail VARCHAR(255), created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, "
                    + "FOREIGN KEY (user_id) REFERENCES users(id))");
            DB.update("CREATE TABLE IF NOT EXISTS settings (skey VARCHAR(50) PRIMARY KEY, sval VARCHAR(2000) NOT NULL)");
            addCol("quizzes", "strict", "TINYINT NOT NULL DEFAULT 1");
            addCol("quizzes", "pass_percent", "INT NOT NULL DEFAULT 40");
            addCol("attempts", "answered", "INT NOT NULL DEFAULT 0");
            addCol("attempts", "q_count", "INT NOT NULL DEFAULT 0");
            addCol("attempts", "last_ping", "DATETIME NULL");
            addCol("attempts", "faculty_msg", "VARCHAR(255) NULL");
            String[][] defaults = {
                {"max_warnings", "2"}, {"block_clipboard", "1"}, {"scan_apps", "1"},
                {"block_extra_monitor", "1"}, {"flag_fast_answers", "1"}, {"watermark", "1"},
                {"staff_2fa", "0"}, {"pass_percent", "40"}, {"auto_backup", "1"}
            };
            for (String[] d : defaults) {
                DB.update("INSERT IGNORE INTO settings (skey, sval) VALUES (?,?)", d[0], d[1]);
            }
        } catch (RuntimeException e) {
            System.err.println("[QuizMasterProWeb] Migrate warning: " + e.getMessage());
        }
    }
}
