package com.propertymanagement.controller;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import com.propertymanagement.dao.UserDAO;
import com.propertymanagement.model.User;

@WebServlet("/profile")
public class ProfileServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;
	private UserDAO userDAO = new UserDAO();

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		request.getRequestDispatcher("profile.jsp").forward(request, response);
	}

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		HttpSession session = request.getSession(false);
		User user = (User) session.getAttribute("user");
		String action = request.getParameter("action");

		if ("updateInfo".equals(action)) {
			String name = request.getParameter("name").trim();
			String email = request.getParameter("email").trim();
			if (userDAO.updateProfile(user.getUserId(), name, email)) {
				user.setName(name);
				user.setEmail(email);
				session.setAttribute("user", user);
				session.setAttribute("flashSuccess", "Profile updated.");
			} else {
				session.setAttribute("flashError", "Could not update profile.");
			}
		} else if ("changePassword".equals(action)) {
			String cur = request.getParameter("currentPassword");
			String nw = request.getParameter("newPassword");
			String cf = request.getParameter("confirmPassword");
			if (nw == null || nw.length() < 6)
				session.setAttribute("flashError", "New password must be at least 6 characters.");
			else if (!nw.equals(cf))
				session.setAttribute("flashError", "Passwords do not match.");
			else if (userDAO.changePassword(user.getUserId(), cur, nw))
				session.setAttribute("flashSuccess", "Password changed securely.");
			else
				session.setAttribute("flashError", "Current password is incorrect.");
		}
		response.sendRedirect("profile");
	}
}
