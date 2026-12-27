package com.propertymanagement.controller;

import java.io.File;
import java.io.IOException;
import java.nio.file.Paths;
import java.sql.Date;
import java.time.LocalDate;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import com.propertymanagement.dao.*;
import com.propertymanagement.model.*;

@WebServlet("/property")
@MultipartConfig(fileSizeThreshold = 1024 * 1024, maxFileSize = 1024 * 1024 * 5, maxRequestSize = 1024 * 1024 * 10)
public class PropertyServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;
	private PropertyDAO propertyDAO = new PropertyDAO();
	private UserDAO userDAO = new UserDAO();
	private RentalDAO rentalDAO = new RentalDAO();
	private RentalApplicationDAO applicationDAO = new RentalApplicationDAO();
	private PaymentDAO paymentDAO = new PaymentDAO();
	private MaintenanceDAO maintenanceDAO = new MaintenanceDAO();

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate, private");
		response.setHeader("Pragma", "no-cache");
		response.setDateHeader("Expires", 0);

		HttpSession session = request.getSession(false);
		User user = (session != null) ? (User) session.getAttribute("user") : null;
		if (user == null) {
			response.sendRedirect(request.getContextPath() + "/login.jsp");
			return;
		}

		boolean isAdmin = "ADMIN".equalsIgnoreCase(user.getRole());
		String action = request.getParameter("action");
		if (action == null)
			action = isAdmin ? "dashboard" : "tenantDashboard";

		switch (action) {
		case "dashboard":
			if (!isAdmin) {
				response.sendRedirect("property?action=tenantDashboard");
				return;
			}
			request.setAttribute("properties", propertyDAO.getAllProperties());
			request.setAttribute("tenants", userDAO.getAllTenants());
			request.setAttribute("rentals", rentalDAO.getAllRentals());
			request.setAttribute("pendingApplications", applicationDAO.getPendingApplications());
			request.setAttribute("payments", paymentDAO.getAllPayments());
			request.setAttribute("collectedRevenue", paymentDAO.getTotalCollectedRevenue());
			request.setAttribute("maintenanceRequests", maintenanceDAO.getAllRequests());
			request.getRequestDispatcher("admin/dashboard.jsp").forward(request, response);
			break;

		case "list":
			if (!isAdmin) {
				response.sendRedirect("property?action=tenantDashboard");
				return;
			}
			request.setAttribute("properties", propertyDAO.getAllProperties());
			request.setAttribute("tenants", userDAO.getAllTenants());
			request.getRequestDispatcher("admin/view-properties.jsp").forward(request, response);
			break;

		case "edit":
			if (!isAdmin) {
				response.sendRedirect("property?action=tenantDashboard");
				return;
			}
			request.setAttribute("property", propertyDAO.getPropertyById(Integer.parseInt(request.getParameter("id"))));
			request.getRequestDispatcher("admin/edit-property.jsp").forward(request, response);
			break;

		case "delete":
			if (!isAdmin) {
				response.sendRedirect("property?action=tenantDashboard");
				return;
			}
			int deleteId = Integer.parseInt(request.getParameter("id"));
			session.setAttribute(propertyDAO.deleteProperty(deleteId) ? "flashSuccess" : "flashError",
					"Property #" + deleteId + " removed.");
			response.sendRedirect("dashboard".equals(request.getParameter("from")) ? "property?action=dashboard"
					: "property?action=list");
			break;

		case "endLease":
			if (!isAdmin) {
				response.sendRedirect("property?action=tenantDashboard");
				return;
			}
			String rentalIdParam = request.getParameter("rentalId");
			int propId = Integer.parseInt(request.getParameter("propertyId"));
			boolean ended = (rentalIdParam != null && !rentalIdParam.isEmpty())
					? rentalDAO.endRental(Integer.parseInt(rentalIdParam), propId)
					: rentalDAO.endRentalByPropertyId(propId);
			session.setAttribute(ended ? "flashSuccess" : "flashError",
					ended ? "Lease terminated. Property is now Available." : "Could not terminate lease.");
			response.sendRedirect("property?action=dashboard");
			break;

		case "approveApp":
			if (!isAdmin) {
				response.sendRedirect("property?action=tenantDashboard");
				return;
			}
			boolean approved = applicationDAO.approveApplication(Integer.parseInt(request.getParameter("id")));
			session.setAttribute(approved ? "flashSuccess" : "flashError",
					approved ? "Application approved and active lease created!" : "Unable to approve application.");
			response.sendRedirect("property?action=dashboard");
			break;

		case "rejectApp":
			if (!isAdmin) {
				response.sendRedirect("property?action=tenantDashboard");
				return;
			}
			boolean rejected = applicationDAO.rejectApplication(Integer.parseInt(request.getParameter("id")));
			session.setAttribute(rejected ? "flashSuccess" : "flashError",
					rejected ? "Rental application rejected." : "Unable to reject application.");
			response.sendRedirect("property?action=dashboard");
			break;

		case "tenantDashboard":
			if (isAdmin) {
				response.sendRedirect("property?action=dashboard");
				return;
			}
			request.setAttribute("assignedProperty", propertyDAO.getAssignedPropertyByTenantId(user.getUserId()));
			request.setAttribute("activeRental", rentalDAO.getRentalByTenantId(user.getUserId()));
			request.setAttribute("availableProperties", propertyDAO.getAvailableProperties());
			request.setAttribute("myApplications", applicationDAO.getApplicationsByTenantId(user.getUserId()));
			request.setAttribute("myPayments", paymentDAO.getPaymentsByTenantId(user.getUserId()));
			request.setAttribute("myMaintenance", maintenanceDAO.getRequestsByTenantId(user.getUserId()));
			request.getRequestDispatcher("tenant/dashboard.jsp").forward(request, response);
			break;

		case "vacateLease":
			if (isAdmin) {
				response.sendRedirect("property?action=dashboard");
				return;
			}
			Rental r = rentalDAO.getRentalByTenantId(user.getUserId());
			if (r != null && rentalDAO.endRental(r.getRentalId(), r.getPropertyId())) {
				session.setAttribute("flashSuccess", "Lease vacated successfully. Property is now available.");
			} else {
				session.setAttribute("flashError", "No active lease found.");
			}
			response.sendRedirect("property?action=tenantDashboard");
			break;

		default:
			response.sendRedirect("login.jsp");
			break;
		}
	}

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		HttpSession session = request.getSession(false);
		User user = (session != null) ? (User) session.getAttribute("user") : null;
		if (user == null) {
			response.sendRedirect(request.getContextPath() + "/login.jsp");
			return;
		}

		boolean isAdmin = "ADMIN".equalsIgnoreCase(user.getRole());
		String action = request.getParameter("action");

		if ("applyProperty".equals(action)) {
			if (isAdmin) {
				response.sendRedirect("property?action=dashboard");
				return;
			}
			int propertyId = Integer.parseInt(request.getParameter("propertyId"));
			String startDateStr = request.getParameter("startDate");
			int durationMonths = Integer.parseInt(request.getParameter("durationMonths"));
			String notes = request.getParameter("notes");
			if (rentalDAO.getRentalByTenantId(user.getUserId()) != null) {
				session.setAttribute("flashError",
						"You already have an active lease. Vacate it before applying for another home.");
				response.sendRedirect("property?action=tenantDashboard");
				return;
			}
			LocalDate start = (startDateStr != null && !startDateStr.isEmpty()) ? LocalDate.parse(startDateStr)
					: LocalDate.now();
			boolean ok = applicationDAO.submitApplication(propertyId, user.getUserId(), Date.valueOf(start),
					durationMonths, notes);
			session.setAttribute(ok ? "flashSuccess" : "flashError",
					ok ? "Application submitted! Waiting for Admin review."
							: "You already have a pending application for this property.");
			response.sendRedirect("property?action=tenantDashboard");
			return;
		}

		if (!isAdmin) {
			response.sendRedirect("property?action=tenantDashboard");
			return;
		}

		if ("add".equals(action)) {
			Property p = new Property();
			p.setTitle(request.getParameter("title"));
			p.setPropertyType(request.getParameter("propertyType"));
			p.setAddress(request.getParameter("address"));
			p.setCity(request.getParameter("city"));
			p.setMonthlyRent(Double.parseDouble(request.getParameter("monthlyRent")));
			p.setBedrooms(Integer.parseInt(request.getParameter("bedrooms")));
			p.setStatus(request.getParameter("status"));

			String uploaded = handleImageUpload(request);
			String imageUrl = request.getParameter("imagePath");
			p.setImagePath(uploaded != null ? uploaded
					: (imageUrl != null && !imageUrl.trim().isEmpty() ? imageUrl.trim() : null));

			session.setAttribute(propertyDAO.addProperty(p) ? "flashSuccess" : "flashError",
					"Property '" + p.getTitle() + "' saved.");
			response.sendRedirect("property?action=dashboard");

		} else if ("update".equals(action)) {
			int propId = Integer.parseInt(request.getParameter("propertyId"));
			Property existing = propertyDAO.getPropertyById(propId);
			Property p = new Property();
			p.setPropertyId(propId);
			p.setTitle(request.getParameter("title"));
			p.setPropertyType(request.getParameter("propertyType"));
			p.setAddress(request.getParameter("address"));
			p.setCity(request.getParameter("city"));
			p.setMonthlyRent(Double.parseDouble(request.getParameter("monthlyRent")));
			p.setBedrooms(Integer.parseInt(request.getParameter("bedrooms")));
			p.setStatus(request.getParameter("status"));

			String up = handleImageUpload(request);
			String imageUrl = request.getParameter("imagePath");
			if (up != null) {
				p.setImagePath(up);
			} else if (imageUrl != null && !imageUrl.trim().isEmpty()) {
				p.setImagePath(imageUrl.trim());
			} else {
				p.setImagePath(existing != null ? existing.getImagePath() : null);
			}

			session.setAttribute(propertyDAO.updateProperty(p) ? "flashSuccess" : "flashError",
					"Property #" + propId + " updated.");
			response.sendRedirect("property?action=dashboard");

		} else if ("assignTenant".equals(action)) {
			int propId = Integer.parseInt(request.getParameter("propertyId"));
			int tenId = Integer.parseInt(request.getParameter("tenantId"));
			String startStr = request.getParameter("startDate");
			int dur = Integer.parseInt(request.getParameter("durationMonths"));
			Property prop = propertyDAO.getPropertyById(propId);
			if (prop != null) {
				LocalDate start = (startStr != null && !startStr.isEmpty()) ? LocalDate.parse(startStr)
						: LocalDate.now();
				boolean ok = rentalDAO.createRental(propId, tenId, Date.valueOf(start),
						Date.valueOf(start.plusMonths(dur)), prop.getMonthlyRent());
				session.setAttribute(ok ? "flashSuccess" : "flashError",
						ok ? "Tenant assigned to '" + prop.getTitle() + "'." : "Assignment failed.");
			}
			response.sendRedirect("property?action=dashboard");
		}
	}

	private String handleImageUpload(HttpServletRequest request) {
		try {
			if (request.getContentType() == null || !request.getContentType().toLowerCase().startsWith("multipart/")) {
				return null;
			}
			Part part = request.getPart("propertyImage");
			if (part == null || part.getSize() == 0)
				return null;
			String fileName = Paths.get(part.getSubmittedFileName()).getFileName().toString();
			String lower = fileName.toLowerCase();
			if (!(lower.endsWith(".jpg") || lower.endsWith(".jpeg") || lower.endsWith(".png")
					|| lower.endsWith(".webp")))
				return null;
			String unique = "prop_" + System.currentTimeMillis() + fileName.substring(fileName.lastIndexOf('.'));
			String dirPath = getServletContext().getRealPath("") + File.separator + "uploads" + File.separator
					+ "properties";
			File dir = new File(dirPath);
			if (!dir.exists())
				dir.mkdirs();
			part.write(dirPath + File.separator + unique);
			return "uploads/properties/" + unique;
		} catch (Exception e) {
			e.printStackTrace();
			return null;
		}
	}
}
