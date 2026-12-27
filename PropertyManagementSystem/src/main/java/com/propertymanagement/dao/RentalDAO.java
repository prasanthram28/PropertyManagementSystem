package com.propertymanagement.dao;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import com.propertymanagement.model.Rental;
import com.propertymanagement.util.DBConnection;

public class RentalDAO {
	public boolean createRental(int propertyId, int tenantId, Date startDate, Date endDate, double monthlyRent) {
		String ins = "INSERT INTO rentals (property_id, tenant_id, start_date, end_date, monthly_rent) VALUES (?, ?, ?, ?, ?)";
		String upd = "UPDATE properties SET status = 'Occupied' WHERE property_id = ?";
		Connection conn = null;
		try {
			conn = DBConnection.getConnection();
			conn.setAutoCommit(false);
			try (PreparedStatement ps1 = conn.prepareStatement(ins);
					PreparedStatement ps2 = conn.prepareStatement(upd)) {
				ps1.setInt(1, propertyId);
				ps1.setInt(2, tenantId);
				ps1.setDate(3, startDate);
				ps1.setDate(4, endDate);
				ps1.setDouble(5, monthlyRent);
				ps1.executeUpdate();
				ps2.setInt(1, propertyId);
				ps2.executeUpdate();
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

	public boolean endRental(int rentalId, int propertyId) {
		String del = "DELETE FROM rentals WHERE rental_id = ?";
		String upd = "UPDATE properties SET status = 'Available' WHERE property_id = ?";
		Connection conn = null;
		try {
			conn = DBConnection.getConnection();
			conn.setAutoCommit(false);
			try (PreparedStatement ps1 = conn.prepareStatement(del);
					PreparedStatement ps2 = conn.prepareStatement(upd)) {
				ps1.setInt(1, rentalId);
				ps1.executeUpdate();
				ps2.setInt(1, propertyId);
				ps2.executeUpdate();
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

	public boolean endRentalByPropertyId(int propertyId) {
		String del = "DELETE FROM rentals WHERE property_id = ?";
		String upd = "UPDATE properties SET status = 'Available' WHERE property_id = ?";
		Connection conn = null;
		try {
			conn = DBConnection.getConnection();
			conn.setAutoCommit(false);
			try (PreparedStatement ps1 = conn.prepareStatement(del);
					PreparedStatement ps2 = conn.prepareStatement(upd)) {
				ps1.setInt(1, propertyId);
				ps1.executeUpdate();
				ps2.setInt(1, propertyId);
				ps2.executeUpdate();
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

	public List<Rental> getAllRentals() {
		List<Rental> list = new ArrayList<>();
		String sql = "SELECT r.*, p.title AS property_title, p.city AS property_city, u.name AS tenant_name, u.email AS tenant_email "
				+ "FROM rentals r JOIN properties p ON r.property_id = p.property_id JOIN users u ON r.tenant_id = u.user_id ORDER BY r.rental_id DESC";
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

	public Rental getRentalByTenantId(int tenantId) {
		String sql = "SELECT r.*, p.title AS property_title, p.city AS property_city, u.name AS tenant_name, u.email AS tenant_email "
				+ "FROM rentals r JOIN properties p ON r.property_id = p.property_id JOIN users u ON r.tenant_id = u.user_id WHERE r.tenant_id = ? ORDER BY r.rental_id DESC LIMIT 1";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, tenantId);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next())
					return mapRow(rs);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return null;
	}

	private Rental mapRow(ResultSet rs) throws SQLException {
		Rental r = new Rental();
		r.setRentalId(rs.getInt("rental_id"));
		r.setPropertyId(rs.getInt("property_id"));
		r.setTenantId(rs.getInt("tenant_id"));
		r.setStartDate(rs.getDate("start_date"));
		r.setEndDate(rs.getDate("end_date"));
		r.setMonthlyRent(rs.getDouble("monthly_rent"));
		r.setPropertyTitle(rs.getString("property_title"));
		r.setPropertyCity(rs.getString("property_city"));
		r.setTenantName(rs.getString("tenant_name"));
		r.setTenantEmail(rs.getString("tenant_email"));
		return r;
	}
}
