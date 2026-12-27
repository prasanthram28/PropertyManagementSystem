package com.propertymanagement.dao;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import com.propertymanagement.model.Payment;
import com.propertymanagement.util.DBConnection;

public class PaymentDAO {
	public boolean recordPayment(int rentalId, int tenantId, double amount, String billingMonth, String method,
			String status, Date date) {
		String sql = "INSERT INTO payments (rental_id, tenant_id, amount, billing_month, payment_method, status, payment_date) VALUES (?, ?, ?, ?, ?, ?, ?)";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, rentalId);
			ps.setInt(2, tenantId);
			ps.setDouble(3, amount);
			ps.setString(4, billingMonth);
			ps.setString(5, method);
			ps.setString(6, status);
			ps.setDate(7, date);
			return ps.executeUpdate() > 0;
		} catch (SQLException e) {
			e.printStackTrace();
			return false;
		}
	}

	public List<Payment> getAllPayments() {
		List<Payment> list = new ArrayList<>();
		String sql = "SELECT pay.*, p.title AS property_title, u.name AS tenant_name FROM payments pay "
				+ "JOIN rentals r ON pay.rental_id = r.rental_id JOIN properties p ON r.property_id = p.property_id "
				+ "JOIN users u ON pay.tenant_id = u.user_id ORDER BY pay.payment_date DESC, pay.payment_id DESC";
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

	public List<Payment> getPaymentsByTenantId(int tenantId) {
		List<Payment> list = new ArrayList<>();
		String sql = "SELECT pay.*, p.title AS property_title, u.name AS tenant_name FROM payments pay "
				+ "JOIN rentals r ON pay.rental_id = r.rental_id JOIN properties p ON r.property_id = p.property_id "
				+ "JOIN users u ON pay.tenant_id = u.user_id WHERE pay.tenant_id = ? ORDER BY pay.payment_date DESC, pay.payment_id DESC";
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

	public double getTotalCollectedRevenue() {
		String sql = "SELECT COALESCE(SUM(amount), 0) FROM payments WHERE status = 'Paid'";
		try (Connection conn = DBConnection.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql);
				ResultSet rs = ps.executeQuery()) {
			if (rs.next())
				return rs.getDouble(1);
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return 0.0;
	}

	private Payment mapRow(ResultSet rs) throws SQLException {
		Payment p = new Payment();
		p.setPaymentId(rs.getInt("payment_id"));
		p.setRentalId(rs.getInt("rental_id"));
		p.setTenantId(rs.getInt("tenant_id"));
		p.setAmount(rs.getDouble("amount"));
		p.setBillingMonth(rs.getString("billing_month"));
		p.setPaymentMethod(rs.getString("payment_method"));
		p.setStatus(rs.getString("status"));
		p.setPaymentDate(rs.getDate("payment_date"));
		p.setPropertyTitle(rs.getString("property_title"));
		p.setTenantName(rs.getString("tenant_name"));
		return p;
	}
}
