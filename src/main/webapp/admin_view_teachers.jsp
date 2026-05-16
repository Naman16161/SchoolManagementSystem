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
    <title>View All Teachers - Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link rel="stylesheet" href="style.css">
    <style>
        .btn-group .btn {
            margin: 0 1px;
        }
        .table-responsive {
            overflow-x: auto;
        }
    </style>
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
                        <i class="fas fa-chalkboard-teacher me-2"></i>All Teachers
                    </h2>
                </div>
            </div>

            <div class="row">
                <div class="col-12">
                    <div class="card dashboard-card">
                        <div class="card-header bg-secondary text-white">
                            <h5 class="mb-0">
                                <i class="fas fa-list me-2"></i>Teacher List
                            </h5>
                        </div>
                        <div class="card-body">
                            <div class="table-responsive">
                                <table class="table table-striped table-hover">
                                    <thead class="table-dark">
                                        <tr>
                                            <th>ID</th>
                                            <th>Photo</th>
                                            <th>Name</th>
                                            <th>Username</th>
                                            <th>Email</th>
                                            <th>Assigned Classes</th>
                                            <th>Actions</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <%
                                            try (Connection conn = DBConnection.getConnection()) {
                                                String sql = "SELECT t.*, GROUP_CONCAT(tc.class_name) as assigned_classes " +
                                                           "FROM teachers t " +
                                                           "LEFT JOIN teacher_classes tc ON t.id = tc.teacher_id " +
                                                           "GROUP BY t.id " +
                                                           "ORDER BY t.name";
                                                PreparedStatement stmt = conn.prepareStatement(sql);
                                                ResultSet rs = stmt.executeQuery();
                                                
                                                while (rs.next()) {
                                        %>
                                            <tr>
                                                <td><%= rs.getInt("id") %></td>
                                                <td>
                                                    <% if (rs.getString("photo") != null && !rs.getString("photo").isEmpty()) { %>
                                                        <img src="images/<%= rs.getString("photo") %>" 
                                                             alt="Teacher Photo" 
                                                             class="rounded-circle" 
                                                             width="40" height="40">
                                                    <% } else { %>
                                                        <i class="fas fa-user-tie fa-2x text-muted"></i>
                                                    <% } %>
                                                </td>
                                                <td><%= rs.getString("name") %></td>
                                                <td><%= rs.getString("username") %></td>
                                                <td><%= rs.getString("email") != null ? rs.getString("email") : "N/A" %></td>
                                                <td>
                                                    <% 
                                                        String assignedClasses = rs.getString("assigned_classes");
                                                        if (assignedClasses != null && !assignedClasses.isEmpty()) {
                                                            String[] classes = assignedClasses.split(",");
                                                            for (String className : classes) {
                                                    %>
                                                        <span class="badge bg-success me-1"><%= className.trim() %></span>
                                                    <%
                                                            }
                                                        } else {
                                                    %>
                                                        <span class="text-muted">No classes assigned</span>
                                                    <%
                                                        }
                                                    %>
                                                </td>
                                                <td>
                                                    <div class="btn-group" role="group">
                                                        <a href="admin_edit_teacher.jsp?id=<%= rs.getInt("id") %>" 
                                                           class="btn btn-warning btn-sm" title="Edit Teacher">
                                                            <i class="fas fa-edit"></i>
                                                        </a>
                                                        <button type="button" class="btn btn-danger btn-sm delete-teacher-btn" 
                                                                data-teacher-id="<%= rs.getInt("id") %>"
                                                                data-teacher-name="<%= rs.getString("name") %>"
                                                                title="Delete Teacher">
                                                            <i class="fas fa-trash"></i>
                                                        </button>
                                                    </div>
                                                </td>
                                            </tr>
                                        <%
                                                }
                                            } catch (Exception e) {
                                                e.printStackTrace();
                                        %>
                                            <tr>
                                                <td colspan="7" class="text-center text-danger">
                                                    <i class="fas fa-exclamation-triangle me-2"></i>
                                                    Error loading teachers: <%= e.getMessage() %>
                                                </td>
                                            </tr>
                                        <%
                                            }
                                        %>
                                    </tbody>
                                </table>
                            </div>
                            
                            <!-- Statistics -->
                            <div class="row mt-4">
                                <div class="col-md-3">
                                    <div class="card bg-secondary text-white">
                                        <div class="card-body text-center">
                                            <h5 class="card-title">
                                                <i class="fas fa-chalkboard-teacher me-2"></i>Total Teachers
                                            </h5>
                                            <%
                                                try (Connection conn = DBConnection.getConnection()) {
                                                    String countSql = "SELECT COUNT(*) as total FROM teachers";
                                                    PreparedStatement countStmt = conn.prepareStatement(countSql);
                                                    ResultSet countRs = countStmt.executeQuery();
                                                    if (countRs.next()) {
                                            %>
                                                <h3><%= countRs.getInt("total") %></h3>
                                            <%
                                                    }
                                                } catch (Exception e) {
                                            %>
                                                <h3>0</h3>
                                            <%
                                                }
                                            %>
                                        </div>
                                    </div>
                                </div>
                                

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
    <script>
        // Add event listeners for delete buttons
        document.addEventListener('DOMContentLoaded', function() {
            const deleteButtons = document.querySelectorAll('.delete-teacher-btn');
            deleteButtons.forEach(button => {
                button.addEventListener('click', function() {
                    const teacherId = this.getAttribute('data-teacher-id');
                    const teacherName = this.getAttribute('data-teacher-name');
                    
                    if (confirm('Are you sure you want to delete teacher "' + teacherName + '"?')) {
                        // Create a form to submit the delete request
                        const form = document.createElement('form');
                        form.method = 'POST';
                        form.action = 'AdminDeleteTeacherServlet';
                        
                        const input = document.createElement('input');
                        input.type = 'hidden';
                        input.name = 'teacher_id';
                        input.value = teacherId;
                        
                        form.appendChild(input);
                        document.body.appendChild(form);
                        form.submit();
                    }
                });
            });
        });
    </script>
</body>
</html> 