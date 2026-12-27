package com.propertymanagement.controller;

import java.io.IOException;
import java.io.PrintWriter;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.propertymanagement.dao.PropertyDAO;
import com.propertymanagement.dao.RentalDAO;
import com.propertymanagement.model.Property;
import com.propertymanagement.model.Rental;

@WebServlet("/export")
public class ExportServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;
	private PropertyDAO propertyDAO = new PropertyDAO();
	private RentalDAO rentalDAO = new RentalDAO();

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {

		String type = request.getParameter("type");
		response.setContentType("text/csv; charset=UTF-8");

		if ("leases".equalsIgnoreCase(type)) {
			response.setHeader("Content-Disposition", "attachment; filename=\"active_leases.csv\"");
			try (PrintWriter out = response.getWriter()) {
				out.println("Lease ID,Property,City,Tenant Name,Tenant Email,Start Date,End Date,Monthly Rent");
				for (Rental r : rentalDAO.getAllRentals()) {
					out.printf("%d,%s,%s,%s,%s,%s,%s,%.2f%n", r.getRentalId(), csv(r.getPropertyTitle()),
							csv(r.getPropertyCity()), csv(r.getTenantName()), csv(r.getTenantEmail()),
							r.getStartDate() != null ? r.getStartDate().toString() : "",
							r.getEndDate() != null ? r.getEndDate().toString() : "", r.getMonthlyRent());
				}
			}
		} else {
			response.setHeader("Content-Disposition", "attachment; filename=\"properties_inventory.csv\"");
			try (PrintWriter out = response.getWriter()) {
				out.println("Property ID,Title,Type,Address,City,Monthly Rent,Bedrooms,Status");
				for (Property p : propertyDAO.getAllProperties()) {
					out.printf("%d,%s,%s,%s,%s,%.2f,%d,%s%n", p.getPropertyId(), csv(p.getTitle()),
							csv(p.getPropertyType()), csv(p.getAddress()), csv(p.getCity()), p.getMonthlyRent(),
							p.getBedrooms(), csv(p.getStatus()));
				}
			}
		}
	}

	private String csv(String v) {
		if (v == null) {
			return "";
		}
		return "\"" + v.replace("\"", "\"\"") + "\"";
	}
}
