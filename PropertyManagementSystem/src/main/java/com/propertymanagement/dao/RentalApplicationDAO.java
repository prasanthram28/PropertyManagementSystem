package com.propertymanagement.dao;

import java.sql.*;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import com.propertymanagement.model.RentalApplication;
import com.propertymanagement.util.DBConnection;

public class RentalApplicationDAO {
	public boolean submitApplication(int propertyId, int tenantId, Date startDate, int durationMonths, String notes) {
		String checkSql = "SELECT COUNT(*) FROM rental_applications WHERE property_id = ? AND tenant_id = ? AND status = 'Pending'";
		String insSql = "INSERT INTO rental_applications (property_id, tenant_id, start_date, duration_months, notes, status) VALUES (?, ?, ?, ?, ?, 'Pending')";
		try (Connection conn = DBConnection.getConnection()) {
			try (PreparedStatement cp = conn.prepareStatement(checkSql)) {
				cp.setInt(1, propertyId);
				cp.setInt(2, tenantId);
				try (ResultSet rs = cp.executeQuery()) {
					if (rs.next() && rs.getInt(1) > 0)
						return false;
				}
			}
			try (PreparedStatement ps = conn.prepareStatement(insSql)) {
				ps.setInt(1, propertyId);
				ps.setInt(2, tenantId);
				ps.setDate(3, startDate);
				ps.setInt(4, durationMonths);
				ps.setString(5, notes);
				return ps.executeUpdate() > 0;
			}
		} catch (SQLException e) {
			e.printStackTrace();
			return false;
		}
	}

	public List<RentalApplication> getPendingApplications() {
		List<RentalApplication> list = new ArrayList<>();
		String sql = "SELECT a.*, p.title AS property_title, p.city AS property_city, p.monthly_rent, u.name AS tenant_name, u.email AS tenant_email "
				+ "FROM rental_applications a JOIN properties p ON a.property_id = p.property_id JOIN users u ON a.tenant_id = u.user_id "
				+ "WHERE a.status = 'Pending' ORDER BY a.created_at DESC";
		try (Connection conn = DBConnection.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql);
				ResultSet rs = ps.executeQuery()) {
			while (rs.next())
				list.add(mapRow(rs));
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return list;
	}

	public List<RentalApplication> getApplicationsByTenantId(int tenantId) {
		List<RentalApplication> list = new ArrayList<>();
		String sql = "SELECT a.*, p.title AS property_title, p.city AS property_city, p.monthly_rent, u.name AS tenant_name, u.email AS tenant_email "
				+ "FROM rental_applications a JOIN properties p ON a.property_id = p.property_id JOIN users u ON a.tenant_id = u.user_id "
				+ "WHERE a.tenant_id = ? ORDER BY a.created_at DESC";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, tenantId);
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next())
					list.add(mapRow(rs));
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return list;
	}

	public boolean approveApplication(int applicationId) {
		String sel = "SELECT a.*, p.monthly_rent FROM rental_applications a JOIN properties p ON a.property_id = p.property_id WHERE a.application_id = ? AND a.status = 'Pending'";
		String insRental = "INSERT INTO rentals (property_id, tenant_id, start_date, end_date, monthly_rent) VALUES (?, ?, ?, ?, ?)";
		String updProp = "UPDATE properties SET status = 'Occupied' WHERE property_id = ?";
		String updApp = "UPDATE rental_applications SET status = 'Approved' WHERE application_id = ?";
		String rejOthers = "UPDATE rental_applications SET status = 'Rejected' WHERE property_id = ? AND application_id <> ? AND status = 'Pending'";
		Connection conn = null;
		try {
			conn = DBConnection.getConnection();
			conn.setAutoCommit(false);
			int propId, tenId, dur;
			Date start;
			double rent;
			try (PreparedStatement ps = conn.prepareStatement(sel)) {
				ps.setInt(1, applicationId);
				try (ResultSet rs = ps.executeQuery()) {
					if (!rs.next())
						return false;
					propId = rs.getInt("property_id");
					tenId = rs.getInt("tenant_id");
					start = rs.getDate("start_date");
					dur = rs.getInt("duration_months");
					rent = rs.getDouble("monthly_rent");
				}
			}
			Date end = Date.valueOf(start.toLocalDate().plusMonths(dur));
			try (PreparedStatement ps1 = conn.prepareStatement(insRental);
					PreparedStatement ps2 = conn.prepareStatement(updProp);
					PreparedStatement ps3 = conn.prepareStatement(updApp);
					PreparedStatement ps4 = conn.prepareStatement(rejOthers)) {
				ps1.setInt(1, propId);
				ps1.setInt(2, tenId);
				ps1.setDate(3, start);
				ps1.setDate(4, end);
				ps1.setDouble(5, rent);
				ps1.executeUpdate();
				ps2.setInt(1, propId);
				ps2.executeUpdate();
				ps3.setInt(1, applicationId);
				ps3.executeUpdate();
				ps4.setInt(1, propId);
				ps4.setInt(2, applicationId);
				ps4.executeUpdate();
			}
			conn.commit();
			return true;
		} catch (SQLException e) {
			e.printStackTrace();
			if (conn != null)
				try {
					conn.rollback();
				} catch (SQLException ex) {
				}
			return false;
		} finally {
			if (conn != null)
				try {
					conn.setAutoCommit(true);
					conn.close();
				} catch (SQLException ex) {
				}
		}
	}

	public boolean rejectApplication(int applicationId) {
		String sql = "UPDATE rental_applications SET status = 'Rejected' WHERE application_id = ?";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, applicationId);
			return ps.executeUpdate() > 0;
		} catch (SQLException e) {
			e.printStackTrace();
			return false;
		}
	}

	private RentalApplication mapRow(ResultSet rs) throws SQLException {
		RentalApplication a = new RentalApplication();
		a.setApplicationId(rs.getInt("application_id"));
		a.setPropertyId(rs.getInt("property_id"));
		a.setTenantId(rs.getInt("tenant_id"));
		a.setStartDate(rs.getDate("start_date"));
		a.setDurationMonths(rs.getInt("duration_months"));
		a.setNotes(rs.getString("notes"));
		a.setStatus(rs.getString("status"));
		a.setCreatedAt(rs.getTimestamp("created_at"));
		a.setPropertyTitle(rs.getString("property_title"));
		a.setPropertyCity(rs.getString("property_city"));
		a.setMonthlyRent(rs.getDouble("monthly_rent"));
		a.setTenantName(rs.getString("tenant_name"));
		a.setTenantEmail(rs.getString("tenant_email"));
		return a;
	}
}
