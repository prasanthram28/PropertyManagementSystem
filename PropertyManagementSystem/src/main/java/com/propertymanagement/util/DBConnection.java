package com.propertymanagement.util;

import java.io.IOException;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

public class DBConnection {
	private static String url;
	private static String user;
	private static String password;

	static {
		try {
			Class.forName("com.mysql.cj.jdbc.Driver");
			Properties props = new Properties();
			try (InputStream is = DBConnection.class.getClassLoader().getResourceAsStream("db.properties")) {
				if (is == null) {
					throw new RuntimeException("db.properties not found in src/main/java/db.properties");
				}
				props.load(is);
				url = props.getProperty("db.url");
				user = props.getProperty("db.user");
				password = props.getProperty("db.password");
			}
		} catch (ClassNotFoundException e) {
			throw new RuntimeException("MySQL JDBC Driver not found. Add mysql-connector-j JAR to WEB-INF/lib.", e);
		} catch (IOException e) {
			throw new RuntimeException("Failed to load db.properties.", e);
		}
	}

	public static Connection getConnection() throws SQLException {
		return DriverManager.getConnection(url, user, password);
	}
}
