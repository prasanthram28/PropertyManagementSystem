<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, java.time.LocalDate, java.time.format.DateTimeFormatter, com.propertymanagement.model.*, com.propertymanagement.util.HtmlUtil" %>
<%!
    private String resolveImg(String ctx, String imgPath, String type) {
        String p = HtmlUtil.propertyImage(imgPath, type);
        if (p.startsWith("http://") || p.startsWith("https://")) {
            return p;
        }
        return ctx + "/" + p;
    }
%>
<%
	User user = (User) session.getAttribute("user");
	if (user == null || !"ADMIN".equalsIgnoreCase(user.getRole())) {
	    response.sendRedirect(request.getContextPath() + "/login.jsp");
	    return;
	}

    List<Property> properties = (List<Property>) request.getAttribute("properties");
    List<User> tenants = (List<User>) request.getAttribute("tenants");
    List<Rental> rentals = (List<Rental>) request.getAttribute("rentals");
    List<RentalApplication> pendingApps = (List<RentalApplication>) request.getAttribute("pendingApplications");
    List<Payment> payments = (List<Payment>) request.getAttribute("payments");
    List<MaintenanceRequest> maintenanceList = (List<MaintenanceRequest>) request.getAttribute("maintenanceRequests");
    Double collectedObj = (Double) request.getAttribute("collectedRevenue");
    double collectedRevenue = (collectedObj != null) ? collectedObj : 0.0;

    String ctx = request.getContextPath();
    String flashSuccess = (String) session.getAttribute("flashSuccess");
    String flashError = (String) session.getAttribute("flashError");
    if (flashSuccess != null) session.removeAttribute("flashSuccess");
    if (flashError != null) session.removeAttribute("flashError");

    int totalProps = (properties != null) ? properties.size() : 0;
    int occupiedProps = 0, availableProps = 0;
    double activeMonthlyRent = 0.0;
    if (properties != null) {
        for (Property p : properties) {
            if ("Available".equalsIgnoreCase(p.getStatus())) {
                availableProps++;
            } else {
                occupiedProps++;
                activeMonthlyRent += p.getMonthlyRent();
            }
        }
    }

    int occupancyRate = (totalProps > 0) ? (int) Math.round((occupiedProps * 100.0) / totalProps) : 0;
    double ringCircumference = 2 * Math.PI * 19;
    double ringOffset = ringCircumference * (1.0 - (occupancyRate / 100.0));

    int totalRentals = (rentals != null) ? rentals.size() : 0;
    int totalTenants = (tenants != null) ? tenants.size() : 0;
    int pendingAppCount = (pendingApps != null) ? pendingApps.size() : 0;

    int activeMaint = 0, urgentMaint = 0;
    if (maintenanceList != null) {
        for (MaintenanceRequest m : maintenanceList) {
            if (!"Resolved".equalsIgnoreCase(m.getStatus())) {
                activeMaint++;
                if ("High".equalsIgnoreCase(m.getPriority())) urgentMaint++;
            }
        }
    }

    String initials = (user.getName() != null && !user.getName().isEmpty()) ? user.getName().substring(0, 1).toUpperCase() : "A";
    LocalDate today = LocalDate.now();
    String todayStr = today.toString();
    String formattedToday = today.format(DateTimeFormatter.ofPattern("EEE, MMM dd, yyyy"));
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>PropEase India — Admin Console</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <script>
    if (!sessionStorage.getItem("propease_tab_auth")) {
        window.location.replace("${pageContext.request.contextPath}/login.jsp");
    }
	</script>
    
</head>
<body class="tenant-portal-v6">

    <!-- 1. Fixed Top Navbar -->
    <header class="topbar">
        <div class="topbar-left">
            <a href="${pageContext.request.contextPath}/property?action=dashboard" class="brand-logo-wrap">
    <div class="brand-logo-badge">
        <svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
            <path d="M3 10.2L12 3L21 10.2" stroke="#FFFFFF" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/>
            <path d="M5.5 9.5V19.5C5.5 20.05 5.95 20.5 6.5 20.5H17.5C18.05 20.5 18.5 20.05 18.5 19.5V9.5" stroke="#FFFFFF" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
            <rect x="9.5" y="13.5" width="5" height="7" rx="1" fill="#38BDF8" fill-opacity="0.9"/>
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

        <div class="topbar-search">
            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                <circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/>
            </svg>
            <input type="text" id="globalSearch" placeholder="Search properties, tenants, leases, transactions..." onkeyup="syncGlobalSearch(this.value)">
        </div>

        <div class="topbar-right">
            <button type="button" class="notif-btn" title="Pending Applications & Maintenance" onclick="switchAdminTab('applications')">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                    <path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9"/><path d="M13.73 21a2 2 0 0 1-3.46 0"/>
                </svg>
                <% if (pendingAppCount > 0 || activeMaint > 0) { %><span class="notif-dot"></span><% } %>
            </button>
            <a href="${pageContext.request.contextPath}/profile" class="user-chip" title="Profile & Password Settings">
                <div class="avatar"><%= initials %></div>
                <div class="user-meta">
                    <strong><%= HtmlUtil.escape(user.getName()) %></strong>
                    <span>Super Admin &middot; Hyderabad</span>
                </div>
            </a>
            <a href="${pageContext.request.contextPath}/logout" class="btn-logout">Logout</a>
        </div>
    </header>

    <!-- 2. Dark Explorer Sidebar -->
    <aside class="sidebar-pro">
        <div>
            <div class="explorer-group-label">Explorer</div>
            <ul class="explorer-nav">
                <li>
                    <button type="button" id="btn-overview" class="active" onclick="switchAdminTab('overview')">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <rect x="3" y="3" width="7" height="7" rx="1"/><rect x="14" y="3" width="7" height="7" rx="1"/>
                            <rect x="14" y="14" width="7" height="7" rx="1"/><rect x="3" y="14" width="7" height="7" rx="1"/>
                        </svg>
                        Dashboard Overview
                    </button>
                </li>
                <li>
                    <button type="button" id="btn-properties" onclick="switchAdminTab('properties')">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M3 21h18M5 21V5a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2v16"/>
                        </svg>
                        Manage Properties (<%= totalProps %>)
                    </button>
                </li>
                <li>
                    <a href="${pageContext.request.contextPath}/admin/add-property.jsp">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <rect x="3" y="3" width="18" height="18" rx="2"/><line x1="12" y1="8" x2="12" y2="16"/><line x1="8" y1="12" x2="16" y2="12"/>
                        </svg>
                        Add Property
                    </a>
                </li>
                <li>
                    <button type="button" id="btn-leases" onclick="switchAdminTab('leases')">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/>
                        </svg>
                        Active Leases (<%= totalRentals %>)
                    </button>
                </li>
            </ul>

            <div class="explorer-group-label" style="margin-top:8px;">Resident &amp; Leases</div>
            <ul class="explorer-nav">
                <li>
                    <button type="button" id="btn-applications" onclick="switchAdminTab('applications')">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M16 4h2a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2h2"/>
                        </svg>
                        Rental Applications
                        <% if (pendingAppCount > 0) { %><span class="explorer-pill pill-amber"><%= pendingAppCount %> Pending</span><% } %>
                    </button>
                </li>
                <li>
                    <button type="button" id="btn-maintenance" onclick="switchAdminTab('maintenance')">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M14.7 6.3a1 1 0 0 0 0 1.4l1.6 1.6a1 1 0 0 0 1.4 0l3.77-3.77a6 6 0 0 1-7.94 7.94l-6.91 6.91a2.12 2.12 0 0 1-3-3l6.91-6.91a6 6 0 0 1 7.94-7.94l-3.76 3.76z"/>
                        </svg>
                        Maintenance Requests
                        <% if (activeMaint > 0) { %><span class="explorer-pill pill-amber"><%= activeMaint %> Active</span><% } %>
                    </button>
                </li>
                <li>
                    <button type="button" id="btn-payments" onclick="switchAdminTab('payments')">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <rect x="2" y="5" width="20" height="14" rx="2"/><line x1="2" y1="10" x2="22" y2="10"/>
                        </svg>
                        Rent Payments
                    </button>
                </li>
                <li>
                    <a href="${pageContext.request.contextPath}/export?type=properties">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="7 10 12 15 17 10"/><line x1="12" y1="15" x2="12" y2="3"/>
                        </svg>
                        Export CSV
                    </a>
                </li>
            </ul>

            <div class="explorer-group-label" style="margin-top:8px;">Settings</div>
            <ul class="explorer-nav">
                <li>
                    <a href="${pageContext.request.contextPath}/profile">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/>
                        </svg>
                        Account &amp; Security
                    </a>
                </li>
            </ul>
        </div>

        <div class="sidebar-pro-footer">
            <div><span class="status-dot"></span>Portal Online &middot; Super Admin &middot; India (IST)</div>
        </div>
    </aside>

    <!-- 3. Fixed Sticky Sub-Header Bar -->
    <div class="sticky-subbar">
        <div class="sticky-subbar-left">
            <h2>Admin Dashboard</h2>
            
        </div>
        <div class="sticky-subbar-right">
            <div class="header-meta-pill">
                <span>&#128197; <%= formattedToday %></span>
                <span>&middot;</span>
                <span>&#128205; Hyderabad, India (IST)</span>
            </div>
            <a href="${pageContext.request.contextPath}/admin/add-property.jsp" class="btn btn-success btn-sm">+ Add New Property</a>
            <a href="${pageContext.request.contextPath}/export?type=properties" class="btn btn-outline btn-sm">Export CSV</a>
        </div>
    </div>

    <!-- 4. Full-Width Main Content -->
    <div class="app-layout">
        <main class="main-content-v6">
            <% if (flashSuccess != null) { %>
                <div class="flash-banner flash-success"><span>&#10003; <%= HtmlUtil.escape(flashSuccess) %></span><button class="flash-close" onclick="this.parentElement.remove()">&times;</button></div>
            <% } %>
            <% if (flashError != null) { %>
                <div class="flash-banner flash-error"><span>&#9888; <%= HtmlUtil.escape(flashError) %></span><button class="flash-close" onclick="this.parentElement.remove()">&times;</button></div>
            <% } %>

            <!-- ==================== VIEW 1: DASHBOARD OVERVIEW ==================== -->
            <div id="view-overview" class="tab-view active-view">
                <!-- 4 Executive KPI Cards -->
                <section class="kpi-grid-4">
                    <div class="admin-kpi-card">
                        <div class="admin-kpi-left">
                            <span class="admin-kpi-title">Total Collected Revenue</span>
                            <div class="admin-kpi-value">&#8377;<%= String.format("%,.0f", collectedRevenue > 0 ? collectedRevenue : activeMonthlyRent) %></div>
                            <span class="admin-kpi-sub trend-green">&#8377;<%= String.format("%,.0f", activeMonthlyRent) %>/mo active leases</span>
                        </div>
                        <div class="admin-kpi-right">
                            <svg width="46" height="26" viewBox="0 0 46 26" fill="none">
                                <polyline points="2,22 14,13 24,16 42,4" stroke="#10b981" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>
                                <polyline points="35,4 42,4 42,11" stroke="#10b981" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>
                            </svg>
                            <span class="badge badge-available">INR</span>
                        </div>
                    </div>

                    <div class="admin-kpi-card">
                        <div class="admin-kpi-left">
                            <span class="admin-kpi-title">Occupancy Rate</span>
                            <div class="admin-kpi-value"><%= occupancyRate %>%</div>
                            <span class="admin-kpi-sub"><%= occupiedProps %> of <%= totalProps %> Units Occupied</span>
                        </div>
                        <div class="admin-kpi-right">
                            <svg width="48" height="48" viewBox="0 0 48 48">
                                <circle cx="24" cy="24" r="19" fill="none" stroke="#e5e7eb" stroke-width="4.5"/>
                                <circle cx="24" cy="24" r="19" fill="none" stroke="#7c3aed" stroke-width="4.5"
                                        stroke-dasharray="<%= String.format("%.2f", ringCircumference) %>"
                                        stroke-dashoffset="<%= String.format("%.2f", ringOffset) %>"
                                        transform="rotate(-90 24 24)" stroke-linecap="round"/>
                                <text x="24" y="28" text-anchor="middle" font-size="11" font-weight="800" fill="#7c3aed"><%= occupancyRate %>%</text>
                            </svg>
                            <span class="admin-kpi-sub"><%= availableProps %> Available</span>
                        </div>
                    </div>

                    <div class="admin-kpi-card">
                        <div class="admin-kpi-left">
                            <span class="admin-kpi-title">Active Maintenance</span>
                            <div class="admin-kpi-value"><%= activeMaint %> Open</div>
                            <span class="admin-kpi-sub"><%= urgentMaint %> Urgent &middot; <%= Math.max(0, activeMaint - urgentMaint) %> Scheduled</span>
                        </div>
                        <div class="admin-kpi-right">
                            <div class="kpi-soft-icon kpi-soft-amber">
                                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M14.7 6.3a1 1 0 0 0 0 1.4l1.6 1.6a1 1 0 0 0 1.4 0l3.77-3.77a6 6 0 0 1-7.94 7.94l-6.91 6.91a2.12 2.12 0 0 1-3-3l6.91-6.91a6 6 0 0 1 7.94-7.94l-3.76 3.76z"/>
                                </svg>
                            </div>
                            <button type="button" class="badge badge-pending" style="border:none;cursor:pointer;" onclick="switchAdminTab('maintenance')">View Tickets</button>
                        </div>
                    </div>

                    <div class="admin-kpi-card">
                        <div class="admin-kpi-left">
                            <span class="admin-kpi-title">Pending Applications</span>
                            <div class="admin-kpi-value"><%= pendingAppCount %> Pending</div>
                            <span class="admin-kpi-sub"><%= totalTenants %> Registered Tenants</span>
                        </div>
                        <div class="admin-kpi-right">
                            <div class="kpi-soft-icon kpi-soft-orange">
                                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/>
                                </svg>
                            </div>
                            <button type="button" class="badge badge-pending" style="border:none;cursor:pointer;" onclick="switchAdminTab('applications')">Action Required</button>
                        </div>
                    </div>
                </section>

                <!-- Property Inventory & Management Table -->
                <section class="panel">
                    <div class="panel-header">
                        <div>
                            <h3>Property Inventory &amp; Management</h3>
                            <span style="font-size:12px;color:#6b7280;"><%= totalProps %> properties across India</span>
                        </div>
                        <div class="toolbar">
                            <input type="text" id="searchInput" class="search-input" placeholder="Search properties, city..." onkeyup="applyPagination(1)">
                            <select id="typeFilter" class="filter-select" onchange="applyPagination(1)">
                                <option value="">All Property Types</option>
                                <option value="Apartment">Apartment</option>
                                <option value="Townhouse">Townhouse</option>
                                <option value="House">House</option>
                                <option value="Condo">Condo</option>
                            </select>
                            <select id="statusFilter" class="filter-select" onchange="applyPagination(1)">
                                <option value="">All Statuses</option>
                                <option value="Available">Available</option>
                                <option value="Occupied">Occupied</option>
                            </select>
                        </div>
                    </div>

                    <div class="table-responsive">
                        <table id="propertyTable">
                            <thead>
                                <tr><th>Property</th><th>Type</th><th>Location</th><th>Price</th><th>Status</th><th style="text-align:right;">Actions</th></tr>
                            </thead>
                            <tbody>
                                <% if (properties != null && !properties.isEmpty()) {
                                    for (Property p : properties) {
                                        boolean isAvail = "Available".equalsIgnoreCase(p.getStatus());
                                        String img = resolveImg(ctx, p.getImagePath(), p.getPropertyType());
                                %>
                                    <tr class="prop-row"
                                        data-search="<%= HtmlUtil.escape((p.getTitle()+" "+p.getAddress()+" "+p.getCity()).toLowerCase()) %>"
                                        data-type="<%= HtmlUtil.escape(p.getPropertyType().toLowerCase()) %>"
                                        data-status="<%= HtmlUtil.escape(p.getStatus().toLowerCase()) %>">
                                        <td>
                                            <div class="prop-cell">
                                                <img src="<%= HtmlUtil.escape(img) %>" class="prop-thumb" alt="Property">
                                                <div class="prop-meta">
                                                    <strong><%= HtmlUtil.escape(p.getTitle()) %></strong>
                                                    <span><%= HtmlUtil.escape(p.getAddress()) %></span>
                                                </div>
                                            </div>
                                        </td>
                                        <td><%= HtmlUtil.escape(p.getPropertyType()) %></td>
                                        <td><%= HtmlUtil.escape(p.getCity()) %></td>
                                        <td><strong>&#8377;<%= String.format("%,.0f", p.getMonthlyRent()) %>/mo</strong></td>
                                        <td><span class="badge <%= isAvail ? "badge-available" : "badge-occupied" %>"><%= HtmlUtil.escape(p.getStatus()) %></span></td>
                                        <td>
                                            <div class="action-group" style="justify-content:flex-end;">
                                                <a href="${pageContext.request.contextPath}/property?action=edit&id=<%= p.getPropertyId() %>" class="btn btn-sm btn-outline">Edit</a>
                                                <% if (isAvail) { %>
                                                    <button type="button" class="btn btn-sm btn-outline" onclick="openAssignModal(<%= p.getPropertyId() %>, '<%= HtmlUtil.escapeJs(p.getTitle()) %>', <%= p.getMonthlyRent() %>)">Assign Tenant</button>
                                                <% } else { %>
                                                    <a href="${pageContext.request.contextPath}/property?action=endLease&propertyId=<%= p.getPropertyId() %>" class="btn btn-sm btn-outline" onclick="return confirm('End active lease and mark Available?');">End Lease</a>
                                                <% } %>
                                                <a href="${pageContext.request.contextPath}/property?action=delete&id=<%= p.getPropertyId() %>&from=dashboard" class="btn btn-sm btn-danger-soft" onclick="return confirm('Permanently delete this property?');">Delete</a>
                                            </div>
                                        </td>
                                    </tr>
                                <% } } else { %>
                                    <tr><td colspan="6" style="text-align:center;padding:28px;color:#6b7280;">No properties found. Click "+ Add New Property" to begin.</td></tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                    <div class="pagination-bar">
                        <span id="pageInfo"></span>
                        <div class="pagination-controls" id="pageControls"></div>
                    </div>
                </section>

                <!-- Bottom 2-Column Split: Pending Applications + Recent Rent Payments -->
                <div class="bottom-split-grid">
                    <section class="panel">
                        <div class="panel-header">
                            <h3>Pending Rental Applications (<%= pendingAppCount %>)</h3>
                        </div>
                        <div class="table-responsive">
                            <table>
                                <thead><tr><th>Tenant</th><th>Property</th><th>Applied</th><th>Actions</th></tr></thead>
                                <tbody>
                                    <% if (pendingApps != null && !pendingApps.isEmpty()) {
                                        for (RentalApplication app : pendingApps) { %>
                                        <tr>
                                            <td><strong><%= HtmlUtil.escape(app.getTenantName()) %></strong></td>
                                            <td><div class="prop-meta"><strong><%= HtmlUtil.escape(app.getPropertyTitle()) %></strong><span>&#8377;<%= String.format("%,.0f", app.getMonthlyRent()) %>/mo &middot; <%= app.getDurationMonths() %> Mo</span></div></td>
                                            <td><%= app.getStartDate() %></td>
                                            <td>
                                                <div class="action-group">
                                                    <a href="${pageContext.request.contextPath}/property?action=approveApp&id=<%= app.getApplicationId() %>" class="btn btn-sm btn-success" onclick="return confirm('Approve application and create active lease?');">Approve</a>
                                                    <a href="${pageContext.request.contextPath}/property?action=rejectApp&id=<%= app.getApplicationId() %>" class="btn btn-sm btn-outline" onclick="return confirm('Reject this application?');">Reject</a>
                                                </div>
                                            </td>
                                        </tr>
                                    <% } } else { %>
                                        <tr><td colspan="4" style="text-align:center;padding:20px;color:#6b7280;">No pending rental applications.</td></tr>
                                    <% } %>
                                </tbody>
                            </table>
                        </div>
                    </section>

                    <section class="panel">
                        <div class="panel-header">
                            <h3>Recent Rent Payments</h3>
                            <button type="button" class="text-action-link" onclick="switchAdminTab('payments')">View All &rarr;</button>
                        </div>
                        <div class="table-responsive">
                            <table>
                                <thead><tr><th>Tenant</th><th>Property</th><th>Month</th><th>Amount</th><th>Method</th><th>Status</th></tr></thead>
                                <tbody>
                                    <% if (payments != null && !payments.isEmpty()) {
                                        int pCount = 0;
                                        for (Payment pay : payments) {
                                            if (pCount >= 4) break;
                                            pCount++;
                                    %>
                                        <tr>
                                            <td><strong><%= HtmlUtil.escape(pay.getTenantName()) %></strong></td>
                                            <td><%= HtmlUtil.escape(pay.getPropertyTitle()) %></td>
                                            <td><%= HtmlUtil.escape(pay.getBillingMonth()) %></td>
                                            <td><strong>&#8377;<%= String.format("%,.2f", pay.getAmount()) %></strong></td>
                                            <td><%= HtmlUtil.escape(pay.getPaymentMethod()) %></td>
                                            <td><span class="badge badge-approved">Paid &#10003;</span></td>
                                        </tr>
                                    <% } } else { %>
                                        <tr><td colspan="6" style="text-align:center;padding:20px;color:#6b7280;">No rent payments recorded yet.</td></tr>
                                    <% } %>
                                </tbody>
                            </table>
                        </div>
                    </section>
                </div>
            </div>

            <!-- ==================== VIEW 2: MANAGE PROPERTIES ==================== -->
            <div id="view-properties" class="tab-view">
                <section class="panel">
                    <div class="panel-header">
                        <h3>All Properties Directory (<%= totalProps %>)</h3>
                        <a href="${pageContext.request.contextPath}/admin/add-property.jsp" class="btn btn-sm btn-success">+ Add New Property</a>
                    </div>
                    <div class="table-responsive">
                        <table>
                            <thead><tr><th>ID</th><th>Property</th><th>Type</th><th>City</th><th>Monthly Rent</th><th>Beds</th><th>Status</th><th>Actions</th></tr></thead>
                            <tbody>
                                <% if (properties != null && !properties.isEmpty()) {
                                    for (Property p : properties) {
                                        boolean isAvail = "Available".equalsIgnoreCase(p.getStatus());
                                        String img = resolveImg(ctx, p.getImagePath(), p.getPropertyType());
                                %>
                                    <tr>
                                        <td>#<%= p.getPropertyId() %></td>
                                        <td>
                                            <div class="prop-cell">
                                                <img src="<%= HtmlUtil.escape(img) %>" class="prop-thumb" alt="Property">
                                                <div class="prop-meta"><strong><%= HtmlUtil.escape(p.getTitle()) %></strong><span><%= HtmlUtil.escape(p.getAddress()) %></span></div>
                                            </div>
                                        </td>
                                        <td><%= HtmlUtil.escape(p.getPropertyType()) %></td>
                                        <td><%= HtmlUtil.escape(p.getCity()) %></td>
                                        <td><strong>&#8377;<%= String.format("%,.2f", p.getMonthlyRent()) %></strong></td>
                                        <td><%= p.getBedrooms() %> BHK</td>
                                        <td><span class="badge <%= isAvail ? "badge-available" : "badge-occupied" %>"><%= HtmlUtil.escape(p.getStatus()) %></span></td>
                                        <td>
                                            <div class="action-group">
                                                <a href="${pageContext.request.contextPath}/property?action=edit&id=<%= p.getPropertyId() %>" class="btn btn-sm btn-outline">Edit</a>
                                                <a href="${pageContext.request.contextPath}/property?action=delete&id=<%= p.getPropertyId() %>&from=dashboard" class="btn btn-sm btn-danger-soft" onclick="return confirm('Delete this property?');">Delete</a>
                                            </div>
                                        </td>
                                    </tr>
                                <% } } else { %>
                                    <tr><td colspan="8" style="text-align:center;padding:24px;color:#6b7280;">No properties found.</td></tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                </section>
            </div>

            <!-- ==================== VIEW 3: ACTIVE LEASES ==================== -->
            <div id="view-leases" class="tab-view">
                <section class="panel">
                    <div class="panel-header">
                        <h3>Active Leases &amp; Tenants (<%= totalRentals %>)</h3>
                        <a href="${pageContext.request.contextPath}/export?type=leases" class="btn btn-sm btn-outline">Export Leases CSV</a>
                    </div>
                    <div class="table-responsive">
                        <table>
                            <thead><tr><th>Lease ID</th><th>Tenant</th><th>Property</th><th>Lease Period</th><th>Monthly Rent</th><th>Action</th></tr></thead>
                            <tbody>
                                <% if (rentals != null && !rentals.isEmpty()) {
                                    for (Rental r : rentals) { %>
                                    <tr>
                                        <td><strong>#L-<%= r.getRentalId() %></strong></td>
                                        <td><div class="prop-meta"><strong><%= HtmlUtil.escape(r.getTenantName()) %></strong><span><%= HtmlUtil.escape(r.getTenantEmail()) %></span></div></td>
                                        <td><div class="prop-meta"><strong><%= HtmlUtil.escape(r.getPropertyTitle()) %></strong><span><%= HtmlUtil.escape(r.getPropertyCity()) %></span></div></td>
                                        <td><%= r.getStartDate() %> &rarr; <%= r.getEndDate() != null ? r.getEndDate() : "Ongoing" %></td>
                                        <td><strong>&#8377;<%= String.format("%,.2f", r.getMonthlyRent()) %></strong></td>
                                        <td><a href="${pageContext.request.contextPath}/property?action=endLease&rentalId=<%= r.getRentalId() %>&propertyId=<%= r.getPropertyId() %>" class="btn btn-sm btn-danger-soft" onclick="return confirm('Terminate lease #L-<%= r.getRentalId() %>?');">Terminate</a></td>
                                    </tr>
                                <% } } else { %>
                                    <tr><td colspan="6" style="text-align:center;padding:24px;color:#6b7280;">No active leases.</td></tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                </section>
            </div>

            <!-- ==================== VIEW 4: RENTAL APPLICATIONS ==================== -->
            <div id="view-applications" class="tab-view">
                <section class="panel">
                    <div class="panel-header"><h3>Pending Rental Applications (<%= pendingAppCount %>)</h3></div>
                    <div class="table-responsive">
                        <table>
                            <thead><tr><th>Applicant</th><th>Property</th><th>Monthly Rent</th><th>Start &amp; Term</th><th>Notes</th><th>Actions</th></tr></thead>
                            <tbody>
                                <% if (pendingApps != null && !pendingApps.isEmpty()) {
                                    for (RentalApplication app : pendingApps) { %>
                                    <tr>
                                        <td><div class="prop-meta"><strong><%= HtmlUtil.escape(app.getTenantName()) %></strong><span><%= HtmlUtil.escape(app.getTenantEmail()) %></span></div></td>
                                        <td><div class="prop-meta"><strong><%= HtmlUtil.escape(app.getPropertyTitle()) %></strong><span><%= HtmlUtil.escape(app.getPropertyCity()) %></span></div></td>
                                        <td><strong>&#8377;<%= String.format("%,.2f", app.getMonthlyRent()) %></strong></td>
                                        <td><%= app.getStartDate() %> &middot; <%= app.getDurationMonths() %> Mo</td>
                                        <td><%= HtmlUtil.escape(app.getNotes()) %></td>
                                        <td>
                                            <div class="action-group">
                                                <a href="${pageContext.request.contextPath}/property?action=approveApp&id=<%= app.getApplicationId() %>" class="btn btn-sm btn-success" onclick="return confirm('Approve application?');">Approve</a>
                                                <a href="${pageContext.request.contextPath}/property?action=rejectApp&id=<%= app.getApplicationId() %>" class="btn btn-sm btn-outline" onclick="return confirm('Reject application?');">Reject</a>
                                            </div>
                                        </td>
                                    </tr>
                                <% } } else { %>
                                    <tr><td colspan="6" style="text-align:center;padding:24px;color:#6b7280;">No pending rental applications right now.</td></tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                </section>
            </div>

            <!-- ==================== VIEW 5: MAINTENANCE REQUESTS ==================== -->
            <div id="view-maintenance" class="tab-view">
                <section class="panel">
                    <div class="panel-header"><h3>Maintenance Requests (<%= activeMaint %> Active)</h3></div>
                    <div class="table-responsive">
                        <table>
                            <thead><tr><th>Ticket</th><th>Property &amp; Tenant</th><th>Issue</th><th>Priority</th><th>Status</th><th>Update Status</th></tr></thead>
                            <tbody>
                                <% if (maintenanceList != null && !maintenanceList.isEmpty()) {
                                    for (MaintenanceRequest m : maintenanceList) {
                                        String pCls = "High".equalsIgnoreCase(m.getPriority()) ? "badge-high" : ("Low".equalsIgnoreCase(m.getPriority()) ? "badge-low" : "badge-medium");
                                        String sCls = "Resolved".equalsIgnoreCase(m.getStatus()) ? "badge-approved" : ("In Progress".equalsIgnoreCase(m.getStatus()) ? "badge-progress" : "badge-pending");
                                %>
                                    <tr>
                                        <td><strong>#M-<%= m.getRequestId() %></strong></td>
                                        <td><div class="prop-meta"><strong><%= HtmlUtil.escape(m.getPropertyTitle()) %></strong><span><%= HtmlUtil.escape(m.getTenantName()) %></span></div></td>
                                        <td><div class="prop-meta"><strong><%= HtmlUtil.escape(m.getTitle()) %></strong><span><%= HtmlUtil.escape(m.getDescription()) %></span></div></td>
                                        <td><span class="badge <%= pCls %>"><%= HtmlUtil.escape(m.getPriority()) %></span></td>
                                        <td><span class="badge <%= sCls %>"><%= HtmlUtil.escape(m.getStatus()) %></span></td>
                                        <td>
                                            <form action="${pageContext.request.contextPath}/maintenance" method="post" class="inline-status-form">
                                                <input type="hidden" name="action" value="updateStatus">
                                                <input type="hidden" name="requestId" value="<%= m.getRequestId() %>">
                                                <select name="status">
                                                    <option value="Open" <%= "Open".equals(m.getStatus())?"selected":"" %>>Open</option>
                                                    <option value="In Progress" <%= "In Progress".equals(m.getStatus())?"selected":"" %>>In Progress</option>
                                                    <option value="Resolved" <%= "Resolved".equals(m.getStatus())?"selected":"" %>>Resolved</option>
                                                </select>
                                                <button type="submit" class="btn btn-sm btn-primary">Save</button>
                                            </form>
                                        </td>
                                    </tr>
                                <% } } else { %>
                                    <tr><td colspan="6" style="text-align:center;padding:24px;color:#6b7280;">No maintenance requests submitted yet.</td></tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                </section>
            </div>

            <!-- ==================== VIEW 6: RENT PAYMENTS ==================== -->
            <div id="view-payments" class="tab-view">
                <section class="panel">
                    <div class="panel-header">
                        <h3>Complete Rent Payments Ledger</h3>
                        <span class="badge badge-approved">Total Collected: &#8377;<%= String.format("%,.2f", collectedRevenue) %></span>
                    </div>
                    <div class="table-responsive">
                        <table>
                            <thead><tr><th>Receipt #</th><th>Tenant</th><th>Property</th><th>Billing Month</th><th>Method</th><th>Date</th><th>Amount</th><th>Status</th></tr></thead>
                            <tbody>
                                <% if (payments != null && !payments.isEmpty()) {
                                    for (Payment pay : payments) { %>
                                    <tr>
                                        <td><strong>#P-<%= pay.getPaymentId() %></strong></td>
                                        <td><%= HtmlUtil.escape(pay.getTenantName()) %></td>
                                        <td><%= HtmlUtil.escape(pay.getPropertyTitle()) %></td>
                                        <td><%= HtmlUtil.escape(pay.getBillingMonth()) %></td>
                                        <td><%= HtmlUtil.escape(pay.getPaymentMethod()) %></td>
                                        <td><%= pay.getPaymentDate() %></td>
                                        <td><strong>&#8377;<%= String.format("%,.2f", pay.getAmount()) %></strong></td>
                                        <td><span class="badge badge-approved">Paid &#10003;</span></td>
                                    </tr>
                                <% } } else { %>
                                    <tr><td colspan="8" style="text-align:center;padding:24px;color:#6b7280;">No payments recorded yet.</td></tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                </section>
            </div>
        </main>
    </div>

    <!-- Assign Tenant Modal -->
    <div class="modal-overlay" id="assignModal">
        <div class="modal-box">
            <div class="modal-header"><h3>Assign Tenant to Property</h3><button type="button" class="modal-close" onclick="closeAssignModal()">&times;</button></div>
            <form action="${pageContext.request.contextPath}/property" method="post">
                <input type="hidden" name="action" value="assignTenant">
                <input type="hidden" name="propertyId" id="assignPropId">
                <div class="modal-body">
                    <div class="detail-item" style="margin-bottom:14px;"><span>Selected Property</span><strong id="assignPropTitle"></strong></div>
                    <div class="form-group">
                        <label>Choose Registered Tenant</label>
                        <select name="tenantId" required>
                            <% if (tenants != null && !tenants.isEmpty()) {
                                for (User t : tenants) { %>
                                <option value="<%= t.getUserId() %>"><%= HtmlUtil.escape(t.getName()) %> (<%= HtmlUtil.escape(t.getEmail()) %>)</option>
                            <% } } else { %>
                                <option value="" disabled selected>No registered tenants</option>
                            <% } %>
                        </select>
                    </div>
                    <div class="form-grid">
                        <div class="form-group"><label>Lease Start Date</label><input type="date" name="startDate" value="<%= todayStr %>" required></div>
                        <div class="form-group"><label>Lease Term</label>
                            <select name="durationMonths"><option value="11" selected>11 Months (India Standard)</option><option value="12">12 Months</option><option value="24">24 Months</option></select>
                        </div>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-outline" onclick="closeAssignModal()">Cancel</button>
                    <button type="submit" class="btn btn-success">Confirm Assignment</button>
                </div>
            </form>
        </div>
    </div>

    <script>
        var adminLabels = {
            overview: "Portfolio Overview",
            properties: "Manage Properties",
            leases: "Active Leases & Tenants",
            applications: "Rental Applications",
            maintenance: "Maintenance Requests",
            payments: "Rent Payments"
        };

        function switchAdminTab(tabName) {
            document.querySelectorAll(".tab-view").forEach(function(v) { v.classList.remove("active-view"); });
            document.querySelectorAll(".explorer-nav button").forEach(function(b) { b.classList.remove("active"); });
            var v = document.getElementById("view-" + tabName);
            var b = document.getElementById("btn-" + tabName);
            if (v) v.classList.add("active-view");
            if (b) b.classList.add("active");
            var crumb = document.getElementById("activeBreadcrumb");
            if (crumb && adminLabels[tabName]) crumb.innerText = adminLabels[tabName];
            window.scrollTo({ top: 0, behavior: "smooth" });
        }

        var rowsPerPage = 4;
        function applyPagination(page) {
            var q = document.getElementById("searchInput").value.toLowerCase();
            var t = document.getElementById("typeFilter").value.toLowerCase();
            var s = document.getElementById("statusFilter").value.toLowerCase();
            var rows = Array.from(document.querySelectorAll("#propertyTable tbody tr.prop-row"));
            var matched = rows.filter(function(r) {
                var ok = r.dataset.search.indexOf(q) > -1 && (t === "" || r.dataset.type === t) && (s === "" || r.dataset.status === s);
                r.style.display = "none"; return ok;
            });
            var total = Math.max(1, Math.ceil(matched.length / rowsPerPage));
            if (page > total) page = total;
            var start = (page - 1) * rowsPerPage;
            matched.slice(start, start + rowsPerPage).forEach(function(r) { r.style.display = ""; });
            document.getElementById("pageInfo").innerText = "Showing " + (matched.length ? start + 1 : 0) + "\u2013" + Math.min(start + rowsPerPage, matched.length) + " of " + matched.length + " properties";
            var ctrl = document.getElementById("pageControls"); ctrl.innerHTML = "";
            var prev = document.createElement("button"); prev.className = "page-btn"; prev.innerText = "Prev"; prev.disabled = page === 1;
            prev.onclick = function() { applyPagination(page - 1); }; ctrl.appendChild(prev);
            for (var i = 1; i <= total; i++) {
                (function(n) {
                    var btn = document.createElement("button"); btn.className = "page-btn" + (n === page ? " active" : "");
                    btn.innerText = n; btn.onclick = function() { applyPagination(n); }; ctrl.appendChild(btn);
                })(i);
            }
            var next = document.createElement("button"); next.className = "page-btn"; next.innerText = "Next"; next.disabled = page === total;
            next.onclick = function() { applyPagination(page + 1); }; ctrl.appendChild(next);
        }

        function syncGlobalSearch(val) {
            switchAdminTab("overview");
            document.getElementById("searchInput").value = val;
            applyPagination(1);
        }

        function openAssignModal(id, title, rent) {
            document.getElementById("assignPropId").value = id;
            document.getElementById("assignPropTitle").innerText = title + " (\u20B9" + Number(rent).toLocaleString('en-IN') + "/mo)";
            document.getElementById("assignModal").classList.add("open");
        }
        function closeAssignModal() { document.getElementById("assignModal").classList.remove("open"); }

        window.addEventListener("DOMContentLoaded", function() { applyPagination(1); });
        window.onclick = function(e) { if (e.target.classList.contains("modal-overlay")) e.target.classList.remove("open"); };
    </script>
</body>
</html>
