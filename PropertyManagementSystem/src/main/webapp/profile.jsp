<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.propertymanagement.model.User, com.propertymanagement.util.HtmlUtil" %>
<%
    User user = (User) session.getAttribute("user");
    boolean isAdmin = (user != null && "ADMIN".equalsIgnoreCase(user.getRole()));
    String dashUrl = request.getContextPath() + "/property?action=" + (isAdmin ? "dashboard" : "tenantDashboard");
    String initials = (user != null && user.getName() != null && !user.getName().isEmpty())
            ? user.getName().substring(0, 1).toUpperCase() : "U";

    String flashSuccess = (String) session.getAttribute("flashSuccess");
    String flashError = (String) session.getAttribute("flashError");
    if (flashSuccess != null) session.removeAttribute("flashSuccess");
    if (flashError != null) session.removeAttribute("flashError");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Account &amp; Security — PropEase India</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body class="tenant-portal-v6">

    <header class="topbar">
        <div class="topbar-left">
            <a href="<%= dashUrl %>" class="brand-logo-wrap">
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
            <span class="console-pill" style="margin-left:8px;"><%= isAdmin ? "Admin Console" : "Tenant Portal" %></span>
        </div>

        <div class="topbar-right">
            <a href="<%= dashUrl %>" class="btn btn-sm btn-outline" style="color:#ffffff;border-color:rgba(255,255,255,0.22);">&larr; Back to Dashboard</a>
            <a href="${pageContext.request.contextPath}/logout" class="btn-logout">Logout</a>
        </div>
    </header>

    <main class="subpage-container">
        <% if (flashSuccess != null) { %>
            <div class="flash-banner flash-success"><span>&#10003; <%= HtmlUtil.escape(flashSuccess) %></span><button class="flash-close" onclick="this.parentElement.remove()">&times;</button></div>
        <% } %>
        <% if (flashError != null) { %>
            <div class="flash-banner flash-error"><span>&#9888; <%= HtmlUtil.escape(flashError) %></span><button class="flash-close" onclick="this.parentElement.remove()">&times;</button></div>
        <% } %>
        <% if (request.getAttribute("success") != null) { %>
            <div class="alert alert-success"><%= HtmlUtil.escape((String) request.getAttribute("success")) %></div>
        <% } %>
        <% if (request.getAttribute("error") != null) { %>
            <div class="alert alert-error"><%= HtmlUtil.escape((String) request.getAttribute("error")) %></div>
        <% } %>

        <!-- Profile Hero Banner -->
        <div class="profile-hero-card">
            <div class="profile-hero-left">
                <div class="profile-avatar-lg"><%= initials %></div>
                <div>
                    <h3><%= user != null ? HtmlUtil.escape(user.getName()) : "" %></h3>
                    <span><%= user != null ? HtmlUtil.escape(user.getEmail()) : "" %> &middot; <%= isAdmin ? "Super Administrator" : "Verified Resident" %></span>
                </div>
            </div>
            <span class="badge badge-available" style="font-size:12px;padding:6px 12px;">Account Active</span>
        </div>

        <!-- Update Profile Card -->
        <form action="${pageContext.request.contextPath}/profile" method="post" class="form-card-pro">
            <input type="hidden" name="action" value="updateProfile">
            <div class="form-card-pro-header">
                <h3>Personal Information</h3>
            </div>
            <div class="form-card-pro-body">
                <div class="form-grid">
                    <div class="form-group">
                        <label>Full Name</label>
                        <input type="text" name="name" value="<%= user != null ? HtmlUtil.escape(user.getName()) : "" %>" required>
                    </div>
                    <div class="form-group">
                        <label>Email Address</label>
                        <input type="email" name="email" value="<%= user != null ? HtmlUtil.escape(user.getEmail()) : "" %>" required>
                    </div>
                </div>
            </div>
            <div class="form-card-pro-footer">
                <button type="submit" class="btn btn-primary">Save Profile</button>
            </div>
        </form>

        <!-- Change Password Card -->
        <form action="${pageContext.request.contextPath}/profile" method="post" class="form-card-pro" autocomplete="off">
            <input type="hidden" name="action" value="changePassword">
            <div class="form-card-pro-header">
                <h3>Security &amp; Password</h3>
                <span style="font-size:12px;color:#64748b;">PBKDF2-SHA256 Protected</span>
            </div>
            <div class="form-card-pro-body">
                <div class="form-group">
                    <label>Current Password</label>
                    <input type="password" name="currentPassword" autocomplete="new-password" required placeholder="Enter current password">
                </div>
                <div class="form-grid">
                    <div class="form-group">
                        <label>New Password</label>
                        <input type="password" name="newPassword" autocomplete="new-password" minlength="6" required placeholder="Enter new password">
                    </div>
                    <div class="form-group">
                        <label>Confirm New Password</label>
                        <input type="password" name="confirmPassword" autocomplete="new-password" minlength="6" required placeholder="Confirm new password">
                    </div>
                </div>
            </div>
            <div class="form-card-pro-footer">
                <a href="<%= dashUrl %>" class="btn btn-outline">Back to Dashboard</a>
                <button type="submit" class="btn btn-primary">Update Password</button>
            </div>
        </form>
    </main>
</body>
</html>
