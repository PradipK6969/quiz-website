package com.example.quiz.servlet.admin;

import com.example.quiz.dao.UserDAO;
import com.example.quiz.model.User;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;
import java.util.Map;

@WebServlet("/admin/exportUsers")
public class ExportUsersServlet extends HttpServlet {
    private UserDAO userDAO = new UserDAO();

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User admin = (session != null) ? (User) session.getAttribute("user") : null;

        // Security: Only admins can export
        if (admin == null || !"admin".equals(admin.getRole())) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        // 1. Set the headers to force a CSV download
        response.setContentType("text/csv");
        response.setHeader("Content-Disposition", "attachment; filename=QuizMaster_User_Report.csv");

        // 2. Generate the CSV content
        try (PrintWriter writer = response.getWriter()) {
            // Write Column Headers
            writer.println("Username,Email,Role,Quizzes Taken,Average Score (%)");

            List<Map<String, Object>> data = userDAO.getUserSummaryReport();
            for (Map<String, Object> row : data) {
                writer.println(String.format("%s,%s,%s,%s,%s%%",
                        row.get("username"),
                        row.get("email"),
                        row.get("role"),
                        row.get("attempts"),
                        row.get("avg_score")
                ));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}