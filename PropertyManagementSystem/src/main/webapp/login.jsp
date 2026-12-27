<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.propertymanagement.util.HtmlUtil" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sign In — PropEase India</title>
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
                    <span class="login-portal-pill">Resident Portal</span>
                </div>
            </div>

            <div class="login-hero-center">
                <h1>Welcome to your home, simplified.</h1>
                <p>India's smartest property management platform for residents and property owners.</p>
            </div>

            <div class="login-hero-bottom">
                <div class="login-trust-card">
                    <div class="login-trust-title">
                        <span class="login-trust-check">&#10003;</span>
                        <span>Trusted across 15,000+ premium residences in Hyderabad, Bengaluru, Mumbai &amp; Pune</span>
                    </div>
                    <div class="login-trust-sub">
                        Featured Residence: Jubilee Hills Villa Townhouses, Road No. 36, Hyderabad
                    </div>
                </div>
            </div>
        </section>

        <!-- Right Panel: Login Form -->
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

                <h2 class="login-heading">Welcome Back</h2>
                <p class="login-sub">Log in to manage your residence, rent payments, and requests.</p>

                <% if (request.getAttribute("error") != null) { %>
                    <div class="alert alert-error"><%= HtmlUtil.escape((String) request.getAttribute("error")) %></div>
                <% } %>

                <% if (request.getAttribute("success") != null) { %>
                    <div class="alert alert-success"><%= HtmlUtil.escape((String) request.getAttribute("success")) %></div>
                <% } %>

                <form id="loginForm" action="${pageContext.request.contextPath}/login" method="post" autocomplete="off">
                    <div class="form-group">
                        <label for="emailInput">Email Address</label>
                        <div class="input-icon-wrap">
                            <svg class="field-icon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <rect x="2" y="4" width="20" height="16" rx="2"/><polyline points="22,6 12,13 2,6"/>
                            </svg>
                            <input type="email" id="emailInput" name="email" autocomplete="off" required placeholder="Enter your email">
                        </div>
                    </div>

                    <div class="form-group">
                        <div class="login-label-row">
                            <label for="passwordInput">Password</label>
                            <a href="javascript:void(0)" class="forgot-link" onclick="alert('Please contact your property manager at admin@pms.com to reset your password.')">Forgot password?</a>
                        </div>
                        <div class="input-icon-wrap">
                            <svg class="field-icon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <rect x="3" y="11" width="18" height="11" rx="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/>
                            </svg>
                            <input type="password" id="passwordInput" name="password" autocomplete="new-password" required placeholder="Enter your password">
                            <button type="button" class="pw-toggle-btn" onclick="togglePassword()" title="Show/Hide Password">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/>
                                </svg>
                            </button>
                        </div>
                    </div>

                    <button type="submit" class="btn-login-submit" style="margin-top: 10px;">Sign In to Portal</button>
                </form>

                <div class="auth-footer">
                    New to PropEase? <a href="${pageContext.request.contextPath}/register.jsp">Create an account</a>
                </div>

                <div class="login-ssl-footer">
                    &#128274; Secure PBKDF2-SHA256 Encrypted &middot; Powered by PropEase India
                </div>
            </div>
        </section>
    </div>

    <script>
        function clearLoginFields() {
            localStorage.removeItem("propease_remembered_email");
            sessionStorage.removeItem("propease_tab_auth");
            var form = document.getElementById("loginForm");
            if (form) form.reset();
            document.getElementById("emailInput").value = "";
            document.getElementById("passwordInput").value = "";
        }

        window.addEventListener("pageshow", clearLoginFields);
        window.addEventListener("DOMContentLoaded", clearLoginFields);

        document.getElementById("loginForm").addEventListener("submit", function () {
            sessionStorage.setItem("propease_tab_auth", "1");
        });

        function togglePassword() {
            var pw = document.getElementById("passwordInput");
            pw.type = (pw.type === "password") ? "text" : "password";
        }
    </script>
</body>
</html>
