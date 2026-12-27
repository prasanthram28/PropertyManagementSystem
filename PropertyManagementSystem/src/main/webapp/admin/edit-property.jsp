<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.propertymanagement.model.Property, com.propertymanagement.model.User, com.propertymanagement.util.HtmlUtil" %>
<%
    User user = (User) session.getAttribute("user");
    Property p = (Property) request.getAttribute("property");
    String initials = (user != null && user.getName() != null && !user.getName().isEmpty())
            ? user.getName().substring(0, 1).toUpperCase() : "A";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Edit Property — PropEase India</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body class="tenant-portal-v6">

    <header class="topbar">
        <div class="topbar-left">
            <a href="${pageContext.request.contextPath}/property?action=dashboard" class="brand-logo-wrap">
                <div class="brand-logo-badge">
                    <svg width="24" height="24" viewBox="0 0 24 24" fill="none">
                        <path d="M3 10.2L12 3L21 10.2" stroke="#FFFFFF" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/>
                        <path d="M5.5 9.5V19.5C5.5 20.05 5.95 20.5 6.5 20.5H17.5C18.05 20.5 18.5 20.05 18.5 19.5V9.5" stroke="#FFFFFF" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
                        <rect x="9.5" y="13.5" width="5" height="7" rx="1" fill="#38BDF8"/>
                        <rect x="10.2" y="8.5" width="3.6" height="2.6" rx="0.6" fill="#FFFFFF"/>
                    </svg>
                </div>
                <div class="brand-logo-text">
                    <div class="brand-wordmark">PropEase <span class="brand-wordmark-accent">India</span></div>
                    <span class="brand-tagline">Real Estate Suite</span>
                </div>
            </a>
            <span class="console-pill" style="margin-left:8px;">Admin Console</span>
        </div>

        <div class="topbar-right">
            <a href="${pageContext.request.contextPath}/property?action=dashboard" class="btn btn-sm btn-outline" style="color:#ffffff;border-color:rgba(255,255,255,0.22);">&larr; Back to Dashboard</a>
            <a href="${pageContext.request.contextPath}/profile" class="user-chip">
                <div class="avatar"><%= initials %></div>
                <div class="user-meta">
                    <strong><%= user != null ? HtmlUtil.escape(user.getName()) : "Admin" %></strong>
                    <span>Super Admin</span>
                </div>
            </a>
            <a href="${pageContext.request.contextPath}/logout" class="btn-logout">Logout</a>
        </div>
    </header>

    <main class="subpage-container">
        <div class="subpage-header">
            <div>
                <h2>Edit Property <%= p != null ? "#" + p.getPropertyId() : "" %></h2>
                <p>Update pricing, status, address, or architectural photo.</p>
            </div>
            <a href="${pageContext.request.contextPath}/property?action=dashboard" class="btn btn-outline btn-sm">&larr; Back</a>
        </div>

        <% if (p != null) { %>
        <form action="${pageContext.request.contextPath}/property" method="post" class="form-card-pro">
            <input type="hidden" name="action" value="update">
            <input type="hidden" name="propertyId" value="<%= p.getPropertyId() %>">

            <div class="form-card-pro-header">
                <h3><%= HtmlUtil.escape(p.getTitle()) %></h3>
                <span class="badge <%= "Available".equalsIgnoreCase(p.getStatus()) ? "badge-available" : "badge-occupied" %>"><%= HtmlUtil.escape(p.getStatus()) %></span>
            </div>

            <div class="form-card-pro-body">
                <div class="form-grid">
                    <div class="form-group">
                        <label>Property Title</label>
                        <input type="text" name="title" value="<%= HtmlUtil.escape(p.getTitle()) %>" required>
                    </div>
                    <div class="form-group">
                        <label>Property Type</label>
                        <select name="propertyType" required>
                            <option value="Apartment" <%= "Apartment".equals(p.getPropertyType()) ? "selected" : "" %>>Apartment</option>
                            <option value="Townhouse" <%= "Townhouse".equals(p.getPropertyType()) ? "selected" : "" %>>Townhouse</option>
                            <option value="House" <%= "House".equals(p.getPropertyType()) ? "selected" : "" %>>House</option>
                            <option value="Condo" <%= "Condo".equals(p.getPropertyType()) ? "selected" : "" %>>Condo</option>
                        </select>
                    </div>
                </div>

                <div class="form-grid">
                    <div class="form-group">
                        <label>Street Address / Locality</label>
                        <input type="text" name="address" value="<%= HtmlUtil.escape(p.getAddress()) %>" required>
                    </div>
                    <div class="form-group">
                        <label>City &amp; State</label>
                        <input type="text" name="city" value="<%= HtmlUtil.escape(p.getCity()) %>" required>
                    </div>
                </div>

                <div class="form-grid">
                    <div class="form-group">
                        <label>Monthly Rent (&#8377; INR)</label>
                        <input type="number" name="monthlyRent" step="100" min="1000" value="<%= p.getMonthlyRent() %>" required>
                    </div>
                    <div class="form-group">
                        <label>Bedrooms (BHK)</label>
                        <input type="number" name="bedrooms" min="1" max="10" value="<%= p.getBedrooms() %>" required>
                    </div>
                </div>

                <div class="form-grid">
                    <div class="form-group">
                        <label>Status</label>
                        <select name="status">
                            <option value="Available" <%= "Available".equalsIgnoreCase(p.getStatus()) ? "selected" : "" %>>Available</option>
                            <option value="Occupied" <%= "Occupied".equalsIgnoreCase(p.getStatus()) ? "selected" : "" %>>Occupied</option>
                        </select>
                    </div>
                    <div class="form-group">
                        <label>Property Image URL</label>
                        <input type="text" id="editImageInput" name="imagePath" value="<%= p.getImagePath() != null ? HtmlUtil.escape(p.getImagePath()) : "" %>">
                    </div>
                </div>
            </div>

            <div class="form-card-pro-footer">
                <a href="${pageContext.request.contextPath}/property?action=dashboard" class="btn btn-outline">Cancel</a>
                <button type="submit" class="btn btn-primary">Save Changes</button>
            </div>
        </form>
        <% } else { %>
            <div class="alert alert-error">Property not found.</div>
        <% } %>
    </main>
</body>
</html>
