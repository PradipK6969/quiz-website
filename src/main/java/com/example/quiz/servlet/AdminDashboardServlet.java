package com.example.quiz.servlet;

import com.example.quiz.dao.StatisticsDAO;
import com.example.quiz.model.User;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/adminDashboard")
public class AdminDashboardServlet extends HttpServlet {
    private StatisticsDAO statisticsDAO = new StatisticsDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if (user != null && "admin".equals(user.getRole())) {
            // Fetch all statistics for the dashboard
            request.setAttribute("totalUsers", statisticsDAO.getTotalUsers());
            request.setAttribute("totalQuizzes", statisticsDAO.getTotalQuizzes());
            request.setAttribute("totalAttempts", statisticsDAO.getTotalQuizAttempts());
            request.setAttribute("attemptsPerQuiz", statisticsDAO.getAttemptsPerQuiz());
            request.setAttribute("roleDistribution", statisticsDAO.getUserRoleDistribution());

            request.getRequestDispatcher("/jsp/adminDashboard.jsp").forward(request, response);
        } else {
            response.sendRedirect(request.getContextPath() + "/login");
        }
    }
}