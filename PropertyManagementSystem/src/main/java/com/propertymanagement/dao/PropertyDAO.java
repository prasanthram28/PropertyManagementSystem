package com.propertymanagement.dao;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import com.propertymanagement.model.Property;
import com.propertymanagement.util.DBConnection;

public class PropertyDAO {
	public boolean addProperty(Property p) {
		String sql = "INSERT INTO properties (title, property_type, address, city, monthly_rent, bedrooms, status, image_path) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setString(1, p.getTitle());
			ps.setString(2, p.getPropertyType());
			ps.setString(3, p.getAddress());
			ps.setString(4, p.getCity());
			ps.setDouble(5, p.getMonthlyRent());
			ps.setInt(6, p.getBedrooms());
			ps.setString(7, p.getStatus());
			ps.setString(8, p.getImagePath());
			return ps.executeUpdate() > 0;
		} catch (SQLException e) {
			e.printStackTrace();
			return false;
		}
	}

	public List<Property> getAllProperties() {
		List<Property> list = new ArrayList<>();
		String sql = "SELECT * FROM properties ORDER BY property_id DESC";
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

	public List<Property> getAvailableProperties() {
		List<Property> list = new ArrayList<>();
		String sql = "SELECT * FROM properties WHERE status = 'Available' ORDER BY property_id DESC";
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

	public Property getPropertyById(int id) {
		String sql = "SELECT * FROM properties WHERE property_id = ?";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, id);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next())
					return mapRow(rs);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return null;
	}

	public Property getAssignedPropertyByTenantId(int tenantId) {
		String sql = "SELECT p.* FROM properties p JOIN rentals r ON p.property_id = r.property_id WHERE r.tenant_id = ? ORDER BY r.rental_id DESC LIMIT 1";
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

	public boolean updateProperty(Property p) {
		String sql = "UPDATE properties SET title=?, property_type=?, address=?, city=?, monthly_rent=?, bedrooms=?, status=?, image_path=? WHERE property_id=?";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setString(1, p.getTitle());
			ps.setString(2, p.getPropertyType());
			ps.setString(3, p.getAddress());
			ps.setString(4, p.getCity());
			ps.setDouble(5, p.getMonthlyRent());
			ps.setInt(6, p.getBedrooms());
			ps.setString(7, p.getStatus());
			ps.setString(8, p.getImagePath());
			ps.setInt(9, p.getPropertyId());
			return ps.executeUpdate() > 0;
		} catch (SQLException e) {
			e.printStackTrace();
			return false;
		}
	}

	public boolean deleteProperty(int id) {
		String sql = "DELETE FROM properties WHERE property_id = ?";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, id);
			return ps.executeUpdate() > 0;
		} catch (SQLException e) {
			e.printStackTrace();
			return false;
		}
	}

	private Property mapRow(ResultSet rs) throws SQLException {
		return new Property(rs.getInt("property_id"), rs.getString("title"), rs.getString("property_type"),
				rs.getString("address"), rs.getString("city"), rs.getDouble("monthly_rent"), rs.getInt("bedrooms"),
				rs.getString("status"), rs.getString("image_path"));
	}
}
