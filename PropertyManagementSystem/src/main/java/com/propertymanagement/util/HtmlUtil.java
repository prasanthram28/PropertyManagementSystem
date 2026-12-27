package com.propertymanagement.util;

public class HtmlUtil {

	public static String escape(String input) {
		if (input == null) {
			return "";
		}
		StringBuilder sb = new StringBuilder(input.length());
		for (int i = 0; i < input.length(); i++) {
			char c = input.charAt(i);
			switch (c) {
			case '&':
				sb.append("&amp;");
				break;
			case '<':
				sb.append("&lt;");
				break;
			case '>':
				sb.append("&gt;");
				break;
			case '"':
				sb.append("&quot;");
				break;
			case '\'':
				sb.append("&#x27;");
				break;
			default:
				sb.append(c);
			}
		}
		return sb.toString();
	}

	public static String escapeJs(String input) {
		if (input == null) {
			return "";
		}
		return input.replace("\\", "\\\\").replace("'", "\\'").replace("\"", "\\\"").replace("\r", "").replace("\n",
				" ");
	}

	public static String propertyImage(String imagePath, String propertyType) {
		if (imagePath != null && !imagePath.trim().isEmpty()) {
			return imagePath;
		}
		if (propertyType == null) {
			return "images/properties/apartment.svg";
		}
		switch (propertyType.toLowerCase()) {
		case "townhouse":
			return "images/properties/townhouse.svg";
		case "condo":
			return "images/properties/condo.svg";
		case "house":
			return "images/properties/house.svg";
		default:
			return "images/properties/apartment.svg";
		}
	}
}
