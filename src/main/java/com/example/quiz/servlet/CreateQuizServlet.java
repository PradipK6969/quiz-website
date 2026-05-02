package com.example.quiz.servlet;

import com.example.quiz.dao.QuizDAO;
import com.example.quiz.dao.QuestionDAO;
import com.example.quiz.model.Quiz;
import com.example.quiz.model.Question;
import com.example.quiz.model.Option;
import com.example.quiz.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/createQuiz")
public class CreateQuizServlet extends HttpServlet {
    private QuizDAO quizDAO;
    private QuestionDAO questionDAO;

    @Override
    public void init() {
        quizDAO = new QuizDAO();
        questionDAO = new QuestionDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if (user != null && "admin".equals(user.getRole())) {
            request.getRequestDispatcher("/jsp/createQuiz.jsp").forward(request, response);
        } else {
            response.sendRedirect(request.getContextPath() + "/login");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User adminUser = (session != null) ? (User) session.getAttribute("user") : null;

        if (adminUser == null || !"admin".equals(adminUser.getRole())) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String quizTitle = request.getParameter("quizTitle");
        String quizDescription = request.getParameter("quizDescription");
        String quizCategory = request.getParameter("quizCategory");
        int duration = Integer.parseInt(request.getParameter("durationMinutes"));

        Quiz newQuiz = new Quiz();
        newQuiz.setTitle(quizTitle);
        newQuiz.setDescription(quizDescription);
        newQuiz.setCategory(quizCategory);
        newQuiz.setCreatedByAdminId(adminUser.getId());
        newQuiz.setDurationMinutes(duration);

        int quizId = quizDAO.createQuiz(newQuiz);

        if (quizId > 0) {
            // Handle multiple questions logic here
            response.sendRedirect(request.getContextPath() + "/adminDashboard?message=Quiz+Created");
        } else {
            request.setAttribute("errorMessage", "Failed to create quiz.");
            request.getRequestDispatcher("/jsp/createQuiz.jsp").forward(request, response);
        }
    }
}