package com.example.quiz.servlet;

import com.example.quiz.dao.UserDAO;
import com.example.quiz.model.User;
import com.example.quiz.util.PasswordUtil;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/profile")
public class ProfileServlet extends HttpServlet {
    private UserDAO userDAO = new UserDAO();

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect("login");
            return;
        }
        request.getRequestDispatcher("/jsp/profile.jsp").forward(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = (User) session.getAttribute("user");

        String email = request.getParameter("email");
        String newPassword = request.getParameter("password");

        String hashedPassword = null;
        if (newPassword != null && !newPassword.trim().isEmpty()) {
            hashedPassword = PasswordUtil.hashPassword(newPassword);
        }

        if (userDAO.updateSelfProfile(user.getId(), email, hashedPassword)) {
            user.setEmail(email); // Update the user object in the current session
            session.setAttribute("user", user);
            request.setAttribute("successMessage", "Profile updated successfully!");
        } else {
            request.setAttribute("errorMessage", "Failed to update profile. Email might be in use.");
        }
        request.getRequestDispatcher("/jsp/profile.jsp").forward(request, response);
    }
}