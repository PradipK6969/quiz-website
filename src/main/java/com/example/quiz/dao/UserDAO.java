package com.example.quiz.dao;

import com.example.quiz.model.User;
// import com.example.quiz.util.PasswordUtil; // Not strictly needed if not hashing

import java.sql.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class UserDAO {

    public User getUserByUsername(String username) {
        String sql = "SELECT * FROM users WHERE username = ?";
        User user = null;
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, username);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                user = new User();
                user.setId(rs.getInt("id"));
                user.setUsername(rs.getString("username"));
                user.setPassword(rs.getString("password")); // Retrieve stored plain text password
                user.setEmail(rs.getString("email"));
                user.setRole(rs.getString("role"));
                user.setCreatedAt(rs.getTimestamp("created_at"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return user;
    }

    public List<Map<String, Object>> getUserSummaryReport() {
        List<Map<String, Object>> report = new ArrayList<>();
        String sql = "SELECT u.username, u.email, u.role, COUNT(qa.id) as total_attempts, " +
                "COALESCE(AVG(CAST(qa.score AS FLOAT) / (SELECT COUNT(*) FROM questions WHERE quiz_id = qa.quiz_id)) * 100, 0) as avg_score " +
                "FROM users u " +
                "LEFT JOIN quiz_attempts qa ON u.id = qa.user_id " +
                "GROUP BY u.id, u.username, u.email, u.role " +
                "ORDER BY u.id ASC";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            while (rs.next()) {
                Map<String, Object> row = new HashMap<>();
                row.put("username", rs.getString("username"));
                row.put("email", rs.getString("email"));
                row.put("role", rs.getString("role"));
                row.put("attempts", rs.getInt("total_attempts"));
                row.put("avg_score", Math.round(rs.getDouble("avg_score")));
                report.add(row);
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return report;
    }

    public Map<String, Boolean> getUnlockedBadges(int userId, int totalAttempts, int certificateCount) {
        Map<String, Boolean> badges = new HashMap<>();

        // Badge 1: First Step (At least 1 quiz taken)
        badges.put("firstStep", totalAttempts > 0);

        // Badge 2: Certificate Hunter (Earned 3+ certificates)
        badges.put("certHunter", certificateCount >= 3);

        // Badge 3: Perfectionist (Got 100% on at least one quiz)
        String perfectionistSql = "SELECT COUNT(*) FROM quiz_attempts qa " +
                "JOIN (SELECT quiz_id, COUNT(*) as q_count FROM questions GROUP BY quiz_id) q " +
                "ON qa.quiz_id = q.quiz_id " +
                "WHERE qa.user_id = ? AND qa.score = q.q_count";

        // Badge 4: Subject Expert (At least one category average > 90%)
        String expertSql = "SELECT MAX(avg_pct) FROM (" +
                "SELECT AVG(CAST(qa.score AS FLOAT) / (SELECT COUNT(*) FROM questions WHERE quiz_id = q.id)) * 100 as avg_pct " +
                "FROM quiz_attempts qa JOIN quizzes q ON qa.quiz_id = q.id " +
                "WHERE qa.user_id = ? GROUP BY q.category) as cat_avgs";

        try (Connection conn = DBUtil.getConnection()) {
            // Check Perfectionist
            try (PreparedStatement pstmt = conn.prepareStatement(perfectionistSql)) {
                pstmt.setInt(1, userId);
                ResultSet rs = pstmt.executeQuery();
                badges.put("perfectionist", rs.next() && rs.getInt(1) > 0);
            }
            // Check Subject Expert
            try (PreparedStatement pstmt = conn.prepareStatement(expertSql)) {
                pstmt.setInt(1, userId);
                ResultSet rs = pstmt.executeQuery();
                badges.put("subjectExpert", rs.next() && rs.getDouble(1) >= 90.0);
            }
        } catch (SQLException e) { e.printStackTrace(); }

        return badges;
    }

    public List<Map<String, Object>> getCategoryPerformance(int userId) {
        List<Map<String, Object>> performance = new ArrayList<>();
        String sql = "SELECT q.category, AVG(CAST(qa.score AS FLOAT) / " +
                "(SELECT COUNT(*) FROM questions WHERE quiz_id = q.id)) * 100 as avg_pct " +
                "FROM quiz_attempts qa " +
                "JOIN quizzes q ON qa.quiz_id = q.id " +
                "WHERE qa.user_id = ? " +
                "GROUP BY q.category " +
                "ORDER BY avg_pct DESC";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, userId);
            ResultSet rs = pstmt.executeQuery();
            while (rs.next()) {
                Map<String, Object> map = new HashMap<>();
                map.put("category", rs.getString("category"));
                map.put("average", rs.getDouble("avg_pct"));
                performance.add(map);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return performance;
    }

    public Map<String, Object> getUserStats(int userId) {
        Map<String, Object> stats = new HashMap<>();
        String sql = "SELECT " +
                "COUNT(*) as total_attempts, " +
                "AVG(CAST(score AS FLOAT) / (SELECT COUNT(*) FROM questions WHERE quiz_id = qa.quiz_id)) * 100 as avg_score, " +
                "SUM(CASE WHEN (score * 10) >= ((SELECT COUNT(*) FROM questions WHERE quiz_id = qa.quiz_id) * 8) THEN 1 ELSE 0 END) as certs " +
                "FROM quiz_attempts qa WHERE user_id = ?";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, userId);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                stats.put("totalAttempts", rs.getInt("total_attempts"));
                stats.put("avgScore", Math.round(rs.getDouble("avg_score")));
                stats.put("certificates", rs.getInt("certs"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return stats;
    }

    // In src/main/java/com/example/quiz/dao/UserDAO.java
// ... (other methods) ...

    public double getUserAverageScore(int userId) {
        // This query calculates the average percentage across all attempts
        String sql = "SELECT AVG(CAST(score AS FLOAT) / (SELECT COUNT(*) FROM questions WHERE quiz_id = qa.quiz_id)) * 100 as avg_pct " +
                "FROM quiz_attempts qa WHERE user_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, userId);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getDouble("avg_pct");
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return 0.0;
    }

    public boolean updateUserCoreDetails(User user) {
        // This method updates email and role. Username and password are not updated here.
        // Check if the new email is already taken by another user
        User userByNewEmail = getUserByEmail(user.getEmail());
        if (userByNewEmail != null && userByNewEmail.getId() != user.getId()) {
            System.err.println("Update failed: Email '" + user.getEmail() + "' is already in use by another user.");
            return false; // Email taken by someone else
        }

        String sql = "UPDATE users SET email = ?, role = ? WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, user.getEmail());
            pstmt.setString(2, user.getRole());
            pstmt.setInt(3, user.getId());

            int affectedRows = pstmt.executeUpdate();
            return affectedRows > 0;
        } catch (SQLException e) {
            System.err.println("Error updating user core details for ID " + user.getId() + ": " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    // ... (existing methods: getUserByUsername, createUser, getUserByEmail, getUserById) ...

    public List<User> getAllUsers() {
        List<User> users = new ArrayList<>();
        String sql = "SELECT id, username, email, role, created_at FROM users ORDER BY id ASC"; // Don't fetch password
        try (Connection conn = DBUtil.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                User user = new User();
                user.setId(rs.getInt("id"));
                user.setUsername(rs.getString("username"));
                user.setEmail(rs.getString("email"));
                user.setRole(rs.getString("role"));
                user.setCreatedAt(rs.getTimestamp("created_at"));
                // user.setPassword(null); // Explicitly set password to null or don't set it
                users.add(user);
            }
        } catch (SQLException e) {
            System.err.println("Error fetching all users: " + e.getMessage());
            e.printStackTrace();
        }
        return users;
    }

    public boolean deleteUser(int userId) {
        // Consider implications: what happens to quizzes created by an admin if admin is deleted?
        // What about quiz attempts by a user if user is deleted?
        // Our current schema uses ON DELETE SET NULL for quizzes.created_by_admin_id
        // and ON DELETE CASCADE for quiz_attempts.user_id. This is important.
        // You might want to prevent deletion of an admin if they are the only admin.

        // Prevent deleting the currently logged-in admin themselves (optional safety)
        // This check would be better in the servlet, but as a DAO guard:
        // User currentUser = //... get current user (not straightforward in DAO)
        // if (currentUser.getId() == userId && currentUser.getRole().equals("admin")) {
        //     System.err.println("Admin cannot delete themselves.");
        //     return false;
        // }


        String sql = "DELETE FROM users WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, userId);
            int affectedRows = pstmt.executeUpdate();
            return affectedRows > 0;
        } catch (SQLException e) {
            System.err.println("Error deleting user with ID " + userId + ": " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    public boolean createUser(User user) {
        if (getUserByUsername(user.getUsername()) != null) {
            System.err.println("Username already exists: " + user.getUsername());
            return false;
        }
        if (getUserByEmail(user.getEmail()) != null) {
            System.err.println("Email already exists: " + user.getEmail());
            return false;
        }

        String sql = "INSERT INTO users (username, password, email, role) VALUES (?, ?, ?, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, user.getUsername());
            // STORE PLAIN TEXT PASSWORD - SECURITY RISK
            pstmt.setString(2, com.example.quiz.util.PasswordUtil.hashPassword(user.getPassword()));
            pstmt.setString(3, user.getEmail());
            pstmt.setString(4, "user");

            int affectedRows = pstmt.executeUpdate();
            return affectedRows > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // ... (existing methods: getUserByUsername, createUser, getUserByEmail, getUserById) ...

    public boolean updateSelfProfile(int userId, String newEmail, String newHashedPassword) {
        String sql;
        boolean updatingPassword = (newHashedPassword != null && !newHashedPassword.isEmpty());

        // Logic: If user didn't type a new password, only update the email.
        if (updatingPassword) {
            sql = "UPDATE users SET email = ?, password = ? WHERE id = ?";
        } else {
            sql = "UPDATE users SET email = ? WHERE id = ?";
        }

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setString(1, newEmail);
            if (updatingPassword) {
                pstmt.setString(2, newHashedPassword);
                pstmt.setInt(3, userId);
            } else {
                pstmt.setInt(2, userId);
            }

            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public User getUserByEmail(String email) {
        String sql = "SELECT * FROM users WHERE email = ?";
        User user = null;
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, email);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                user = new User();
                user.setId(rs.getInt("id"));
                user.setUsername(rs.getString("username"));
                user.setPassword(rs.getString("password"));
                user.setEmail(rs.getString("email"));
                user.setRole(rs.getString("role"));
                user.setCreatedAt(rs.getTimestamp("created_at"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return user;
    }

    public User getUserById(int id) {
        String sql = "SELECT * FROM users WHERE id = ?";
        User user = null;
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, id);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                user = new User();
                user.setId(rs.getInt("id"));
                user.setUsername(rs.getString("username"));
                user.setEmail(rs.getString("email"));
                user.setRole(rs.getString("role"));
                user.setCreatedAt(rs.getTimestamp("created_at"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return user;
    }
}