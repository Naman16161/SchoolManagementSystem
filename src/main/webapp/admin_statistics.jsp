<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="util.DBConnection" %>
<%
    // Check if admin is logged in
    if (session.getAttribute("adminId") == null) {
        response.sendRedirect("admin_login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>System Statistics - Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link rel="stylesheet" href="style.css">
</head>
<body>
    <div class="main-container">
        <nav class="navbar navbar-expand-lg navbar-dark bg-danger">
            <div class="container">
                <a class="navbar-brand" href="admin_dashboard.jsp">
                    <i class="fas fa-user-shield me-2"></i>Admin Dashboard
                </a>
                <div class="navbar-nav ms-auto">
                    <span class="navbar-text me-3">
                        <i class="fas fa-user me-1"></i>Welcome, <%= session.getAttribute("adminName") %>
                    </span>
                    <a class="nav-link" href="clear_session.jsp">
                        <i class="fas fa-sign-out-alt me-1"></i>Logout
                    </a>
                </div>
            </div>
        </nav>

        <div class="container mt-4">
            <div class="row">
                <div class="col-12">
                    <h2 class="mb-4">
                        <i class="fas fa-chart-bar me-2"></i>System Statistics
                    </h2>
                </div>
            </div>

            <!-- Statistics Cards -->
            <div class="row mb-4">
                <div class="col-md-3 mb-3">
                    <div class="card bg-primary text-white">
                        <div class="card-body text-center">
                            <i class="fas fa-users fa-3x mb-3"></i>
                            <h5 class="card-title">Total Students</h5>
                            <%
                                try (Connection conn = DBConnection.getConnection()) {
                                    String sql = "SELECT COUNT(*) as count FROM students";
                                    PreparedStatement stmt = conn.prepareStatement(sql);
                                    ResultSet rs = stmt.executeQuery();
                                    if (rs.next()) {
                            %>
                                <h2><%= rs.getInt("count") %></h2>
                            <%
                                    }
                                } catch (Exception e) {
                            %>
                                <h2>0</h2>
                            <%
                                }
                            %>
                        </div>
                    </div>
                </div>

                <div class="col-md-3 mb-3">
                    <div class="card bg-success text-white">
                        <div class="card-body text-center">
                            <i class="fas fa-chalkboard-teacher fa-3x mb-3"></i>
                            <h5 class="card-title">Total Teachers</h5>
                            <%
                                try (Connection conn = DBConnection.getConnection()) {
                                    String sql = "SELECT COUNT(*) as count FROM teachers";
                                    PreparedStatement stmt = conn.prepareStatement(sql);
                                    ResultSet rs = stmt.executeQuery();
                                    if (rs.next()) {
                            %>
                                <h2><%= rs.getInt("count") %></h2>
                            <%
                                    }
                                } catch (Exception e) {
                            %>
                                <h2>0</h2>
                            <%
                                }
                            %>
                        </div>
                    </div>
                </div>

                <div class="col-md-3 mb-3">
                    <div class="card bg-info text-white">
                        <div class="card-body text-center">
                            <i class="fas fa-graduation-cap fa-3x mb-3"></i>
                            <h5 class="card-title">Active Classes</h5>
                            <%
                                try (Connection conn = DBConnection.getConnection()) {
                                    String sql = "SELECT COUNT(DISTINCT class) as count FROM students";
                                    PreparedStatement stmt = conn.prepareStatement(sql);
                                    ResultSet rs = stmt.executeQuery();
                                    if (rs.next()) {
                            %>
                                <h2><%= rs.getInt("count") %></h2>
                            <%
                                    }
                                } catch (Exception e) {
                            %>
                                <h2>0</h2>
                            <%
                                }
                            %>
                        </div>
                    </div>
                </div>


            </div>

            <!-- Detailed Statistics -->
            <div class="row">
                <div class="col-md-6 mb-4">
                    <div class="card dashboard-card">
                        <div class="card-header bg-primary text-white">
                            <h5 class="mb-0">
                                <i class="fas fa-users me-2"></i>Students by Class
                            </h5>
                        </div>
                        <div class="card-body">
                            <div class="table-responsive">
                                <table class="table table-sm">
                                    <thead>
                                        <tr>
                                            <th>Class</th>
                                            <th>Count</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <%
                                            try (Connection conn = DBConnection.getConnection()) {
                                                String sql = "SELECT class, COUNT(*) as count FROM students GROUP BY class ORDER BY class";
                                                PreparedStatement stmt = conn.prepareStatement(sql);
                                                ResultSet rs = stmt.executeQuery();
                                                while (rs.next()) {
                                        %>
                                            <tr>
                                                <td><%= rs.getString("class") %></td>
                                                <td>
                                                    <span class="badge bg-primary"><%= rs.getInt("count") %></span>
                                                </td>
                                            </tr>
                                        <%
                                                }
                                            } catch (Exception e) {
                                        %>
                                            <tr>
                                                <td colspan="2" class="text-center text-danger">
                                                    Error loading data: <%= e.getMessage() %>
                                                </td>
                                            </tr>
                                        <%
                                            }
                                        %>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="col-md-6 mb-4">
                    <div class="card dashboard-card">
                        <div class="card-header bg-success text-white">
                            <h5 class="mb-0">
                                <i class="fas fa-chalkboard-teacher me-2"></i>Teachers by Class Assignment
                            </h5>
                        </div>
                        <div class="card-body">
                            <div class="table-responsive">
                                <table class="table table-sm">
                                    <thead>
                                        <tr>
                                            <th>Class</th>
                                            <th>Assigned Teachers</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <%
                                            try (Connection conn = DBConnection.getConnection()) {
                                                String sql = "SELECT tc.class_name, COUNT(tc.teacher_id) as count " +
                                                           "FROM teacher_classes tc " +
                                                           "GROUP BY tc.class_name " +
                                                           "ORDER BY tc.class_name";
                                                PreparedStatement stmt = conn.prepareStatement(sql);
                                                ResultSet rs = stmt.executeQuery();
                                                while (rs.next()) {
                                        %>
                                            <tr>
                                                <td><%= rs.getString("class_name") %></td>
                                                <td>
                                                    <span class="badge bg-success"><%= rs.getInt("count") %></span>
                                                </td>
                                            </tr>
                                        <%
                                                }
                                            } catch (Exception e) {
                                        %>
                                            <tr>
                                                <td colspan="2" class="text-center text-danger">
                                                    Error loading data: <%= e.getMessage() %>
                                                </td>
                                            </tr>
                                        <%
                                            }
                                        %>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                </div>
            </div>



            <!-- Back to Dashboard -->
            <div class="text-center mt-4">
                <a href="admin_dashboard.jsp" class="btn btn-secondary">
                    <i class="fas fa-arrow-left me-2"></i>Back to Dashboard
                </a>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html> 