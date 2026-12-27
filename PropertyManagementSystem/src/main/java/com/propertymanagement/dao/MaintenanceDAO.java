package com.propertymanagement.dao;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import com.propertymanagement.model.MaintenanceRequest;
import com.propertymanagement.util.DBConnection;

public class MaintenanceDAO {
	public boolean createRequest(int propertyId, int tenantId, String title, String description, String priority) {
		String sql = "INSERT INTO maintenance_requests (property_id, tenant_id, title, description, priority, status) VALUES (?, ?, ?, ?, ?, 'Open')";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, propertyId);
			ps.setInt(2, tenantId);
			ps.setString(3, title);
			ps.setString(4, description);
			ps.setString(5, priority);
			return ps.executeUpdate() > 0;
		} catch (SQLException e) {
			e.printStackTrace();
			return false;
		}
	}

	public boolean updateStatus(int requestId, String status) {
		String sql = "UPDATE maintenance_requests SET status = ? WHERE request_id = ?";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setString(1, status);
			ps.setInt(2, requestId);
			return ps.executeUpdate() > 0;
		} catch (SQLException e) {
			e.printStackTrace();
			return false;
		}
	}

	public List<MaintenanceRequest> getAllRequests() {
		List<MaintenanceRequest> list = new ArrayList<>();
		String sql = "SELECT m.*, p.title AS property_title, u.name AS tenant_name FROM maintenance_requests m "
				+ "JOIN properties p ON m.property_id = p.property_id JOIN users u ON m.tenant_id = u.user_id "
				+ "ORDER BY FIELD(m.status, 'Open', 'In Progress', 'Resolved'), m.created_at DESC";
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

	public List<MaintenanceRequest> getRequestsByTenantId(int tenantId) {
		List<MaintenanceRequest> list = new ArrayList<>();
		String sql = "SELECT m.*, p.title AS property_title, u.name AS tenant_name FROM maintenance_requests m "
				+ "JOIN properties p ON m.property_id = p.property_id JOIN users u ON m.tenant_id = u.user_id "
				+ "WHERE m.tenant_id = ? ORDER BY m.created_at DESC";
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

	private MaintenanceRequest mapRow(ResultSet rs) throws SQLException {
		MaintenanceRequest m = new MaintenanceRequest();
		m.setRequestId(rs.getInt("request_id"));
		m.setPropertyId(rs.getInt("property_id"));
		m.setTenantId(rs.getInt("tenant_id"));
		m.setTitle(rs.getString("title"));
		m.setDescription(rs.getString("description"));
		m.setPriority(rs.getString("priority"));
		m.setStatus(rs.getString("status"));
		m.setCreatedAt(rs.getTimestamp("created_at"));
		m.setPropertyTitle(rs.getString("property_title"));
		m.setTenantName(rs.getString("tenant_name"));
		return m;
	}
}
