package com.example.quiz.dao;

import com.example.quiz.model.User;
import java.sql.*;
import java.util.*;

public class UserDAO {

    // 1. For Login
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
                user.setPassword(rs.getString("password"));
                user.setEmail(rs.getString("email"));
                user.setRole(rs.getString("role"));
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return user;
    }

    // 2. For Registration
    public boolean createUser(User user) {
        String sql = "INSERT INTO users (username, password, email, role) VALUES (?, ?, ?, 'user')";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, user.getUsername());
            pstmt.setString(2, user.getPassword());
            pstmt.setString(3, user.getEmail());
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); return false; }
    }

    // 3. For Admin Edit User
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
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return user;
    }

    // 4. For User Dashboard Stats
    public Map<String, Object> getUserStats(int userId) {
        Map<String, Object> stats = new HashMap<>();
        String sql = "SELECT COUNT(*) as attempts, AVG(CAST(score AS FLOAT) / (SELECT COUNT(*) FROM questions WHERE quiz_id = qa.quiz_id)) * 100 as avg_score, " +
                     "SUM(CASE WHEN (score * 10) >= ((SELECT COUNT(*) FROM questions WHERE quiz_id = qa.quiz_id) * 8) THEN 1 ELSE 0 END) as certs " +
                     "FROM quiz_attempts qa WHERE user_id = ?";
        try (Connection conn = DBUtil.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, userId);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                stats.put("totalAttempts", rs.getInt("attempts"));
                stats.put("avgScore", Math.round(rs.getDouble("avg_score")));
                stats.put("certificates", rs.getInt("certs"));
            }
        } catch (Exception e) { e.printStackTrace(); }
        return stats;
    }

    // 5. For User Dashboard Insights (The one that caused the error)
    public List<Map<String, Object>> getCategoryPerformance(int userId) {
        List<Map<String, Object>> performance = new ArrayList<>();
        String sql = "SELECT q.category, AVG(CAST(qa.score AS FLOAT) / (SELECT COUNT(*) FROM questions WHERE quiz_id = q.id)) * 100 as avg_pct " +
                     "FROM quiz_attempts qa JOIN quizzes q ON qa.quiz_id = q.id WHERE qa.user_id = ? GROUP BY q.category ORDER BY avg_pct DESC";
        try (Connection conn = DBUtil.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, userId);
            ResultSet rs = pstmt.executeQuery();
            while (rs.next()) {
                Map<String, Object> map = new HashMap<>();
                map.put("category", rs.getString("category"));
                map.put("average", rs.getDouble("avg_pct"));
                performance.add(map);
            }
        } catch (Exception e) { e.printStackTrace(); }
        return performance;
    }

    // 6. For User Profile Update
    public boolean updateSelfProfile(int userId, String email, String pass) {
        String sql = (pass != null && !pass.isEmpty()) ? "UPDATE users SET email=?, password=? WHERE id=?" : "UPDATE users SET email=? WHERE id=?";
        try (Connection conn = DBUtil.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, email);
            if (pass != null && !pass.isEmpty()) { pstmt.setString(2, pass); pstmt.setInt(3, userId); }
            else { pstmt.setInt(2, userId); }
            return pstmt.executeUpdate() > 0;
        } catch (Exception e) { return false; }
    }

    // 7. For Admin Management
    public List<User> getAllUsers() {
        List<User> users = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection(); Statement stmt = conn.createStatement(); ResultSet rs = stmt.executeQuery("SELECT * FROM users ORDER BY id ASC")) {
            while (rs.next()) {
                User u = new User();
                u.setId(rs.getInt("id"));
                u.setUsername(rs.getString("username"));
                u.setEmail(rs.getString("email"));
                u.setRole(rs.getString("role"));
                users.add(u);
            }
        } catch (Exception e) { e.printStackTrace(); }
        return users;
    }

    public boolean deleteUser(int userId) {
        try (Connection conn = DBUtil.getConnection(); PreparedStatement pstmt = conn.prepareStatement("DELETE FROM users WHERE id = ?")) {
            pstmt.setInt(1, userId);
            return pstmt.executeUpdate() > 0;
        } catch (Exception e) { return false; }
    }

    public boolean updateUserCoreDetails(User user) {
        try (Connection conn = DBUtil.getConnection(); PreparedStatement pstmt = conn.prepareStatement("UPDATE users SET email = ?, role = ? WHERE id = ?")) {
            pstmt.setString(1, user.getEmail());
            pstmt.setString(2, user.getRole());
            pstmt.setInt(3, user.getId());
            return pstmt.executeUpdate() > 0;
        } catch (Exception e) { return false; }
    }

    public List<Map<String, Object>> getUserSummaryReport() {
        List<Map<String, Object>> report = new ArrayList<>();
        String sql = "SELECT u.username, u.email, u.role, COUNT(qa.id) as attempts, COALESCE(AVG(CAST(qa.score AS FLOAT)),0) as score FROM users u LEFT JOIN quiz_attempts qa ON u.id = qa.user_id GROUP BY u.id, u.username, u.email, u.role";
        try (Connection conn = DBUtil.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql); ResultSet rs = pstmt.executeQuery()) {
            while (rs.next()) {
                Map<String, Object> row = new HashMap<>();
                row.put("username", rs.getString("username"));
                row.put("email", rs.getString("email"));
                row.put("role", rs.getString("role"));
                row.put("attempts", rs.getInt("attempts"));
                row.put("avg_score", rs.getDouble("score"));
                report.add(row);
            }
        } catch (Exception e) { e.printStackTrace(); }
        return report;
    }

    public Map<String, Boolean> getUnlockedBadges(int userId, int attempts, int certs) {
        Map<String, Boolean> badges = new HashMap<>();
        badges.put("firstStep", attempts > 0);
        badges.put("certHunter", certs >= 3);
        badges.put("perfectionist", false);
        badges.put("subjectExpert", false);
        return badges;
    }
    
    public double getUserAverageScore(int userId) {
        String sql = "SELECT AVG(CAST(score AS FLOAT)) FROM quiz_attempts WHERE user_id = ?";
        try (Connection conn = DBUtil.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, userId);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) return rs.getDouble(1);
        } catch (Exception e) { e.printStackTrace(); }
        return 0;
    }
}
