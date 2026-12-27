<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, com.propertymanagement.model.Property, com.propertymanagement.model.User, com.propertymanagement.util.HtmlUtil" %>
<%
    User user = (User) session.getAttribute("user");
    List<Property> properties = (List<Property>) request.getAttribute("properties");
    String initials = (user.getName() != null && !user.getName().isEmpty()) ? user.getName().substring(0, 1).toUpperCase() : "A";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Properties - Property Management System</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <header class="topbar">
        <div class="topbar-left">
            <a href="${pageContext.request.contextPath}/property?action=dashboard" class="brand">Property Management System</a>
            <span class="console-pill">Admin Console</span>
        </div>
        <div class="topbar-right">
            <a href="${pageContext.request.contextPath}/profile" class="user-chip">
                <div class="avatar"><%= initials %></div>
                <div class="user-meta"><strong><%= HtmlUtil.escape(user.getName()) %></strong><span><%= HtmlUtil.escape(user.getEmail()) %></span></div>
            </a>
            <a href="${pageContext.request.contextPath}/logout" class="btn-logout">Logout</a>
        </div>
    </header>
    <div class="app-layout">
        <aside class="sidebar">
            <ul class="sidebar-nav">
                <li><a href="${pageContext.request.contextPath}/property?action=dashboard">Dashboard Overview</a></li>
                <li><a href="${pageContext.request.contextPath}/property?action=list" class="active">Manage Properties</a></li>
                <li><a href="${pageContext.request.contextPath}/admin/add-property.jsp">+ Add Property</a></li>
            </ul>
            <div class="sidebar-footer">
                <div><span class="status-dot"></span>Server: Apache Tomcat 9</div>
                <div><span class="status-dot"></span>Database: MySQL 8</div>
            </div>
        </aside>
        <main class="main-content">
            <div class="page-header">
                <div><h2>Manage Properties</h2><div class="breadcrumb">Home / Admin / <span>All Properties</span></div></div>
                <div class="toolbar">
                    <a href="${pageContext.request.contextPath}/export?type=properties" class="btn btn-outline">Export CSV</a>
                    <a href="${pageContext.request.contextPath}/admin/add-property.jsp" class="btn btn-success">+ Add New Property</a>
                </div>
            </div>
            <section class="panel">
                <div class="panel-header">
                    <h3>Property Inventory</h3>
                    <div class="toolbar">
                        <input type="text" id="searchInput" class="search-input" placeholder="Search title, city or address..." onkeyup="applyPage(1)">
                        <select id="typeFilter" class="filter-select" onchange="applyPage(1)">
                            <option value="">All Types</option><option value="Apartment">Apartment</option><option value="Townhouse">Townhouse</option><option value="House">House</option><option value="Condo">Condo</option>
                        </select>
                        <select id="statusFilter" class="filter-select" onchange="applyPage(1)">
                            <option value="">All Status</option><option value="Available">Available</option><option value="Occupied">Occupied</option>
                        </select>
                    </div>
                </div>
                <div class="table-responsive">
                    <table id="propTable">
                        <thead><tr><th>ID</th><th>Property</th><th>Type</th><th>City</th><th>Monthly Rent</th><th>Beds</th><th>Status</th><th>Actions</th></tr></thead>
                        <tbody>
                            <% if (properties != null && !properties.isEmpty()) {
                                for (Property p : properties) {
                                    String img = HtmlUtil.propertyImage(p.getImagePath(), p.getPropertyType()); %>
                                <tr class="prop-row"
                                    data-search="<%= HtmlUtil.escape((p.getTitle()+" "+p.getAddress()+" "+p.getCity()).toLowerCase()) %>"
                                    data-type="<%= HtmlUtil.escape(p.getPropertyType().toLowerCase()) %>"
                                    data-status="<%= HtmlUtil.escape(p.getStatus().toLowerCase()) %>">
                                    <td>#<%= p.getPropertyId() %></td>
                                    <td>
                                        <div class="prop-cell">
                                            <img src="${pageContext.request.contextPath}/<%= HtmlUtil.escape(img) %>" class="prop-thumb" alt="Property">
                                            <div class="prop-meta"><strong><%= HtmlUtil.escape(p.getTitle()) %></strong><span><%= HtmlUtil.escape(p.getAddress()) %></span></div>
                                        </div>
                                    </td>
                                    <td><%= HtmlUtil.escape(p.getPropertyType()) %></td>
                                    <td><%= HtmlUtil.escape(p.getCity()) %></td>
                                    <td><strong>$<%= String.format("%,.2f", p.getMonthlyRent()) %></strong></td>
                                    <td><%= p.getBedrooms() %> BR</td>
                                    <td><span class="badge <%= "Available".equalsIgnoreCase(p.getStatus())?"badge-available":"badge-occupied" %>"><%= HtmlUtil.escape(p.getStatus()) %></span></td>
                                    <td>
                                        <div class="action-group">
                                            <a href="${pageContext.request.contextPath}/property?action=edit&id=<%= p.getPropertyId() %>" class="btn btn-sm btn-outline">Edit</a>
                                            <a href="${pageContext.request.contextPath}/property?action=delete&id=<%= p.getPropertyId() %>" class="btn btn-sm btn-danger-soft" onclick="return confirm('Delete this property?');">Delete</a>
                                        </div>
                                    </td>
                                </tr>
                            <% } } else { %>
                                <tr><td colspan="8" style="text-align:center;padding:28px;color:#6b7280;">No properties found.</td></tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
                <div class="pagination-bar"><span id="pageInfo"></span><div class="pagination-controls" id="pageControls"></div></div>
            </section>
        </main>
    </div>
    <script>
        var perPage = 8;
        function applyPage(page) {
            var q = document.getElementById("searchInput").value.toLowerCase();
            var t = document.getElementById("typeFilter").value.toLowerCase();
            var s = document.getElementById("statusFilter").value.toLowerCase();
            var rows = Array.from(document.querySelectorAll("#propTable tbody tr.prop-row"));
            var matched = rows.filter(function(r) {
                var ok = r.dataset.search.indexOf(q) > -1 && (t === "" || r.dataset.type === t) && (s === "" || r.dataset.status === s);
                r.style.display = "none"; return ok;
            });
            var total = Math.max(1, Math.ceil(matched.length / perPage));
            if (page > total) page = total;
            var start = (page - 1) * perPage;
            matched.slice(start, start + perPage).forEach(function(r) { r.style.display = ""; });
            document.getElementById("pageInfo").innerText = "Showing " + (matched.length ? start + 1 : 0) + "–" + Math.min(start + perPage, matched.length) + " of " + matched.length;
            var c = document.getElementById("pageControls"); c.innerHTML = "";
            for (var i = 1; i <= total; i++) {
                (function(n) {
                    var b = document.createElement("button"); b.className = "page-btn" + (n === page ? " active" : "");
                    b.innerText = n; b.onclick = function() { applyPage(n); }; c.appendChild(b);
                })(i);
            }
        }
        window.addEventListener("DOMContentLoaded", function() { applyPage(1); });
    </script>
</body>
</html>
