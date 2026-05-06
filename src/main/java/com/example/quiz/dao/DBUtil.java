package com.example.quiz.dao;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBUtil {

    // These look for the labels 'DB_URL', 'DB_USER', and 'DB_PASSWORD' on Render
    private static final String URL = System.getenv("DB_URL");
    private static final String USER = System.getenv("DB_USER");
    private static final String PASSWORD = System.getenv("DB_PASSWORD");

    static {
        try {
            Class.forName("org.postgresql.Driver");
        } catch (ClassNotFoundException e) {
            e.printStackTrace();
        }
    }

    public static Connection getConnection() throws SQLException {
        if (URL == null || USER == null || PASSWORD == null) {
            // This fallback is only for your local laptop testing
            return DriverManager.getConnection("jdbc:postgresql://localhost:5432/quizdb", "postgres", "your_local_password");
        }
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }
}
