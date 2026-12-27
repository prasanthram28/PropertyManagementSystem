package com.propertymanagement.util;

import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.security.spec.InvalidKeySpecException;
import java.util.Base64;
import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;

public class PasswordUtil {
	private static final int ITERATIONS = 65536;
	private static final int KEY_LENGTH = 256;
	private static final String ALGORITHM = "PBKDF2WithHmacSHA256";

	public static String hashPassword(String plainPassword) {
		try {
			byte[] salt = new byte[16];
			new SecureRandom().nextBytes(salt);
			byte[] hash = pbkdf2(plainPassword.toCharArray(), salt);
			return Base64.getEncoder().encodeToString(salt) + ":" + Base64.getEncoder().encodeToString(hash);
		} catch (Exception e) {
			throw new RuntimeException("Error hashing password", e);
		}
	}

	public static boolean verifyPassword(String plainPassword, String storedPassword) {
		if (plainPassword == null || storedPassword == null)
			return false;
		if (!storedPassword.contains(":")) {
			return plainPassword.equals(storedPassword);
		}
		try {
			String[] parts = storedPassword.split(":");
			if (parts.length != 2)
				return false;
			byte[] salt = Base64.getDecoder().decode(parts[0]);
			byte[] expectedHash = Base64.getDecoder().decode(parts[1]);
			byte[] actualHash = pbkdf2(plainPassword.toCharArray(), salt);
			if (actualHash.length != expectedHash.length)
				return false;
			int diff = 0;
			for (int i = 0; i < actualHash.length; i++) {
				diff |= actualHash[i] ^ expectedHash[i];
			}
			return diff == 0;
		} catch (Exception e) {
			return false;
		}
	}

	public static boolean isHashed(String storedPassword) {
		return storedPassword != null && storedPassword.contains(":");
	}

	private static byte[] pbkdf2(char[] password, byte[] salt)
			throws NoSuchAlgorithmException, InvalidKeySpecException {
		PBEKeySpec spec = new PBEKeySpec(password, salt, ITERATIONS, KEY_LENGTH);
		SecretKeyFactory skf = SecretKeyFactory.getInstance(ALGORITHM);
		return skf.generateSecret(spec).getEncoded();
	}
}
