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
import java.util.Map;

@WebServlet("/generateCertificate")
public class CertificateServlet extends HttpServlet {
    private StatisticsDAO statsDAO = new StatisticsDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // 1. Get the session and the user object
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        // 2. If no user is logged in, redirect to login
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        try {
            int attemptId = Integer.parseInt(request.getParameter("attemptId"));
            Map<String, Object> details = statsDAO.getAttemptDetails(attemptId);

            if (details == null || details.isEmpty()) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Attempt not found.");
                return;
            }

            // 3. Calculate percentage to enforce the 80% rule server-side
            int score = (int) details.get("score");
            int total = (int) details.get("total");
            double percentage = ((double) score / total) * 100;

            // 4. Security Check:
            // - Does the username in the attempt match the logged-in user?
            // - Is the score 80% or higher?
            if (!details.get("username").equals(user.getUsername()) || percentage < 80) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN, "You are not eligible for this certificate.");
                return;
            }

            // 5. If everything is okay, show the certificate
            request.setAttribute("cert", details);
            request.getRequestDispatcher("/jsp/certificate.jsp").forward(request, response);

        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid Attempt ID.");
        }
    }
}