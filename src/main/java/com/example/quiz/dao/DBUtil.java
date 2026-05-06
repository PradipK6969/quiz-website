package com.example.quiz.dao;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBUtil {

    // Always require Render environment variables
    private static final String URL = System.getenv("jdbc:postgresql://ep-raspy-silence-aotw9ko0-pooler.c-2.ap-southeast-1.aws.neon.tech/neondb?sslmode=require");
    private static final String USER = System.getenv("neondb_owner");
    private static final String PASSWORD = System.getenv("npg_eY7Jh0ifrBIp");

    static {
        try {
            Class.forName("org.postgresql.Driver");
        } catch (ClassNotFoundException e) {
            throw new RuntimeException("PostgreSQL Driver not found", e);
        }
    }

    public static Connection getConnection() throws SQLException {

        // Hard fail if env variables are missing (IMPORTANT for debugging)
        if (URL == null || USER == null || PASSWORD == null) {
            throw new RuntimeException(
                    "Database environment variables are not set on Render. " +
                    "Please set DB_URL, DB_USER, DB_PASSWORD."
            );
        }

        return DriverManager.getConnection(URL, USER, PASSWORD);
    }
}
