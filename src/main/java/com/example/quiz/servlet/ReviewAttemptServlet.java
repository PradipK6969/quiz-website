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
import java.util.List;
import java.util.Map;

@WebServlet("/reviewAttempt")
public class ReviewAttemptServlet extends HttpServlet {
    private StatisticsDAO statsDAO = new StatisticsDAO();

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if (user == null) {
            response.sendRedirect("login");
            return;
        }

        int attemptId = Integer.parseInt(request.getParameter("attemptId"));

        // Security check: Get details to verify the user owns this attempt
        Map<String, Object> details = statsDAO.getAttemptDetails(attemptId);
        if (details.isEmpty() || !details.get("username").equals(user.getUsername())) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        List<Map<String, Object>> reviewData = statsDAO.getAttemptReview(attemptId);
        request.setAttribute("reviewData", reviewData);
        request.setAttribute("quizTitle", details.get("quizTitle"));

        request.getRequestDispatcher("/jsp/reviewAttempt.jsp").forward(request, response);
    }
}