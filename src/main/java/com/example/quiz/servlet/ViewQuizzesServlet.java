package com.example.quiz.servlet;

import com.example.quiz.dao.QuizDAO;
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

@WebServlet("/viewQuizzes")
public class ViewQuizzesServlet extends HttpServlet {
    private QuizDAO quizDAO = new QuizDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String search = request.getParameter("search");
        String cat = request.getParameter("category");

        List<Quiz> quizzes;
        if ((search != null && !search.isEmpty()) || (cat != null && !cat.isEmpty())) {
            quizzes = quizDAO.searchQuizzes(search, cat);
        } else {
            quizzes = quizDAO.getAllQuizzes();
        }

        request.setAttribute("quizzes", quizzes);
        request.getRequestDispatcher("/jsp/viewQuizzes.jsp").forward(request, response);
    }
}