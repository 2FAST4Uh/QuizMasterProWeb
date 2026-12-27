package quiz;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/** JDBC connection with MySQL. Configure in config.properties or change defaults below. */
public class DBConnection {

    private static final String URL  = Config.get("db.url", "jdbc:mysql://127.0.0.1:3306/quizdb?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC");
    private static final String USER = Config.get("db.user", "root");
    private static final String PASS = Config.get("db.pass", "1234");

    public static Connection getConnection() throws SQLException {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new SQLException("MySQL driver jar not found. Ensure mysql-connector-j is in WEB-INF/lib.", e);
        }
        return DriverManager.getConnection(URL, USER, PASS);
    }
}
