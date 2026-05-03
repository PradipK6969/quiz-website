package com.example.quiz.dao;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBUtil {

    // This code looks for a live database URL first; if not found, it uses your local one.
    private static final String URL = System.getenv("DB_URL") != null ?
            System.getenv("DB_URL") :
            "jdbc:postgresql://localhost:5432/quizdb";

    private static final String USER = System.getenv("DB_USER") != null ?
            System.getenv("DB_USER") :
            "postgres";

    private static final String PASSWORD = System.getenv("DB_PASSWORD") != null ?
            System.getenv("DB_PASSWORD") :
            "kissmissme";

    static {
        try {
            Class.forName("org.postgresql.Driver");
        } catch (ClassNotFoundException e) {
            e.printStackTrace();
            throw new RuntimeException("Failed to load PostgreSQL driver", e);
        }
    }

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }
}
