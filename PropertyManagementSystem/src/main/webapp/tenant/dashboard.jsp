<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, java.time.LocalDate, java.time.temporal.ChronoUnit, java.time.format.DateTimeFormatter, com.propertymanagement.model.*, com.propertymanagement.util.HtmlUtil" %>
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

	if (user == null || !"TENANT".equalsIgnoreCase(user.getRole())) {
	    response.sendRedirect(request.getContextPath() + "/login.jsp");
	    return;
	}

    Property assigned = (Property) request.getAttribute("assignedProperty");
    Rental activeRental = (Rental) request.getAttribute("activeRental");
    List<Property> available = (List<Property>) request.getAttribute("availableProperties");
    List<RentalApplication> myApps = (List<RentalApplication>) request.getAttribute("myApplications");
    List<Payment> myPayments = (List<Payment>) request.getAttribute("myPayments");
    List<MaintenanceRequest> myMaint = (List<MaintenanceRequest>) request.getAttribute("myMaintenance");

    String ctx = request.getContextPath();
    String flashSuccess = (String) session.getAttribute("flashSuccess");
    String flashError = (String) session.getAttribute("flashError");
    if (flashSuccess != null) session.removeAttribute("flashSuccess");
    if (flashError != null) session.removeAttribute("flashError");

    int availableCount = (available != null) ? available.size() : 0;
    int activeReqCount = 0;
    MaintenanceRequest latestReq = null;
    if (myMaint != null) {
        for (MaintenanceRequest m : myMaint) {
            if (!"Resolved".equalsIgnoreCase(m.getStatus())) {
                activeReqCount++;
                if (latestReq == null) latestReq = m;
            }
        }
    }

    Payment lastPayment = (myPayments != null && !myPayments.isEmpty()) ? myPayments.get(0) : null;
    String initials = (user.getName() != null && !user.getName().isEmpty()) ? user.getName().substring(0, 1).toUpperCase() : "T";

    LocalDate today = LocalDate.now();
    String todayStr = today.toString();
    String formattedToday = today.format(DateTimeFormatter.ofPattern("EEE, MMM dd, yyyy"));
    String currentMonthLabel = today.format(DateTimeFormatter.ofPattern("MMMM yyyy"));
    String nextMonthLabel = today.plusMonths(1).format(DateTimeFormatter.ofPattern("MMMM yyyy"));
    LocalDate nextDueDate = today.plusMonths(1).withDayOfMonth(1);
    long daysUntilDue = ChronoUnit.DAYS.between(today, nextDueDate);

    int leaseProgressPct = 49;
    long monthsRemaining = 12;
    if (activeRental != null && activeRental.getStartDate() != null && activeRental.getEndDate() != null) {
        LocalDate sDate = activeRental.getStartDate().toLocalDate();
        LocalDate eDate = activeRental.getEndDate().toLocalDate();
        long totalDays = Math.max(1, ChronoUnit.DAYS.between(sDate, eDate));
        long elapsedDays = Math.max(0, Math.min(totalDays, ChronoUnit.DAYS.between(sDate, today)));
        leaseProgressPct = (int) Math.round((elapsedDays * 100.0) / totalDays);
        monthsRemaining = Math.max(0, ChronoUnit.MONTHS.between(today, eDate));
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>PropEase India — Tenant Portal</title>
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
            <a href="${pageContext.request.contextPath}/property?action=tenantDashboard" class="brand-logo-wrap">
                <div class="brand-logo-badge">
                    <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#ffffff" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M3 10.5L12 3l9 7.5"/>
                        <path d="M5 9.5V20a1 1 0 0 0 1 1h12a1 1 0 0 0 1-1V9.5"/>
                        <path d="M9.5 21v-6h5v6"/>
                    </svg>
                </div>
                <div class="brand-logo-text">
                    <strong>PropEase India</strong>
                    <span>Property Management Platform</span>
                </div>
            </a>
            <span class="console-pill" style="margin-left:8px;">Tenant Portal</span>
        </div>

        <div class="topbar-search">
            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                <circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/>
            </svg>
            <input type="text" placeholder="Search properties, rent, maintenance, documents..." onkeyup="quickSearchMarketplace(this.value)">
        </div>

        <div class="topbar-right">
            <button type="button" class="notif-btn" title="Maintenance Updates" onclick="switchTab('maintenance')">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                    <path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9"/><path d="M13.73 21a2 2 0 0 1-3.46 0"/>
                </svg>
                <% if (activeReqCount > 0) { %><span class="notif-dot"></span><% } %>
            </button>
            <a href="${pageContext.request.contextPath}/profile" class="user-chip" title="Account & Security">
                <div class="avatar"><%= initials %></div>
                <div class="user-meta">
                    <strong><%= HtmlUtil.escape(user.getName()) %></strong>
                    <span>Resident ID: #0<%= user.getUserId() %> &middot; India</span>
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
                    <button type="button" id="btn-overview" class="active" onclick="switchTab('overview')">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <rect x="3" y="3" width="7" height="7" rx="1"/><rect x="14" y="3" width="7" height="7" rx="1"/>
                            <rect x="14" y="14" width="7" height="7" rx="1"/><rect x="3" y="14" width="7" height="7" rx="1"/>
                        </svg>
                        Dashboard Overview
                    </button>
                </li>
                <li>
                    <button type="button" id="btn-residence" onclick="switchTab('residence')">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/>
                        </svg>
                        My Residence
                    </button>
                </li>
                <li>
                    <button type="button" id="btn-browse" onclick="switchTab('browse')">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/>
                        </svg>
                        Browse Properties
                        <span class="explorer-pill pill-blue"><%= availableCount %> Available</span>
                    </button>
                </li>
            </ul>

            <div class="explorer-group-label" style="margin-top:8px;">Resident Services</div>
            <ul class="explorer-nav">
                <li>
                    <button type="button" id="btn-payments" onclick="switchTab('payments')">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <rect x="2" y="5" width="20" height="14" rx="2"/><line x1="2" y1="10" x2="22" y2="10"/>
                        </svg>
                        Payments &amp; Rent
                        <% if (assigned != null) { %><span class="explorer-pill pill-green">&#8377;<%= String.format("%,.0f", assigned.getMonthlyRent()) %></span><% } %>
                    </button>
                </li>
                <li>
                    <button type="button" id="btn-maintenance" onclick="switchTab('maintenance')">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M14.7 6.3a1 1 0 0 0 0 1.4l1.6 1.6a1 1 0 0 0 1.4 0l3.77-3.77a6 6 0 0 1-7.94 7.94l-6.91 6.91a2.12 2.12 0 0 1-3-3l6.91-6.91a6 6 0 0 1 7.94-7.94l-3.76 3.76z"/>
                        </svg>
                        Maintenance Requests
                        <% if (activeReqCount > 0) { %><span class="explorer-pill pill-amber"><%= activeReqCount %> Active</span><% } %>
                    </button>
                </li>
                <li>
                    <button type="button" id="btn-documents" onclick="switchTab('documents')">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/>
                        </svg>
                        Lease &amp; Applications
                        <% if (activeRental != null) { %><span class="explorer-pill pill-blue">Active</span><% } %>
                    </button>
                </li>
            </ul>

            <div class="explorer-group-label" style="margin-top:8px;">Community</div>
            <ul class="explorer-nav">
                <li>
                    <button type="button" id="btn-community" onclick="switchTab('community')">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <rect x="3" y="4" width="18" height="18" rx="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/>
                        </svg>
                        Club &amp; Amenities
                    </button>
                </li>
                <li>
                    <button type="button" id="btn-notices" onclick="switchTab('notices')">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9"/>
                        </svg>
                        Notice Board
                    </button>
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
            <div><span class="status-dot"></span>Portal Online &middot; India (IST)</div>
        </div>
    </aside>

    <!-- 3. Fixed Welcome + Date + Location Sub-Bar -->
    <div class="sticky-subbar">
        <div class="sticky-subbar-left">
            <h2>Welcome back, <%= HtmlUtil.escape(user.getName()) %>!</h2>
            
        </div>
        <div class="sticky-subbar-right">
            <div class="header-meta-pill">
                <span>&#128197; <%= formattedToday %></span>
                <span>&middot;</span>
                <span>&#128205; <%= assigned != null ? HtmlUtil.escape(assigned.getCity()) : "Hyderabad, Telangana" %></span>
                <% if (assigned != null) { %>
                    <span>&middot;</span>
                    <span>Next rent in <strong><%= daysUntilDue %> days</strong></span>
                <% } %>
            </div>
            <% if (assigned != null) { %>
                <button type="button" class="btn btn-primary btn-sm" onclick="openModal('maintenanceModal')">+ New Request</button>
            <% } %>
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
                <% if (assigned != null) {
                    String assignedImg = resolveImg(ctx, assigned.getImagePath(), assigned.getPropertyType());
                %>
                    <div class="residence-hero-v7">
                        <div class="residence-hero-v7-body">
                            <div>
                                <span class="residence-eyebrow-pill">
                                    Assigned Residence &bull; <%= activeRental != null ? "Lease #L-" + activeRental.getRentalId() : "Active" %>
                                </span>
                            </div>
                            <h2 style="font-size:25px;font-weight:800;color:#111827;margin-bottom:4px;"><%= HtmlUtil.escape(assigned.getTitle()) %></h2>
                            <div class="residence-subline">
                                <%= HtmlUtil.escape(assigned.getAddress()) %>, <%= HtmlUtil.escape(assigned.getCity()) %>
                                &bull; <%= assigned.getBedrooms() %> BHK Luxury <%= HtmlUtil.escape(assigned.getPropertyType()) %>
                            </div>

                            <div class="lease-progress-header">
                                <span>
                                    Lease Period: <%= activeRental != null ? activeRental.getStartDate() + " – " + activeRental.getEndDate() : "Active" %>
                                    &bull; <%= monthsRemaining %> Months Remaining (<%= leaseProgressPct %>% Completed)
                                </span>
                            </div>
                            <div class="lease-progress-track">
                                <div class="lease-progress-fill" style="width: <%= leaseProgressPct %>%;"></div>
                            </div>

                            <div class="residence-rent-line">
                                Monthly Rent: <strong>&#8377;<%= String.format("%,.2f", assigned.getMonthlyRent()) %></strong>
                                &bull;
                                <% if (lastPayment != null) { %>
                                    <span class="paid-text"><%= HtmlUtil.escape(lastPayment.getBillingMonth()) %> Paid &#10003;</span>
                                <% } else { %>
                                    <span style="color:#d97706;font-weight:600;">Payment Due</span>
                                <% } %>
                                &bull; Next Due: <%= nextDueDate.format(DateTimeFormatter.ofPattern("MMM dd, yyyy")) %>
                            </div>

                            <div class="hero-btn-row">
                                <button type="button" class="btn btn-primary" onclick="openModal('payRentModal')">Pay Rent / UPI</button>
                                <button type="button" class="btn btn-outline" onclick="openModal('maintenanceModal')">Submit Maintenance Request</button>
                                <button type="button" class="btn btn-outline" onclick="switchTab('documents')">View Lease Documents</button>
                                <button type="button" class="btn btn-outline" onclick="openModal('contactModal')">Contact Property Manager</button>
                            </div>
                        </div>

                        <div class="residence-hero-v7-photo">
                            <img src="<%= HtmlUtil.escape(assignedImg) %>" alt="<%= HtmlUtil.escape(assigned.getTitle()) %>">
                        </div>
                    </div>
                <% } else { %>
                    <div class="empty-lease-box">
                        <div>
                            <h3 style="font-size:18px;margin-bottom:4px;">No Assigned Residence Yet</h3>
                            <p style="font-size:13.5px;color:#6b7280;">Explore featured homes across India below and click <strong>Apply Now</strong>.</p>
                        </div>
                        <button type="button" class="btn btn-primary" onclick="switchTab('browse')">Browse Properties &rarr;</button>
                    </div>
                <% } %>

                <!-- 3 Executive Status Cards -->
                <section class="tenant-status-grid">
                    <div class="status-card">
                        <div>
                            <div class="status-card-header">&#128179; Rent Status</div>
                            <div class="status-card-val" style="margin-top:6px;">
                                <%= assigned != null ? "&#8377;" + String.format("%,.2f", assigned.getMonthlyRent()) : "&#8377;0.00" %>
                                <% if (lastPayment != null) { %>
                                    <span class="badge badge-available">Paid (<%= HtmlUtil.escape(lastPayment.getBillingMonth()) %>)</span>
                                <% } else if (assigned != null) { %>
                                    <span class="badge badge-pending">Due</span>
                                <% } %>
                            </div>
                            <div class="status-card-sub" style="margin-top:4px;">
                                Next due <%= nextDueDate.format(DateTimeFormatter.ofPattern("MMM dd, yyyy")) %> &middot; UPI Auto-Pay Ready
                            </div>
                        </div>
                        <div><button type="button" class="text-action-link" onclick="switchTab('payments')">View Payment History &rarr;</button></div>
                    </div>

                    <div class="status-card">
                        <div>
                            <div class="status-card-header">&#128295; Maintenance Requests</div>
                            <div class="status-card-val" style="margin-top:6px;">
                                <%= activeReqCount %> Active Request<%= activeReqCount == 1 ? "" : "s" %>
                                <% if (latestReq != null) { %><span class="badge badge-pending"><%= HtmlUtil.escape(latestReq.getStatus()) %></span><% } %>
                            </div>
                            <div class="status-card-sub" style="margin-top:4px;">
                                <%= latestReq != null ? "#M-" + latestReq.getRequestId() + ": " + HtmlUtil.escape(latestReq.getTitle()) : "All maintenance tickets resolved" %>
                            </div>
                        </div>
                        <div><button type="button" class="text-action-link" onclick="switchTab('maintenance')">Track Requests &rarr;</button></div>
                    </div>

                    <div class="status-card">
                        <div>
                            <div class="status-card-header">&#128196; Lease Agreement</div>
                            <div class="status-card-val" style="margin-top:6px;">
                                <%= activeRental != null ? "Lease #L-" + activeRental.getRentalId() : "No Active Lease" %>
                                <% if (activeRental != null) { %><span class="badge badge-occupied">Active</span><% } %>
                            </div>
                            <div class="status-card-sub" style="margin-top:4px;">
                                <%= (activeRental != null && activeRental.getEndDate() != null) ? "Expires " + activeRental.getEndDate() + " &middot; " + monthsRemaining + " Months Left" : "Apply for a home below" %>
                            </div>
                        </div>
                        <div><button type="button" class="text-action-link" onclick="switchTab('documents')">View Lease Details &rarr;</button></div>
                    </div>
                </section>

                <!-- Explore Featured Properties Right on Overview -->
                <section class="panel">
                    <div class="panel-header">
                        <div>
                            <div class="section-kicker">Explore Featured Properties for Rent</div>
                            <h3>Featured Homes Across India</h3>
                        </div>
                        <button type="button" class="btn btn-sm btn-outline" onclick="switchTab('browse')">View All (<%= availableCount %>) &rarr;</button>
                    </div>
                    <% if (available != null && !available.isEmpty()) { %>
                        <div class="marketplace-horizontal-grid">
                            <% int shown = 0;
                               for (Property p : available) {
                                   if (shown >= 3) break;
                                   shown++;
                                   String img = resolveImg(ctx, p.getImagePath(), p.getPropertyType());
                            %>
                            <div class="h-listing-card">
                                <div class="h-listing-thumb">
                                    <img src="<%= HtmlUtil.escape(img) %>" alt="<%= HtmlUtil.escape(p.getTitle()) %>">
                                </div>
                                <div class="h-listing-info">
                                    <div>
                                        <div class="h-listing-top">
                                            <h4><%= HtmlUtil.escape(p.getTitle()) %></h4>
                                        </div>
                                        <div class="h-listing-meta"><%= HtmlUtil.escape(p.getAddress()) %>, <%= HtmlUtil.escape(p.getCity()) %></div>
                                        <div class="h-listing-meta"><%= p.getBedrooms() %> BHK &middot; <%= HtmlUtil.escape(p.getPropertyType()) %></div>
                                    </div>
                                    <div>
                                        <div style="display:flex;justify-content:space-between;align-items:center;margin:6px 0 8px;">
                                            <div class="h-listing-price" style="margin:0;">&#8377;<%= String.format("%,.0f", p.getMonthlyRent()) %><span>/mo</span></div>
                                            <span class="badge badge-available">Available Now</span>
                                        </div>
                                        <div class="action-group">
                                            <button type="button" class="btn btn-sm btn-primary"
                                                    onclick="openApplyModal(<%= p.getPropertyId() %>, '<%= HtmlUtil.escapeJs(p.getTitle()) %>', <%= p.getMonthlyRent() %>)">Apply Now</button>
                                            <button type="button" class="btn btn-sm btn-outline"
                                                    onclick="openDetailsModal(<%= p.getPropertyId() %>, '<%= HtmlUtil.escapeJs(p.getTitle()) %>', '<%= HtmlUtil.escapeJs(p.getPropertyType()) %>', '<%= HtmlUtil.escapeJs(p.getAddress()) %>', '<%= HtmlUtil.escapeJs(p.getCity()) %>', <%= p.getMonthlyRent() %>, <%= p.getBedrooms() %>)">View Details</button>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            <% } %>
                        </div>
                    <% } else { %>
                        <div style="padding:28px;text-align:center;color:#6b7280;">No available properties right now.</div>
                    <% } %>
                </section>

                <!-- Bottom 2-Column Split: Applications + Recent Payments -->
                <div class="bottom-split-grid">
                    <section class="panel">
                        <div class="panel-header"><h3>My Rental Applications</h3></div>
                        <div class="table-responsive">
                            <table>
                                <thead><tr><th>Application</th><th>Status</th><th>Start</th></tr></thead>
                                <tbody>
                                    <% if (myApps != null && !myApps.isEmpty()) {
                                        for (RentalApplication a : myApps) {
                                            String bCls = "Approved".equalsIgnoreCase(a.getStatus()) ? "badge-approved" : ("Rejected".equalsIgnoreCase(a.getStatus()) ? "badge-rejected" : "badge-pending");
                                    %>
                                        <tr>
                                            <td><strong><%= HtmlUtil.escape(a.getPropertyTitle()) %></strong></td>
                                            <td><span class="badge <%= bCls %>"><%= HtmlUtil.escape(a.getStatus()) %></span></td>
                                            <td><%= a.getStartDate() %></td>
                                        </tr>
                                    <% } } else { %>
                                        <tr><td colspan="3" style="text-align:center;padding:18px;color:#6b7280;">No pending applications.</td></tr>
                                    <% } %>
                                </tbody>
                            </table>
                        </div>
                    </section>

                    <section class="panel">
                        <div class="panel-header"><h3>Recent Payments</h3></div>
                        <div class="table-responsive">
                            <table>
                                <thead><tr><th>Receipt</th><th>Amount</th><th>Method</th><th>Date</th><th>Status</th></tr></thead>
                                <tbody>
                                    <% if (myPayments != null && !myPayments.isEmpty()) {
                                        for (Payment pay : myPayments) { %>
                                        <tr>
                                            <td><strong>#P-<%= pay.getPaymentId() %></strong></td>
                                            <td><strong>&#8377;<%= String.format("%,.2f", pay.getAmount()) %></strong></td>
                                            <td><%= HtmlUtil.escape(pay.getPaymentMethod()) %></td>
                                            <td><%= pay.getPaymentDate() %></td>
                                            <td><span class="badge badge-approved">Paid &#10003;</span></td>
                                        </tr>
                                    <% } } else { %>
                                        <tr><td colspan="5" style="text-align:center;padding:18px;color:#6b7280;">No payments recorded yet.</td></tr>
                                    <% } %>
                                </tbody>
                            </table>
                        </div>
                    </section>
                </div>
            </div>

            <!-- ==================== VIEW 2: MY RESIDENCE ==================== -->
            <div id="view-residence" class="tab-view">
                <% if (assigned != null) {
                    String assignedImg = resolveImg(ctx, assigned.getImagePath(), assigned.getPropertyType());
                %>
                    <div class="residence-hero-v7">
                        <div class="residence-hero-v7-body">
                            <span class="residence-eyebrow-pill">Active Residence Details</span>
                            <h2 style="font-size:24px;font-weight:800;margin-bottom:4px;"><%= HtmlUtil.escape(assigned.getTitle()) %></h2>
                            <div class="residence-subline"><%= HtmlUtil.escape(assigned.getAddress()) %>, <%= HtmlUtil.escape(assigned.getCity()) %></div>
                            <div class="detail-list">
                                <div class="detail-item"><span>Configuration</span><strong><%= assigned.getBedrooms() %> BHK <%= HtmlUtil.escape(assigned.getPropertyType()) %></strong></div>
                                <div class="detail-item"><span>Monthly Rent</span><strong>&#8377;<%= String.format("%,.2f", assigned.getMonthlyRent()) %></strong></div>
                                <div class="detail-item"><span>Lease Start</span><strong><%= activeRental != null ? activeRental.getStartDate() : "Active" %></strong></div>
                                <div class="detail-item"><span>Lease End</span><strong><%= (activeRental != null && activeRental.getEndDate() != null) ? activeRental.getEndDate() : "Ongoing" %></strong></div>
                            </div>
                            <div class="hero-btn-row">
                                <button type="button" class="btn btn-primary" onclick="openModal('payRentModal')">Pay Rent / UPI</button>
                                <button type="button" class="btn btn-outline" onclick="openModal('contactModal')">Contact Manager</button>
                                <a href="${pageContext.request.contextPath}/property?action=vacateLease" class="btn btn-danger-soft" onclick="return confirm('End your active lease and vacate?');">End Lease / Vacate</a>
                            </div>
                        </div>
                        <div class="residence-hero-v7-photo">
                            <img src="<%= HtmlUtil.escape(assignedImg) %>" alt="Residence">
                        </div>
                    </div>
                <% } else { %>
                    <div class="empty-lease-box">
                        <div><h3>No Residence Assigned</h3><p>Browse available properties and submit an application.</p></div>
                        <button type="button" class="btn btn-primary" onclick="switchTab('browse')">Browse Properties</button>
                    </div>
                <% } %>
            </div>

            <!-- ==================== VIEW 3: BROWSE PROPERTIES ==================== -->
            <div id="view-browse" class="tab-view">
                <section class="panel">
                    <div class="panel-header">
                        <h3>All Available Properties for Rent (<%= availableCount %>)</h3>
                        <div class="toolbar">
                            <input type="text" id="tenantSearch" class="search-input" placeholder="Search city, title, rent..." onkeyup="filterListings()">
                            <select id="tenantType" class="filter-select" onchange="filterListings()">
                                <option value="">All Property Types</option>
                                <option value="Apartment">Apartment</option>
                                <option value="Townhouse">Townhouse</option>
                                <option value="House">House</option>
                                <option value="Condo">Condo</option>
                            </select>
                            <select id="tenantSort" class="filter-select" onchange="filterListings()">
                                <option value="default">Sort: Featured</option>
                                <option value="asc">Rent: Low to High</option>
                                <option value="desc">Rent: High to Low</option>
                            </select>
                        </div>
                    </div>
                    <% if (available != null && !available.isEmpty()) { %>
                        <div class="marketplace-horizontal-grid" id="marketplaceGrid">
                            <% for (Property p : available) {
                                String img = resolveImg(ctx, p.getImagePath(), p.getPropertyType());
                            %>
                            <div class="h-listing-card"
                                 data-search="<%= HtmlUtil.escape((p.getTitle()+" "+p.getCity()+" "+p.getAddress()+" "+p.getMonthlyRent()).toLowerCase()) %>"
                                 data-type="<%= HtmlUtil.escape(p.getPropertyType().toLowerCase()) %>"
                                 data-price="<%= p.getMonthlyRent() %>">
                                <div class="h-listing-thumb">
                                    <img src="<%= HtmlUtil.escape(img) %>" alt="<%= HtmlUtil.escape(p.getTitle()) %>">
                                </div>
                                <div class="h-listing-info">
                                    <div>
                                        <div class="h-listing-top"><h4><%= HtmlUtil.escape(p.getTitle()) %></h4></div>
                                        <div class="h-listing-meta"><%= HtmlUtil.escape(p.getAddress()) %>, <%= HtmlUtil.escape(p.getCity()) %></div>
                                        <div class="h-listing-meta"><%= p.getBedrooms() %> BHK &middot; <%= HtmlUtil.escape(p.getPropertyType()) %></div>
                                    </div>
                                    <div>
                                        <div style="display:flex;justify-content:space-between;align-items:center;margin:6px 0 8px;">
                                            <div class="h-listing-price" style="margin:0;">&#8377;<%= String.format("%,.0f", p.getMonthlyRent()) %><span>/mo</span></div>
                                            <span class="badge badge-available">Available Now</span>
                                        </div>
                                        <div class="action-group">
                                            <button type="button" class="btn btn-sm btn-primary"
                                                    onclick="openApplyModal(<%= p.getPropertyId() %>, '<%= HtmlUtil.escapeJs(p.getTitle()) %>', <%= p.getMonthlyRent() %>)">Apply Now</button>
                                            <button type="button" class="btn btn-sm btn-outline"
                                                    onclick="openDetailsModal(<%= p.getPropertyId() %>, '<%= HtmlUtil.escapeJs(p.getTitle()) %>', '<%= HtmlUtil.escapeJs(p.getPropertyType()) %>', '<%= HtmlUtil.escapeJs(p.getAddress()) %>', '<%= HtmlUtil.escapeJs(p.getCity()) %>', <%= p.getMonthlyRent() %>, <%= p.getBedrooms() %>)">View Details</button>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            <% } %>
                        </div>
                    <% } else { %>
                        <div style="padding:36px;text-align:center;color:#6b7280;">No available properties right now.</div>
                    <% } %>
                </section>
            </div>

            <!-- ==================== VIEW 4: PAYMENTS & RENT ==================== -->
            <div id="view-payments" class="tab-view">
                <section class="panel">
                    <div class="panel-header">
                        <h3>Rent Payment History</h3>
                        <% if (assigned != null) { %>
                            <button type="button" class="btn btn-sm btn-primary" onclick="openModal('payRentModal')">+ Pay Monthly Rent (&#8377;<%= String.format("%,.0f", assigned.getMonthlyRent()) %>)</button>
                        <% } %>
                    </div>
                    <div class="table-responsive">
                        <table>
                            <thead><tr><th>Receipt #</th><th>Property</th><th>Billing Month</th><th>Method</th><th>Date</th><th>Amount</th><th>Status</th></tr></thead>
                            <tbody>
                                <% if (myPayments != null && !myPayments.isEmpty()) {
                                    for (Payment pay : myPayments) { %>
                                    <tr>
                                        <td><strong>#P-<%= pay.getPaymentId() %></strong></td>
                                        <td><%= HtmlUtil.escape(pay.getPropertyTitle()) %></td>
                                        <td><%= HtmlUtil.escape(pay.getBillingMonth()) %></td>
                                        <td><%= HtmlUtil.escape(pay.getPaymentMethod()) %></td>
                                        <td><%= pay.getPaymentDate() %></td>
                                        <td><strong>&#8377;<%= String.format("%,.2f", pay.getAmount()) %></strong></td>
                                        <td><span class="badge badge-approved">Paid &#10003;</span></td>
                                    </tr>
                                <% } } else { %>
                                    <tr><td colspan="7" style="text-align:center;padding:24px;color:#6b7280;">No payments recorded yet.</td></tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                </section>
            </div>

            <!-- ==================== VIEW 5: MAINTENANCE ==================== -->
            <div id="view-maintenance" class="tab-view">
                <section class="panel">
                    <div class="panel-header">
                        <h3>My Maintenance Requests</h3>
                        <% if (assigned != null) { %>
                            <button type="button" class="btn btn-sm btn-primary" onclick="openModal('maintenanceModal')">+ Submit New Request</button>
                        <% } %>
                    </div>
                    <div class="table-responsive">
                        <table>
                            <thead><tr><th>Ticket #</th><th>Issue &amp; Description</th><th>Priority</th><th>Status</th></tr></thead>
                            <tbody>
                                <% if (myMaint != null && !myMaint.isEmpty()) {
                                    for (MaintenanceRequest m : myMaint) {
                                        String pCls = "High".equalsIgnoreCase(m.getPriority()) ? "badge-high" : ("Low".equalsIgnoreCase(m.getPriority()) ? "badge-low" : "badge-medium");
                                        String sCls = "Resolved".equalsIgnoreCase(m.getStatus()) ? "badge-approved" : ("In Progress".equalsIgnoreCase(m.getStatus()) ? "badge-progress" : "badge-pending");
                                %>
                                    <tr>
                                        <td><strong>#M-<%= m.getRequestId() %></strong></td>
                                        <td><div class="prop-meta"><strong><%= HtmlUtil.escape(m.getTitle()) %></strong><span><%= HtmlUtil.escape(m.getDescription()) %></span></div></td>
                                        <td><span class="badge <%= pCls %>"><%= HtmlUtil.escape(m.getPriority()) %></span></td>
                                        <td><span class="badge <%= sCls %>"><%= HtmlUtil.escape(m.getStatus()) %></span></td>
                                    </tr>
                                <% } } else { %>
                                    <tr><td colspan="4" style="text-align:center;padding:24px;color:#6b7280;">No maintenance requests submitted.</td></tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                </section>
            </div>

            <!-- ==================== VIEW 6: LEASE & APPLICATIONS ==================== -->
            <div id="view-documents" class="tab-view">
                <% if (assigned != null) { %>
                <section class="panel">
                    <div class="panel-header">
                        <h3>Signed Lease Agreement</h3>
                        <button type="button" class="btn btn-sm btn-outline" onclick="window.print()">Print / Save PDF</button>
                    </div>
                    <div style="padding:20px;">
                        <div class="detail-list">
                            <div class="detail-item"><span>Lease ID</span><strong><%= activeRental != null ? "#L-" + activeRental.getRentalId() : "Active" %></strong></div>
                            <div class="detail-item"><span>Tenant</span><strong><%= HtmlUtil.escape(user.getName()) %></strong></div>
                            <div class="detail-item"><span>Property</span><strong><%= HtmlUtil.escape(assigned.getTitle()) %></strong></div>
                            <div class="detail-item"><span>Location</span><strong><%= HtmlUtil.escape(assigned.getAddress()) %>, <%= HtmlUtil.escape(assigned.getCity()) %></strong></div>
                            <div class="detail-item"><span>Monthly Rent</span><strong>&#8377;<%= String.format("%,.2f", assigned.getMonthlyRent()) %></strong></div>
                            <div class="detail-item"><span>Lease Period</span><strong><%= activeRental != null ? activeRental.getStartDate() + " to " + activeRental.getEndDate() : "Active" %></strong></div>
                        </div>
                    </div>
                </section>
                <% } %>

                <section class="panel">
                    <div class="panel-header"><h3>My Rental Applications</h3></div>
                    <div class="table-responsive">
                        <table>
                            <thead><tr><th>Property</th><th>Monthly Rent</th><th>Preferred Start</th><th>Term</th><th>Status</th></tr></thead>
                            <tbody>
                                <% if (myApps != null && !myApps.isEmpty()) {
                                    for (RentalApplication a : myApps) {
                                        String bCls = "Approved".equalsIgnoreCase(a.getStatus()) ? "badge-approved" : ("Rejected".equalsIgnoreCase(a.getStatus()) ? "badge-rejected" : "badge-pending");
                                %>
                                    <tr>
                                        <td><strong><%= HtmlUtil.escape(a.getPropertyTitle()) %></strong> (<%= HtmlUtil.escape(a.getPropertyCity()) %>)</td>
                                        <td>&#8377;<%= String.format("%,.2f", a.getMonthlyRent()) %></td>
                                        <td><%= a.getStartDate() %></td>
                                        <td><%= a.getDurationMonths() %> Months</td>
                                        <td><span class="badge <%= bCls %>"><%= HtmlUtil.escape(a.getStatus()) %></span></td>
                                    </tr>
                                <% } } else { %>
                                    <tr><td colspan="5" style="text-align:center;padding:22px;color:#6b7280;">No rental applications submitted yet.</td></tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                </section>
            </div>

            <!-- ==================== VIEW 7: CLUB & AMENITIES ==================== -->
            <div id="view-community" class="tab-view">
                <section class="panel">
                    <div class="panel-header"><h3>Resident Club &amp; Amenities</h3></div>
                    <div class="community-grid">
                        <div class="community-card">
                            <h4>&#127947; Fitness Center &amp; Gym</h4>
                            <p>Open daily 5:30 AM – 10:00 PM IST. Access with your resident smart card.</p>
                        </div>
                        <div class="community-card">
                            <h4>&#127946; Swimming Pool &amp; Deck</h4>
                            <p>Open 6:00 AM – 8:30 PM IST. Weekly cleaning every Monday morning.</p>
                        </div>
                        <div class="community-card">
                            <h4>&#128663; Covered EV Parking</h4>
                            <p>Dedicated resident parking bay with Level-2 EV charging points.</p>
                        </div>
                    </div>
                </section>
            </div>

            <!-- ==================== VIEW 8: NOTICE BOARD ==================== -->
            <div id="view-notices" class="tab-view">
                <section class="panel">
                    <div class="panel-header"><h3>Society Notice Board</h3></div>
                    <div class="community-grid">
                        <div class="community-card">
                            <h4>Water Tank Cleaning Schedule</h4>
                            <p>Overhead tank maintenance is scheduled for Sunday 10:00 AM – 1:00 PM IST. Please store water accordingly.</p>
                        </div>
                        <div class="community-card">
                            <h4>Monthly Rent Reminder</h4>
                            <p>Monthly rent is due on the 1st of every month. Pay seamlessly via UPI, IMPS, or Card from Payments &amp; Rent.</p>
                        </div>
                    </div>
                </section>
            </div>
        </main>
    </div>

    <!-- ==================== MODALS ==================== -->
    <div class="modal-overlay" id="applyModal">
        <div class="modal-box">
            <div class="modal-header"><h3>Apply for Property</h3><button type="button" class="modal-close" onclick="closeModal('applyModal')">&times;</button></div>
            <form action="${pageContext.request.contextPath}/property" method="post">
                <input type="hidden" name="action" value="applyProperty">
                <input type="hidden" name="propertyId" id="applyPropId">
                <div class="modal-body">
                    <div class="detail-item" style="margin-bottom:14px;"><span>Selected Property</span><strong id="applyPropTitle"></strong></div>
                    <div class="form-grid">
                        <div class="form-group"><label>Preferred Move-In Date</label><input type="date" name="startDate" value="<%= todayStr %>" required></div>
                        <div class="form-group"><label>Lease Term</label>
                            <select name="durationMonths"><option value="11" selected>11 Months (Standard India)</option><option value="12">12 Months</option><option value="24">24 Months</option></select>
                        </div>
                    </div>
                    <div class="form-group"><label>Notes for Property Manager</label><textarea name="notes" placeholder="Occupation, family size, preferred visit time..."></textarea></div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-outline" onclick="closeModal('applyModal')">Cancel</button>
                    <button type="submit" class="btn btn-primary">Submit Application</button>
                </div>
            </form>
        </div>
    </div>

    <div class="modal-overlay" id="detailsModal">
        <div class="modal-box">
            <div class="modal-header"><h3 id="detTitle">Property Details</h3><button type="button" class="modal-close" onclick="closeModal('detailsModal')">&times;</button></div>
            <div class="modal-body">
                <div class="detail-list">
                    <div class="detail-item"><span>Type</span><strong id="detType"></strong></div>
                    <div class="detail-item"><span>Monthly Rent</span><strong id="detRent" style="color:#2563eb;"></strong></div>
                    <div class="detail-item"><span>Configuration</span><strong id="detBeds"></strong></div>
                    <div class="detail-item"><span>Status</span><strong style="color:#10b981;">Available Now</strong></div>
                    <div class="detail-item" style="grid-column:1/-1;"><span>Location</span><strong id="detAddr"></strong></div>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline" onclick="closeModal('detailsModal')">Close</button>
                <button type="button" class="btn btn-primary" id="detApplyBtn">Apply Now</button>
            </div>
        </div>
    </div>

    <% if (assigned != null) { %>
    <div class="modal-overlay" id="payRentModal">
        <div class="modal-box">
            <div class="modal-header"><h3>Pay Monthly Rent</h3><button type="button" class="modal-close" onclick="closeModal('payRentModal')">&times;</button></div>
            <form action="${pageContext.request.contextPath}/payment" method="post">
                <input type="hidden" name="action" value="payRent">
                <div class="modal-body">
                    <div class="detail-list">
                        <div class="detail-item"><span>Residence</span><strong><%= HtmlUtil.escape(assigned.getTitle()) %></strong></div>
                        <div class="detail-item"><span>Amount Due</span><strong style="color:#059669;">&#8377;<%= String.format("%,.2f", assigned.getMonthlyRent()) %></strong></div>
                    </div>
                    <div class="form-group"><label>Billing Month</label>
                        <select name="billingMonth">
                            <option value="<%= currentMonthLabel %>"><%= currentMonthLabel %></option>
                            <option value="<%= nextMonthLabel %>" selected><%= nextMonthLabel %></option>
                        </select>
                    </div>
                    <div class="form-group"><label>Payment Method</label>
                        <select name="paymentMethod">
                            <option value="UPI (GPay / PhonePe)">UPI (GPay / PhonePe / Paytm)</option>
                            <option value="NetBanking / IMPS">NetBanking / IMPS / NEFT</option>
                            <option value="Credit / Debit Card">Credit / Debit Card</option>
                        </select>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-outline" onclick="closeModal('payRentModal')">Cancel</button>
                    <button type="submit" class="btn btn-primary">Pay &#8377;<%= String.format("%,.2f", assigned.getMonthlyRent()) %></button>
                </div>
            </form>
        </div>
    </div>

    <div class="modal-overlay" id="maintenanceModal">
        <div class="modal-box">
            <div class="modal-header"><h3>Submit Maintenance Request</h3><button type="button" class="modal-close" onclick="closeModal('maintenanceModal')">&times;</button></div>
            <form action="${pageContext.request.contextPath}/maintenance" method="post">
                <input type="hidden" name="action" value="submit">
                <div class="modal-body">
                    <div class="form-group"><label>Issue Title</label><input type="text" name="title" required placeholder="e.g., Split AC servicing, Bathroom tap leak"></div>
                    <div class="form-group"><label>Priority</label>
                        <select name="priority"><option value="Low">Low</option><option value="Medium" selected>Medium</option><option value="High">High (Urgent)</option></select>
                    </div>
                    <div class="form-group"><label>Description</label><textarea name="description" required placeholder="Describe the issue and preferred visit time..."></textarea></div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-outline" onclick="closeModal('maintenanceModal')">Cancel</button>
                    <button type="submit" class="btn btn-primary">Submit Request</button>
                </div>
            </form>
        </div>
    </div>

    <div class="modal-overlay" id="contactModal">
        <div class="modal-box">
            <div class="modal-header"><h3>Contact Property Manager</h3><button type="button" class="modal-close" onclick="closeModal('contactModal')">&times;</button></div>
            <div class="modal-body">
                <div class="detail-list">
                    <div class="detail-item" style="grid-column:1/-1;"><span>Property Management Office</span><strong>PropEase India Estates Desk</strong></div>
                    <div class="detail-item"><span>Phone (IST 9 AM – 7 PM)</span><strong>+91 98480 12345</strong></div>
                    <div class="detail-item"><span>Support Email</span><strong>admin@pms.com</strong></div>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-primary" onclick="closeModal('contactModal')">Got It</button>
            </div>
        </div>
    </div>
    <% } %>

    <script>
        var tabLabels = {
            overview: "Dashboard Overview",
            residence: "My Residence",
            browse: "Browse Properties",
            payments: "Payments & Rent",
            maintenance: "Maintenance Requests",
            documents: "Lease & Applications",
            community: "Club & Amenities",
            notices: "Notice Board"
        };

        function switchTab(tabName) {
            document.querySelectorAll(".tab-view").forEach(function(v) { v.classList.remove("active-view"); });
            document.querySelectorAll(".explorer-nav button").forEach(function(b) { b.classList.remove("active"); });

            var targetView = document.getElementById("view-" + tabName);
            var targetBtn = document.getElementById("btn-" + tabName);
            if (targetView) targetView.classList.add("active-view");
            if (targetBtn) targetBtn.classList.add("active");

            var crumb = document.getElementById("activeBreadcrumb");
            if (crumb && tabLabels[tabName]) crumb.innerText = tabLabels[tabName];
            window.scrollTo({ top: 0, behavior: "smooth" });
        }

        function quickSearchMarketplace(val) {
            if (val && val.trim().length > 0) {
                switchTab("browse");
                var input = document.getElementById("tenantSearch");
                if (input) { input.value = val; filterListings(); }
            }
        }

        function openModal(id) { var m = document.getElementById(id); if (m) m.classList.add("open"); }
        function closeModal(id) { var m = document.getElementById(id); if (m) m.classList.remove("open"); }

        function openApplyModal(id, title, rent) {
            document.getElementById("applyPropId").value = id;
            document.getElementById("applyPropTitle").innerText = title + " (\u20B9" + Number(rent).toLocaleString('en-IN') + "/mo)";
            openModal("applyModal");
        }

        function openDetailsModal(id, title, type, addr, city, rent, beds) {
            document.getElementById("detTitle").innerText = title;
            document.getElementById("detType").innerText = type;
            document.getElementById("detRent").innerText = "\u20B9" + Number(rent).toLocaleString('en-IN') + " /mo";
            document.getElementById("detBeds").innerText = beds + " BHK";
            document.getElementById("detAddr").innerText = addr + ", " + city;
            document.getElementById("detApplyBtn").onclick = function() { closeModal("detailsModal"); openApplyModal(id, title, rent); };
            openModal("detailsModal");
        }

        function filterListings() {
            var grid = document.getElementById("marketplaceGrid");
            if (!grid) return;
            var q = document.getElementById("tenantSearch").value.toLowerCase();
            var t = document.getElementById("tenantType").value.toLowerCase();
            var sort = document.getElementById("tenantSort").value;
            var cards = Array.from(grid.querySelectorAll(".h-listing-card"));
            cards.forEach(function(c) {
                var ok = c.dataset.search.indexOf(q) > -1 && (t === "" || c.dataset.type === t);
                c.style.display = ok ? "flex" : "none";
            });
            if (sort === "asc") cards.sort(function(a, b) { return parseFloat(a.dataset.price) - parseFloat(b.dataset.price); });
            else if (sort === "desc") cards.sort(function(a, b) { return parseFloat(b.dataset.price) - parseFloat(a.dataset.price); });
            cards.forEach(function(c) { grid.appendChild(c); });
        }

        window.onclick = function(e) { if (e.target.classList.contains("modal-overlay")) e.target.classList.remove("open"); };
    </script>
</body>
</html>
