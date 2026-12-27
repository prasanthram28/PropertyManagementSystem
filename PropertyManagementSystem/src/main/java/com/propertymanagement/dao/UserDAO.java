package com.propertymanagement.dao;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import com.propertymanagement.model.User;
import com.propertymanagement.util.DBConnection;
import com.propertymanagement.util.PasswordUtil;

public class UserDAO {
	public User login(String email, String plainPassword) {
		String sql = "SELECT * FROM users WHERE email = ?";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setString(1, email);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					String stored = rs.getString("password");
					if (PasswordUtil.verifyPassword(plainPassword, stored)) {
						int userId = rs.getInt("user_id");
						if (!PasswordUtil.isHashed(stored)) {
							updatePasswordHash(userId, PasswordUtil.hashPassword(plainPassword));
						}
						return new User(userId, rs.getString("name"), rs.getString("email"), stored,
								rs.getString("role"));
					}
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return null;
	}

	public boolean registerTenant(User user) {
		String sql = "INSERT INTO users (name, email, password, role) VALUES (?, ?, ?, 'TENANT')";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setString(1, user.getName());
			ps.setString(2, user.getEmail());
			ps.setString(3, PasswordUtil.hashPassword(user.getPassword()));
			return ps.executeUpdate() > 0;
		} catch (SQLException e) {
			e.printStackTrace();
			return false;
		}
	}

	public User getUserById(int userId) {
		String sql = "SELECT * FROM users WHERE user_id = ?";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, userId);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return new User(rs.getInt("user_id"), rs.getString("name"), rs.getString("email"),
							rs.getString("password"), rs.getString("role"));
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return null;
	}

	public boolean updateProfile(int userId, String name, String email) {
		String sql = "UPDATE users SET name = ?, email = ? WHERE user_id = ?";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setString(1, name);
			ps.setString(2, email);
			ps.setInt(3, userId);
			return ps.executeUpdate() > 0;
		} catch (SQLException e) {
			e.printStackTrace();
			return false;
		}
	}

	public boolean changePassword(int userId, String currentPlain, String newPlain) {
		User existing = getUserById(userId);
		if (existing == null || !PasswordUtil.verifyPassword(currentPlain, existing.getPassword()))
			return false;
		return updatePasswordHash(userId, PasswordUtil.hashPassword(newPlain));
	}

	private boolean updatePasswordHash(int userId, String hashed) {
		String sql = "UPDATE users SET password = ? WHERE user_id = ?";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setString(1, hashed);
			ps.setInt(2, userId);
			return ps.executeUpdate() > 0;
		} catch (SQLException e) {
			e.printStackTrace();
			return false;
		}
	}

	public List<User> getAllTenants() {
		List<User> list = new ArrayList<>();
		String sql = "SELECT user_id, name, email, role FROM users WHERE role = 'TENANT' ORDER BY user_id DESC";
		try (Connection conn = DBConnection.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql);
				ResultSet rs = ps.executeQuery()) {
			while (rs.next()) {
				User u = new User();
				u.setUserId(rs.getInt("user_id"));
				u.setName(rs.getString("name"));
				u.setEmail(rs.getString("email"));
				u.setRole(rs.getString("role"));
				list.add(u);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return list;
	}
}
