package com.example.quiz.servlet;

import com.example.quiz.dao.QuestionDAO;
import com.example.quiz.dao.QuizDAO;
import com.example.quiz.model.Option;
import com.example.quiz.model.Question;
import com.example.quiz.model.Quiz;
import com.example.quiz.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/submitQuiz")
public class SubmitQuizServlet extends HttpServlet {
    private QuizDAO quizDAO;
    private QuestionDAO questionDAO;

    @Override
    public void init() {
        quizDAO = new QuizDAO();
        questionDAO = new QuestionDAO();
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        int quizId = Integer.parseInt(request.getParameter("quizId"));
        Quiz quiz = quizDAO.getQuizById(quizId);

        int score = 0;
        int totalQuestions = quiz.getQuestions().size();
        Map<Integer, Integer> userAnswers = new HashMap<>();
        Map<Integer, Boolean> answerCorrectness = new HashMap<>();

        for (Question question : quiz.getQuestions()) {
            String paramName = "question_" + question.getId();
            String selectedOptionIdStr = request.getParameter(paramName);

            if (selectedOptionIdStr != null && !selectedOptionIdStr.isEmpty()) {
                int selectedOptionId = Integer.parseInt(selectedOptionIdStr);
                userAnswers.put(question.getId(), selectedOptionId);
                Option selectedOption = questionDAO.getOptionById(selectedOptionId);
                if (selectedOption != null && selectedOption.isCorrect()) {
                    score++;
                    answerCorrectness.put(question.getId(), true);
                } else {
                    answerCorrectness.put(question.getId(), false);
                }
            } else {
                answerCorrectness.put(question.getId(), false);
            }
        }

        // ... (Logic to calculate score and save attempt) ...

        int attemptId = questionDAO.saveQuizAttempt(user.getId(), quizId, score);
        for (Map.Entry<Integer, Integer> entry : userAnswers.entrySet()) {
            questionDAO.saveUserAnswer(attemptId, entry.getKey(), entry.getValue(), answerCorrectness.get(entry.getKey()));
        }

// FETCH RECOMMENDATIONS
        List<Quiz> recommended = quizDAO.getRecommendedQuizzes(quizId, user.getId(), 3);
        request.setAttribute("recommendedQuizzes", recommended);

// --- CRUCIAL FIX: EXPLICITLY SET THESE ATTRIBUTES ---
        request.setAttribute("score", Integer.valueOf(score));
        request.setAttribute("totalQuestions", Integer.valueOf(totalQuestions));
        request.setAttribute("attemptId", Integer.valueOf(attemptId));
        request.setAttribute("quiz", quiz);
        request.setAttribute("userAnswers", userAnswers);
        request.setAttribute("answerCorrectness", answerCorrectness);

        request.getRequestDispatcher("/jsp/quizResult.jsp").forward(request, response);
    }
}