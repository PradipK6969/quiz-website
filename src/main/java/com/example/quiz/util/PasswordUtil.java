package com.example.quiz.util;

import org.mindrot.jbcrypt.BCrypt;

public class PasswordUtil {

    // Converts a plain text password into a secure hash
    public static String hashPassword(String plainTextPassword) {
        return BCrypt.hashpw(plainTextPassword, BCrypt.gensalt(12));
    }

    // Checks if the typed password matches the hashed password in the DB
    public static boolean checkPassword(String plainTextPassword, String hashedPassword) {
        if (hashedPassword == null || !hashedPassword.startsWith("$2a$")) {
            // This part allows your old plain-text passwords to still work temporarily
            return plainTextPassword.equals(hashedPassword);
        }
        return BCrypt.checkpw(plainTextPassword, hashedPassword);
    }
}