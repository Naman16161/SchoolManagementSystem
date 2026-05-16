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
    <title>Manage Classes - Admin</title>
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
                        <i class="fas fa-school me-2"></i>Manage Teacher-Class Assignments
                    </h2>
                </div>
            </div>

            <!-- Assign Teacher to Class -->
            <div class="row mb-4">
                <div class="col-md-6">
                    <div class="card dashboard-card">
                        <div class="card-header bg-info text-white">
                            <h5 class="mb-0">
                                <i class="fas fa-plus me-2"></i>Assign Teacher to Class
                            </h5>
                        </div>
                        <div class="card-body">
                            <form action="AdminManageClassesServlet" method="post">
                                <input type="hidden" name="action" value="assign">
                                
                                <div class="mb-3">
                                    <label for="teacher_id" class="form-label">Select Teacher</label>
                                    <select class="form-select" id="teacher_id" name="teacher_id" required>
                                        <option value="">Choose Teacher</option>
                                        <%
                                            try (Connection conn = DBConnection.getConnection()) {
                                                String sql = "SELECT id, name FROM teachers ORDER BY name";
                                                PreparedStatement stmt = conn.prepareStatement(sql);
                                                ResultSet rs = stmt.executeQuery();
                                                while (rs.next()) {
                                        %>
                                            <option value="<%= rs.getInt("id") %>">
                                                <%= rs.getString("name") %>
                                            </option>
                                        <%
                                                }
                                            } catch (Exception e) {
                                                e.printStackTrace();
                                            }
                                        %>
                                    </select>
                                </div>
                                
                                <div class="mb-3">
                                    <label for="class_name" class="form-label">Select Class</label>
                                    <select class="form-select" id="class_name" name="class_name" required>
                                        <option value="">Choose Class</option>
                                        <option value="Class 1">Class 1</option>
                                        <option value="Class 2">Class 2</option>
                                        <option value="Class 3">Class 3</option>
                                        <option value="Class 4">Class 4</option>
                                        <option value="Class 5">Class 5</option>
                                        <option value="Class 6">Class 6</option>
                                        <option value="Class 7">Class 7</option>
                                        <option value="Class 8">Class 8</option>
                                        <option value="Class 9">Class 9</option>
                                        <option value="Class 10">Class 10</option>
                                        <option value="Class 11">Class 11</option>
                                        <option value="Class 12">Class 12</option>
                                    </select>
                                </div>
                                
                                <button type="submit" class="btn btn-info">
                                    <i class="fas fa-plus me-2"></i>Assign Teacher
                                </button>
                            </form>
                        </div>
                    </div>
                </div>

                <!-- Current Assignments -->
                <div class="col-md-6">
                    <div class="card dashboard-card">
                        <div class="card-header bg-warning text-dark">
                            <h5 class="mb-0">
                                <i class="fas fa-list me-2"></i>Current Assignments
                            </h5>
                        </div>
                        <div class="card-body">
                            <div class="table-responsive">
                                <table class="table table-sm">
                                    <thead>
                                        <tr>
                                            <th>Teacher</th>
                                            <th>Class</th>
                                            <th>Action</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <%
                                            try (Connection conn = DBConnection.getConnection()) {
                                                String sql = "SELECT tc.teacher_id, tc.class_name, t.name " +
                                                           "FROM teacher_classes tc " +
                                                           "JOIN teachers t ON tc.teacher_id = t.id " +
                                                           "ORDER BY tc.class_name, t.name";
                                                PreparedStatement stmt = conn.prepareStatement(sql);
                                                ResultSet rs = stmt.executeQuery();
                                                while (rs.next()) {
                                        %>
                                            <tr>
                                                <td><%= rs.getString("name") %></td>
                                                <td><%= rs.getString("class_name") %></td>
                                                <td>
                                                    <form action="AdminManageClassesServlet" method="post" style="display: inline;">
                                                        <input type="hidden" name="action" value="remove">
                                                        <input type="hidden" name="teacher_id" value="<%= rs.getInt("teacher_id") %>">
                                                        <input type="hidden" name="class_name" value="<%= rs.getString("class_name") %>">
                                                        <button type="submit" class="btn btn-danger btn-sm" 
                                                                onclick="return confirm('Remove this assignment?')">
                                                            <i class="fas fa-trash"></i>
                                                        </button>
                                                    </form>
                                                </td>
                                            </tr>
                                        <%
                                                }
                                            } catch (Exception e) {
                                                e.printStackTrace();
                                            }
                                        %>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Messages -->
            <% if (request.getAttribute("error") != null) { %>
                <div class="alert alert-danger alert-dismissible fade show" role="alert">
                    <i class="fas fa-exclamation-triangle me-2"></i>
                    <%= request.getAttribute("error") %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            <% } %>
            
            <% if (request.getAttribute("success") != null) { %>
                <div class="alert alert-success alert-dismissible fade show" role="alert">
                    <i class="fas fa-check-circle me-2"></i>
                    <%= request.getAttribute("success") %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            <% } %>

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