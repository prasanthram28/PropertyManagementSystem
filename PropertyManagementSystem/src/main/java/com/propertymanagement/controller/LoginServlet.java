package com.propertymanagement.controller;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import com.propertymanagement.dao.UserDAO;
import com.propertymanagement.model.User;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;
	private UserDAO userDAO = new UserDAO();

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		String email = request.getParameter("email");
		String password = request.getParameter("password");
		User user = userDAO.login(email, password);

		if (user != null) {
			// Rotate session ID to prevent session fixation
			HttpSession oldSession = request.getSession(false);
			if (oldSession != null) {
				oldSession.invalidate();
			}

			HttpSession session = request.getSession(true);
			session.setAttribute("user", user);
			session.setAttribute("loginUserAgent", request.getHeader("User-Agent"));
			session.setMaxInactiveInterval(30 * 60); // 30 minutes

			response.sendRedirect("ADMIN".equalsIgnoreCase(user.getRole()) ? "property?action=dashboard"
					: "property?action=tenantDashboard");
		} else {
			request.setAttribute("error", "Invalid email or password.");
			request.getRequestDispatcher("login.jsp").forward(request, response);
		}
	}
}
