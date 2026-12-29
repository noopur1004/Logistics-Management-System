package util;

import java.sql.Connection;
import java.sql.DriverManager;

public class DBConnection {

    public static Connection getConnection() throws RuntimeException {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            return DriverManager.getConnection(
                "jdbc:mysql://localhost:3306/logistics_ndb",
                "root",
                ""
            );
        } catch (Exception e) {
            e.printStackTrace();
            throw new RuntimeException("DB Connection failed: " + e.getMessage(), e);        }
    }
}