package com.example.quiz.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class StatisticsDAO {

    public List<Map<String, Object>> getUserAttemptHistory(int userId) {
        List<Map<String, Object>> history = new ArrayList<>();

        // We added 'qa.id' to the SELECT statement below
        String sql = "SELECT qa.id, q.title, qa.score, qa.completed_at, " +
                "(SELECT COUNT(*) FROM questions WHERE quiz_id = q.id) as total_q " +
                "FROM quiz_attempts qa " +
                "JOIN quizzes q ON qa.quiz_id = q.id " +
                "WHERE qa.user_id = ? " +
                "ORDER BY qa.completed_at DESC";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, userId);
            ResultSet rs = pstmt.executeQuery();
            while (rs.next()) {
                Map<String, Object> row = new HashMap<>();
                // We added this line to store the ID
                row.put("id", rs.getInt("id"));

                row.put("title", rs.getString("title"));
                row.put("score", rs.getInt("score"));
                row.put("total", rs.getInt("total_q"));
                row.put("date", rs.getTimestamp("completed_at"));
                history.add(row);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return history;
    }

    public List<Map<String, Object>> getRecentActivity(int userId) {
        List<Map<String, Object>> activity = new ArrayList<>();
        String sql = "SELECT q.title, qa.score, qa.completed_at FROM quiz_attempts qa " +
                "JOIN quizzes q ON qa.quiz_id = q.id " +
                "WHERE qa.user_id = ? ORDER BY qa.completed_at DESC LIMIT 3";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, userId);
            ResultSet rs = pstmt.executeQuery();
            while (rs.next()) {
                Map<String, Object> map = new HashMap<>();
                map.put("title", rs.getString("title"));
                map.put("score", rs.getInt("score"));
                map.put("date", rs.getTimestamp("completed_at"));
                activity.add(map);
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return activity;
    }

    public Map<String, Long> getUserRoleDistribution() {
        Map<String, Long> roleMap = new HashMap<>();
        String sql = "SELECT role, COUNT(*) as count FROM users GROUP BY role";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            while (rs.next()) {
                roleMap.put(rs.getString("role"), rs.getLong("count"));
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return roleMap;
    }

    public List<Map<String, Object>> getAttemptReview(int attemptId) {
        List<Map<String, Object>> review = new ArrayList<>();
        String sql = "SELECT q.question_text, " +
                "opt_user.option_text AS user_answer, " +
                "opt_correct.option_text AS correct_answer, " +
                "ua.is_correct " +
                "FROM user_answers ua " +
                "JOIN questions q ON ua.question_id = q.id " +
                "LEFT JOIN options opt_user ON ua.selected_option_id = opt_user.id " +
                "JOIN options opt_correct ON q.id = opt_correct.question_id AND opt_correct.is_correct = TRUE " +
                "WHERE ua.attempt_id = ? ORDER BY q.id";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, attemptId);
            ResultSet rs = pstmt.executeQuery();
            while (rs.next()) {
                Map<String, Object> map = new HashMap<>();
                map.put("question", rs.getString("question_text"));
                map.put("userAnswer", rs.getString("user_answer"));
                map.put("correctAnswer", rs.getString("correct_answer"));
                map.put("isCorrect", rs.getBoolean("is_correct"));
                review.add(map);
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return review;
    }

    public Map<String, Object> getAttemptDetails(int attemptId) {
        Map<String, Object> details = new HashMap<>();
        String sql = "SELECT u.username, q.title as quiz_title, qa.score, qa.completed_at, " +
                "(SELECT COUNT(*) FROM questions WHERE quiz_id = q.id) as total_q " +
                "FROM quiz_attempts qa " +
                "JOIN users u ON qa.user_id = u.id " +
                "JOIN quizzes q ON qa.quiz_id = q.id " +
                "WHERE qa.id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, attemptId);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                details.put("username", rs.getString("username"));
                details.put("quizTitle", rs.getString("quiz_title"));
                details.put("score", rs.getInt("score"));
                details.put("total", rs.getInt("total_q"));
                details.put("date", rs.getTimestamp("completed_at"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return details;
    }

    public long getTotalUsers() {
        String sql = "SELECT COUNT(*) FROM users";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            if (rs.next()) {
                return rs.getLong(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    public long getTotalQuizzes() {
        String sql = "SELECT COUNT(*) FROM quizzes";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            if (rs.next()) {
                return rs.getLong(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    public long getTotalQuizAttempts() {
        String sql = "SELECT COUNT(*) FROM quiz_attempts";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            if (rs.next()) {
                return rs.getLong(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    // More stats can be added here
    // Example: Get quiz attempt counts per quiz
    public Map<String, Long> getAttemptsPerQuiz() {
        Map<String, Long> attemptsMap = new HashMap<>();
        String sql = "SELECT q.title, COUNT(qa.id) as attempt_count " +
                "FROM quizzes q LEFT JOIN quiz_attempts qa ON q.id = qa.quiz_id " +
                "GROUP BY q.title ORDER BY attempt_count DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            while (rs.next()) {
                attemptsMap.put(rs.getString("title"), rs.getLong("attempt_count"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return attemptsMap;
    }
}