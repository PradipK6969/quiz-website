package com.example.quiz.servlet;

import com.example.quiz.dao.StatisticsDAO;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet("/home")
public class HomeServlet extends HttpServlet {
    private StatisticsDAO statisticsDAO = new StatisticsDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Fetch real-time stats to show off on the landing page
        request.setAttribute("totalQuizzes", statisticsDAO.getTotalQuizzes());
        request.setAttribute("totalUsers", statisticsDAO.getTotalUsers());

        request.getRequestDispatcher("/index.jsp").forward(request, response);
    }
}