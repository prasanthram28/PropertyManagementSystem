package com.propertymanagement.controller;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import com.propertymanagement.dao.UserDAO;
import com.propertymanagement.model.User;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;
	private UserDAO userDAO = new UserDAO();

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		String name = request.getParameter("name");
		String email = request.getParameter("email");
		String password = request.getParameter("password");
		if (password == null || password.length() < 6) {
			request.setAttribute("error", "Password must be at least 6 characters.");
			request.getRequestDispatcher("register.jsp").forward(request, response);
			return;
		}
		User u = new User();
		u.setName(name.trim());
		u.setEmail(email.trim());
		u.setPassword(password);
		if (userDAO.registerTenant(u)) {
			request.setAttribute("success", "Account created securely! Please sign in.");
			request.getRequestDispatcher("login.jsp").forward(request, response);
		} else {
			request.setAttribute("error", "Registration failed. Email may already be in use.");
			request.getRequestDispatcher("register.jsp").forward(request, response);
		}
	}
}
