=====================================================================
Property Management System - Complete Edition (Java MVC + MySQL 8)
=====================================================================

QUICK SETUP IN ECLIPSE:
1. Database:
   - Open MySQL Workbench and run 'property_db.sql' (for a fresh DB)
     OR run 'upgrade_existing_db.sql' if you already have property_db.
2. Import into Eclipse:
   - File -> Import -> General -> Existing Projects into Workspace
   - Select Archive File -> choose PropertyManagementSystem-Complete.zip -> Finish.
3. Add MySQL Driver JAR:
   - Paste 'mysql-connector-j-8.x.x.jar' into: src/main/webapp/WEB-INF/lib/
   - Right-click project -> Refresh.
4. Set MySQL Password:
   - Open 'src/main/java/db.properties' and set your db.user and db.password.
5. Configure Tomcat 9:
   - Right-click project -> Properties -> Targeted Runtimes -> Apache Tomcat v9.0.
6. Run:
   - Right-click project -> Run As -> Run on Server -> Tomcat v9.0 -> Finish.

DEFAULT LOGIN CREDENTIALS:
- Admin:  admin@pms.com / admin123
- Tenant: john@example.com / tenant123
