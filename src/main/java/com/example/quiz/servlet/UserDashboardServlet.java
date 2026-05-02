package com.example.quiz.servlet;

import com.example.quiz.dao.QuizDAO;
import com.example.quiz.dao.StatisticsDAO;
import com.example.quiz.dao.UserDAO;
import com.example.quiz.model.Quiz;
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

@WebServlet("/userDashboard")
public class UserDashboardServlet extends HttpServlet {
    private QuizDAO quizDAO = new QuizDAO();
    private UserDAO userDAO = new UserDAO();
    private StatisticsDAO statisticsDAO = new StatisticsDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if (user != null && "user".equals(user.getRole())) {
            // 1. Fetch Basic Stats
            Map<String, Object> stats = userDAO.getUserStats(user.getId());
            request.setAttribute("stats", stats);

            // 2. NEW: Fetch Achievements (Badges)
            int attempts = (int) stats.get("totalAttempts");
            int certs = (int) stats.get("certificates");
            Map<String, Boolean> badges = userDAO.getUnlockedBadges(user.getId(), attempts, certs);
            request.setAttribute("badges", badges);

            // 3. Fetch Category Performance (for strengths/weaknesses)
            List<Map<String, Object>> performance = userDAO.getCategoryPerformance(user.getId());
            if (!performance.isEmpty()) {
                request.setAttribute("strongest", performance.get(0));
                if (performance.size() > 1) request.setAttribute("weakest", performance.get(performance.size() - 1));
            }

            // 4. Fetch Suggested Quizzes
            List<Quiz> allQuizzes = quizDAO.getAllQuizzes();
            request.setAttribute("suggestedQuizzes", allQuizzes.size() > 3 ? allQuizzes.subList(0, 3) : allQuizzes);

            request.setAttribute("recentActivity", statisticsDAO.getRecentActivity(user.getId()));

            request.getRequestDispatcher("/jsp/userDashboard.jsp").forward(request, response);
        } else {
            response.sendRedirect(request.getContextPath() + "/login");
        }
    }
}