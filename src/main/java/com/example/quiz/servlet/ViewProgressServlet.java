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

@WebServlet("/viewProgress")
public class ViewProgressServlet extends HttpServlet {
    private StatisticsDAO statsDAO = new StatisticsDAO();

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if (user == null) {
            response.sendRedirect("login");
            return;
        }

        List<Map<String, Object>> history = statsDAO.getUserAttemptHistory(user.getId());
        request.setAttribute("attemptHistory", history);
        request.getRequestDispatcher("/jsp/userProgress.jsp").forward(request, response);
    }
}