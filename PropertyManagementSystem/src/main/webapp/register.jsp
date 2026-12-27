<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.propertymanagement.util.HtmlUtil" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Create Account — PropEase India</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body class="login-split-body">

    <div class="login-split-wrapper">
        <!-- Left Panel: Architectural Hero -->
        <section class="login-hero-panel">
            <div class="login-hero-top">
                <div class="brand-logo-wrap">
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
                        <span class="brand-tagline">Property Management Platform</span>
                    </div>
                </div>
                <div>
                    <span class="login-portal-pill">New Resident Onboarding</span>
                </div>
            </div>

            <div class="login-hero-center">
                <h1>Find your next home across India.</h1>
                <p>Browse verified apartments, villas, and condos in Hyderabad, Bengaluru, Mumbai, Pune, and Vijayawada—with seamless UPI rent payments.</p>
            </div>

            <div class="login-hero-bottom">
                <div class="login-trust-card">
                    <div class="login-trust-title">
                        <span class="login-trust-check">&#10003;</span>
                        <span>Instant lease tracking, 1-click maintenance tickets, and digital rent receipts</span>
                    </div>
                    <div class="login-trust-sub">
                        Zero brokerage portal &middot; Verified residences across India
                    </div>
                </div>
            </div>
        </section>

        <!-- Right Panel: Registration Form -->
        <section class="login-form-panel">
            <div class="login-form-box">
                <div class="login-brand-center">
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
                </div>

                <h2 class="login-heading">Create Resident Account</h2>
                <p class="login-sub">Set up your account to apply for properties and manage your lease.</p>

                <% if (request.getAttribute("error") != null) { %>
                    <div class="alert alert-error"><%= HtmlUtil.escape((String) request.getAttribute("error")) %></div>
                <% } %>

                <form id="registerForm" action="${pageContext.request.contextPath}/register" method="post" autocomplete="off" onsubmit="return validateRegister()">
                    <div class="form-group">
                        <label for="nameInput">Full Name</label>
                        <div class="input-icon-wrap">
                            <svg class="field-icon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/>
                            </svg>
                            <input type="text" id="nameInput" name="name" required placeholder="Enter your full name">
                        </div>
                    </div>

                    <div class="form-group">
                        <label for="regEmailInput">Email Address</label>
                        <div class="input-icon-wrap">
                            <svg class="field-icon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <rect x="2" y="4" width="20" height="16" rx="2"/><polyline points="22,6 12,13 2,6"/>
                            </svg>
                            <input type="email" id="regEmailInput" name="email" autocomplete="off" required placeholder="Enter your email">
                        </div>
                    </div>

                    <div class="form-group">
                        <label for="regPassword">Password</label>
                        <div class="input-icon-wrap">
                            <svg class="field-icon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <rect x="3" y="11" width="18" height="11" rx="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/>
                            </svg>
                            <input type="password" id="regPassword" name="password" autocomplete="new-password" minlength="6" required placeholder="Create a password (min. 6 characters)">
                            <button type="button" class="pw-toggle-btn" onclick="toggleRegPw('regPassword')" title="Show/Hide Password">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/>
                                </svg>
                            </button>
                        </div>
                    </div>

                    <div class="form-group">
                        <label for="regConfirmPassword">Confirm Password</label>
                        <div class="input-icon-wrap">
                            <svg class="field-icon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <rect x="3" y="11" width="18" height="11" rx="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/>
                            </svg>
                            <input type="password" id="regConfirmPassword" autocomplete="new-password" minlength="6" required placeholder="Re-enter your password">
                        </div>
                    </div>

                    <button type="submit" class="btn-login-submit" style="margin-top: 8px;">Create Account</button>
                </form>

                <div class="auth-footer">
                    Already have an account? <a href="${pageContext.request.contextPath}/login.jsp">Sign in here</a>
                </div>

                <div class="login-ssl-footer">
                    &#128274; Secure PBKDF2-SHA256 Encrypted &middot; Powered by PropEase India
                </div>
            </div>
        </section>
    </div>

    <script>
        function toggleRegPw(id) {
            var el = document.getElementById(id);
            el.type = (el.type === "password") ? "text" : "password";
        }
        function validateRegister() {
            var p1 = document.getElementById("regPassword").value;
            var p2 = document.getElementById("regConfirmPassword").value;
            if (p1 !== p2) {
                alert("Passwords do not match. Please re-enter.");
                return false;
            }
            return true;
        }
    </script>
</body>
</html>
