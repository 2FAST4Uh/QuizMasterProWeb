package quiz;

import java.util.HashMap;
import java.util.Map;

/** Admin-controlled global rules (table `settings`). Cached for 5 seconds. */
public class Policy {
    private static final Map<String, String> DEF = new HashMap<String, String>();
    static {
        DEF.put("max_warnings", "2");
        DEF.put("block_clipboard", "1");
        DEF.put("scan_apps", "1");
        DEF.put("block_extra_monitor", "1");
        DEF.put("flag_fast_answers", "1");
        DEF.put("watermark", "1");
        DEF.put("staff_2fa", "0");
        DEF.put("pass_percent", "40");
        DEF.put("auto_backup", "1");
        DEF.put("banned_apps", "");
    }
    private static final Map<String, String> cache = new HashMap<String, String>();
    private static long loaded = 0;

    private static synchronized void load() {
        if (System.currentTimeMillis() - loaded < 5000 && !cache.isEmpty()) return;
        try {
            cache.clear();
            for (Object[] r : DB.query("SELECT skey, sval FROM settings")) {
                cache.put(DB.s(r[0]), DB.s(r[1]));
            }
        } catch (RuntimeException ignored) { }
        loaded = System.currentTimeMillis();
    }

    public static String get(String key) {
        load();
        String v = cache.get(key);
        if (v != null) return v;
        String d = DEF.get(key);
        return d == null ? "" : d;
    }

    public static boolean on(String key) { return "1".equals(get(key)); }

    public static int i(String key, int fallback) {
        try { return Integer.parseInt(get(key).trim()); }
        catch (NumberFormatException e) { return fallback; }
    }

    public static synchronized void set(String key, String value) {
        DB.update("INSERT INTO settings (skey, sval) VALUES (?,?) ON DUPLICATE KEY UPDATE sval=?", key, value, value);
        loaded = 0;
    }
}
