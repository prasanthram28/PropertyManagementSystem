package com.propertymanagement.controller;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import com.propertymanagement.dao.*;
import com.propertymanagement.model.*;

@WebServlet("/maintenance")
public class MaintenanceServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;
	private MaintenanceDAO maintenanceDAO = new MaintenanceDAO();
	private PropertyDAO propertyDAO = new PropertyDAO();

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		HttpSession session = request.getSession(false);
		User user = (User) session.getAttribute("user");
		String action = request.getParameter("action");

		if ("submit".equals(action)) {
			Property assigned = propertyDAO.getAssignedPropertyByTenantId(user.getUserId());
			if (assigned == null) {
				session.setAttribute("flashError",
						"You must have an assigned residence to submit a maintenance request.");
				response.sendRedirect("property?action=tenantDashboard");
				return;
			}
			boolean ok = maintenanceDAO.createRequest(assigned.getPropertyId(), user.getUserId(),
					request.getParameter("title"), request.getParameter("description"),
					request.getParameter("priority"));
			session.setAttribute(ok ? "flashSuccess" : "flashError",
					ok ? "Maintenance request submitted! Our team has been notified." : "Failed to submit request.");
			response.sendRedirect("property?action=tenantDashboard");

		} else if ("updateStatus".equals(action) && "ADMIN".equalsIgnoreCase(user.getRole())) {
			int reqId = Integer.parseInt(request.getParameter("requestId"));
			String status = request.getParameter("status");
			boolean ok = maintenanceDAO.updateStatus(reqId, status);
			session.setAttribute(ok ? "flashSuccess" : "flashError",
					ok ? "Maintenance ticket #" + reqId + " updated to " + status + "." : "Update failed.");
			response.sendRedirect("property?action=dashboard");
		}
	}
}
