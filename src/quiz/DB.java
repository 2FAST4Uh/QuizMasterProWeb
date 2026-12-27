package quiz;

import java.nio.charset.StandardCharsets;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/** Small helper so every servlet can run SQL in one line. */
public class DB {

    private static void bind(PreparedStatement ps, Object[] p) throws SQLException {
        for (int i = 0; i < p.length; i++) ps.setObject(i + 1, p[i]);
    }

    public static List<Object[]> query(String sql, Object... p) {
        List<Object[]> rows = new ArrayList<Object[]>();
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            bind(ps, p);
            try (ResultSet rs = ps.executeQuery()) {
                int n = rs.getMetaData().getColumnCount();
                while (rs.next()) {
                    Object[] r = new Object[n];
                    for (int i = 0; i < n; i++) {
                        Object o = rs.getObject(i + 1);
                        r[i] = o instanceof byte[] ? new String((byte[]) o, StandardCharsets.UTF_8) : o;
                    }
                    rows.add(r);
                }
            }
        } catch (SQLException e) {
            throw new RuntimeException(e.getMessage(), e);
        }
        return rows;
    }

    public static int update(String sql, Object... p) {
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            bind(ps, p);
            return ps.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException(e.getMessage(), e);
        }
    }

    public static long insert(String sql, Object... p) {
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            bind(ps, p);
            ps.executeUpdate();
            try (ResultSet k = ps.getGeneratedKeys()) {
                return k.next() ? k.getLong(1) : 0;
            }
        } catch (SQLException e) {
            throw new RuntimeException(e.getMessage(), e);
        }
    }

    public static Object one(String sql, Object... p) {
        List<Object[]> r = query(sql, p);
        return r.isEmpty() ? null : r.get(0)[0];
    }

    public static String s(Object o) { return o == null ? "" : o.toString(); }
    public static int i(Object o) { return o == null ? 0 : ((Number) o).intValue(); }
    public static double d(Object o) { return o == null ? 0 : ((Number) o).doubleValue(); }
    public static String dt(Object o) {
        if (o == null) return "";
        String x = o.toString().replace('T', ' ');
        return x.length() > 16 ? x.substring(0, 16) : x;
    }
}
