<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.propertymanagement.model.User, com.propertymanagement.util.HtmlUtil" %>
<%
    User user = (User) session.getAttribute("user");
    String initials = (user != null && user.getName() != null && !user.getName().isEmpty())
            ? user.getName().substring(0, 1).toUpperCase() : "A";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Add New Property — PropEase India</title>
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
                <h2>Add New Property</h2>
                <p>List a new residence in your PropEase India portfolio.</p>
            </div>
            <a href="${pageContext.request.contextPath}/property?action=dashboard" class="btn btn-outline btn-sm">&larr; Cancel &amp; Return</a>
        </div>

        <% if (request.getAttribute("error") != null) { %>
            <div class="alert alert-error"><%= HtmlUtil.escape((String) request.getAttribute("error")) %></div>
        <% } %>

        <form action="${pageContext.request.contextPath}/property" method="post" class="form-card-pro">
            <input type="hidden" name="action" value="add">

            <div class="form-card-pro-header">
                <h3>Property Specifications</h3>
                <span class="badge badge-available">INR (&#8377;) Listing</span>
            </div>

            <div class="form-card-pro-body">
                <div class="form-grid">
                    <div class="form-group">
                        <label>Property Title</label>
                        <input type="text" name="title" required placeholder="e.g., Banjara Hills Skyline Villa">
                    </div>
                    <div class="form-group">
                        <label>Property Type</label>
                        <select name="propertyType" required>
                            <option value="Apartment">Apartment</option>
                            <option value="Townhouse">Townhouse</option>
                            <option value="House">House</option>
                            <option value="Condo">Condo</option>
                        </select>
                    </div>
                </div>

                <div class="form-grid">
                    <div class="form-group">
                        <label>Street Address / Locality</label>
                        <input type="text" name="address" required placeholder="e.g., Road No. 12, Banjara Hills">
                    </div>
                    <div class="form-group">
                        <label>City &amp; State</label>
                        <input type="text" name="city" required placeholder="e.g., Hyderabad, Telangana">
                    </div>
                </div>

                <div class="form-grid">
                    <div class="form-group">
                        <label>Monthly Rent (&#8377; INR)</label>
                        <input type="number" name="monthlyRent" step="100" min="1000" required placeholder="e.g., 35000">
                    </div>
                    <div class="form-group">
                        <label>Bedrooms (BHK)</label>
                        <input type="number" name="bedrooms" min="1" max="10" value="2" required>
                    </div>
                </div>

                <div class="form-grid">
                    <div class="form-group">
                        <label>Availability Status</label>
                        <select name="status">
                            <option value="Available" selected>Available</option>
                            <option value="Occupied">Occupied</option>
                        </select>
                    </div>
                    <div class="form-group">
                        <label>Property Image URL</label>
                        <input type="text" id="imagePathInput" name="imagePath"
                               value="https://images.unsplash.com/photo-1545324418-cc1a3fa10c00?auto=format&fit=crop&w=800&q=80"
                               placeholder="Paste image URL or select a preset below">
                    </div>
                </div>

                <div class="form-group" style="margin-bottom:0;">
                    <label>Quick Architectural Photo Presets</label>
                    <div class="photo-preset-grid">
                        <button type="button" class="photo-preset-btn selected" onclick="pickPhoto(this, 'https://images.unsplash.com/photo-1545324418-cc1a3fa10c00?auto=format&fit=crop&w=800&q=80')">
                            <img src="https://images.unsplash.com/photo-1545324418-cc1a3fa10c00?auto=format&fit=crop&w=400&q=70" alt="Apartment">
                            <span>Modern Apartment</span>
                        </button>
                        <button type="button" class="photo-preset-btn" onclick="pickPhoto(this, 'https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=800&q=80')">
                            <img src="https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=400&q=70" alt="Townhouse">
                            <span>Luxury Villa</span>
                        </button>
                        <button type="button" class="photo-preset-btn" onclick="pickPhoto(this, 'https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=800&q=80')">
                            <img src="https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=400&q=70" alt="Condo">
                            <span>Premium Condo</span>
                        </button>
                        <button type="button" class="photo-preset-btn" onclick="pickPhoto(this, 'https://images.unsplash.com/photo-1600596542815-ffad4c1539a9?auto=format&fit=crop&w=800&q=80')">
                            <img src="https://images.unsplash.com/photo-1600596542815-ffad4c1539a9?auto=format&fit=crop&w=400&q=70" alt="House">
                            <span>Garden House</span>
                        </button>
                    </div>
                </div>
            </div>

            <div class="form-card-pro-footer">
                <a href="${pageContext.request.contextPath}/property?action=dashboard" class="btn btn-outline">Cancel</a>
                <button type="submit" class="btn btn-success">Publish Property</button>
            </div>
        </form>
    </main>

    <script>
        function pickPhoto(btn, url) {
            document.getElementById("imagePathInput").value = url;
            document.querySelectorAll(".photo-preset-btn").forEach(function(b) { b.classList.remove("selected"); });
            btn.classList.add("selected");
        }
    </script>
</body>
</html>
