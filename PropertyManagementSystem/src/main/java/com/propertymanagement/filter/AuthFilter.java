package com.propertymanagement.filter;

import java.io.IOException;
import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import com.propertymanagement.model.User;

@WebFilter(urlPatterns = { "/tenant/*", "/admin/*", "/property", "/payment", "/maintenance", "/profile", "/export" })
public class AuthFilter implements Filter {

	@Override
	public void init(FilterConfig filterConfig) throws ServletException {
	}

	@Override
	public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
			throws IOException, ServletException {

		HttpServletRequest request = (HttpServletRequest) req;
		HttpServletResponse response = (HttpServletResponse) res;

		// 1. Strictly prevent browser caching of protected pages
		response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate, private");
		response.setHeader("Pragma", "no-cache");
		response.setDateHeader("Expires", 0);

		String ctx = request.getContextPath();
		HttpSession session = request.getSession(false);
		User user = (session != null) ? (User) session.getAttribute("user") : null;

		// 2. If not logged in (e.g., URL pasted on another device or incognito window),
		// block immediately
		if (user == null) {
			response.sendRedirect(ctx + "/login.jsp");
			return;
		}

		// 3. Bind session to the original device/browser User-Agent
		String currentAgent = request.getHeader("User-Agent");
		String loginAgent = (String) session.getAttribute("loginUserAgent");
		if (loginAgent != null && currentAgent != null && !loginAgent.equals(currentAgent)) {
			session.invalidate();
			response.sendRedirect(ctx + "/login.jsp");
			return;
		}

		String uri = request.getRequestURI();
		String action = request.getParameter("action");
		boolean isAdmin = "ADMIN".equalsIgnoreCase(user.getRole());
		boolean isTenant = "TENANT".equalsIgnoreCase(user.getRole());

		// 4. Block direct access to raw JSP files
		if (uri.endsWith("/tenant/dashboard.jsp")) {
			response.sendRedirect(ctx + (isTenant ? "/property?action=tenantDashboard" : "/property?action=dashboard"));
			return;
		}
		if (uri.endsWith("/admin/dashboard.jsp")) {
			response.sendRedirect(ctx + (isAdmin ? "/property?action=dashboard" : "/property?action=tenantDashboard"));
			return;
		}

		// 5. Enforce strict Admin vs. Tenant role separation
		boolean isAdminRoute = uri.contains("/admin/") || uri.endsWith("/export") || "dashboard".equals(action)
				|| "add".equals(action) || "edit".equals(action) || "update".equals(action) || "delete".equals(action)
				|| "assignTenant".equals(action) || "endLease".equals(action) || "approveApp".equals(action)
				|| "rejectApp".equals(action) || "updateStatus".equals(action);

		boolean isTenantRoute = uri.contains("/tenant/") || "tenantDashboard".equals(action)
				|| "applyProperty".equals(action) || "vacateLease".equals(action) || "payRent".equals(action)
				|| "submit".equals(action);

		if (isAdminRoute && !isAdmin) {
			response.sendRedirect(ctx + "/property?action=tenantDashboard");
			return;
		}
		if (isTenantRoute && !isTenant) {
			response.sendRedirect(ctx + "/property?action=dashboard");
			return;
		}

		chain.doFilter(request, response);
	}

	@Override
	public void destroy() {
	}
}
