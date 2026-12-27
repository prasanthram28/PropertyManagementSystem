package com.propertymanagement.controller;

import java.io.IOException;
import java.sql.Date;
import java.time.LocalDate;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import com.propertymanagement.dao.*;
import com.propertymanagement.model.*;

@WebServlet("/payment")
public class PaymentServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;
	private PaymentDAO paymentDAO = new PaymentDAO();
	private RentalDAO rentalDAO = new RentalDAO();

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		HttpSession session = request.getSession(false);
		User user = (User) session.getAttribute("user");
		if ("payRent".equals(request.getParameter("action"))) {
			Rental active = rentalDAO.getRentalByTenantId(user.getUserId());
			if (active == null) {
				session.setAttribute("flashError", "No active lease found.");
				response.sendRedirect("property?action=tenantDashboard");
				return;
			}
			String month = request.getParameter("billingMonth");
			String method = request.getParameter("paymentMethod");
			boolean ok = paymentDAO.recordPayment(active.getRentalId(), user.getUserId(), active.getMonthlyRent(),
					month, method, "Paid", Date.valueOf(LocalDate.now()));
			session.setAttribute(ok ? "flashSuccess" : "flashError", ok
					? "Payment of $" + String.format("%,.2f", active.getMonthlyRent()) + " for " + month + " completed!"
					: "Payment failed.");
			response.sendRedirect("property?action=tenantDashboard");
		}
	}
}
