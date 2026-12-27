package com.propertymanagement.model;

public class Property {
	private int propertyId;
	private String title;
	private String propertyType;
	private String address;
	private String city;
	private double monthlyRent;
	private int bedrooms;
	private String status;
	private String imagePath;

	public Property() {
	}

	public Property(int propertyId, String title, String propertyType, String address, String city, double monthlyRent,
			int bedrooms, String status, String imagePath) {
		this.propertyId = propertyId;
		this.title = title;
		this.propertyType = propertyType;
		this.address = address;
		this.city = city;
		this.monthlyRent = monthlyRent;
		this.bedrooms = bedrooms;
		this.status = status;
		this.imagePath = imagePath;
	}

	public int getPropertyId() {
		return propertyId;
	}

	public void setPropertyId(int propertyId) {
		this.propertyId = propertyId;
	}

	public String getTitle() {
		return title;
	}

	public void setTitle(String title) {
		this.title = title;
	}

	public String getPropertyType() {
		return propertyType;
	}

	public void setPropertyType(String propertyType) {
		this.propertyType = propertyType;
	}

	public String getAddress() {
		return address;
	}

	public void setAddress(String address) {
		this.address = address;
	}

	public String getCity() {
		return city;
	}

	public void setCity(String city) {
		this.city = city;
	}

	public double getMonthlyRent() {
		return monthlyRent;
	}

	public void setMonthlyRent(double monthlyRent) {
		this.monthlyRent = monthlyRent;
	}

	public int getBedrooms() {
		return bedrooms;
	}

	public void setBedrooms(int bedrooms) {
		this.bedrooms = bedrooms;
	}

	public String getStatus() {
		return status;
	}

	public void setStatus(String status) {
		this.status = status;
	}

	public String getImagePath() {
		return imagePath;
	}

	public void setImagePath(String imagePath) {
		this.imagePath = imagePath;
	}
}
