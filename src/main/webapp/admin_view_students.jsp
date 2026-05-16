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
    <title>View All Students - Admin</title>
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
                        <i class="fas fa-users me-2"></i>All Students
                    </h2>
                </div>
            </div>

            <div class="row">
                <div class="col-12">
                    <div class="card dashboard-card">
                        <div class="card-header bg-warning text-dark">
                            <h5 class="mb-0">
                                <i class="fas fa-list me-2"></i>Student List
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
                                            <th>Class</th>
                                            <th>Roll No</th>
                                            <th>Actions</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <%
                                            try (Connection conn = DBConnection.getConnection()) {
                                                String sql = "SELECT * FROM students ORDER BY class, name";
                                                PreparedStatement stmt = conn.prepareStatement(sql);
                                                ResultSet rs = stmt.executeQuery();
                                                
                                                while (rs.next()) {
                                        %>
                                            <tr>
                                                <td><%= rs.getInt("id") %></td>
                                                <td>
                                                    <% if (rs.getString("photo") != null && !rs.getString("photo").isEmpty()) { %>
                                                        <img src="images/<%= rs.getString("photo") %>" 
                                                             alt="Student Photo" 
                                                             class="rounded-circle" 
                                                             width="40" height="40">
                                                    <% } else { %>
                                                        <i class="fas fa-user-circle fa-2x text-muted"></i>
                                                    <% } %>
                                                </td>
                                                <td><%= rs.getString("name") %></td>
                                                <td><%= rs.getString("username") %></td>
                                                <td>
                                                    <span class="badge bg-primary">
                                                        <%= rs.getString("class") %>
                                                    </span>
                                                </td>
                                                <td><%= rs.getString("roll_no") %></td>
                                                <td>
                                                    <div class="btn-group" role="group">
                                                        <a href="admin_edit_student.jsp?id=<%= rs.getInt("id") %>" 
                                                           class="btn btn-warning btn-sm" title="Edit Student">
                                                            <i class="fas fa-edit"></i>
                                                        </a>
                                                        <button type="button" class="btn btn-danger btn-sm delete-student-btn" 
                                                                data-student-id="<%= rs.getInt("id") %>"
                                                                data-student-name="<%= rs.getString("name") %>"
                                                                title="Delete Student">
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
                                                    Error loading students: <%= e.getMessage() %>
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
                                    <div class="card bg-primary text-white">
                                        <div class="card-body text-center">
                                            <h5 class="card-title">
                                                <i class="fas fa-users me-2"></i>Total Students
                                            </h5>
                                            <%
                                                try (Connection conn = DBConnection.getConnection()) {
                                                    String countSql = "SELECT COUNT(*) as total FROM students";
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
                                
                                <div class="col-md-3">
                                    <div class="card bg-success text-white">
                                        <div class="card-body text-center">
                                            <h5 class="card-title">
                                                <i class="fas fa-graduation-cap me-2"></i>Classes
                                            </h5>
                                            <%
                                                try (Connection conn = DBConnection.getConnection()) {
                                                    String classSql = "SELECT COUNT(DISTINCT class) as classes FROM students";
                                                    PreparedStatement classStmt = conn.prepareStatement(classSql);
                                                    ResultSet classRs = classStmt.executeQuery();
                                                    if (classRs.next()) {
                                            %>
                                                <h3><%= classRs.getInt("classes") %></h3>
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
            const deleteButtons = document.querySelectorAll('.delete-student-btn');
            deleteButtons.forEach(button => {
                button.addEventListener('click', function() {
                    const studentId = this.getAttribute('data-student-id');
                    const studentName = this.getAttribute('data-student-name');
                    
                    if (confirm('Are you sure you want to delete student "' + studentName + '"?')) {
                        // Create a form to submit the delete request
                        const form = document.createElement('form');
                        form.method = 'POST';
                        form.action = 'AdminDeleteStudentServlet';
                        
                        const input = document.createElement('input');
                        input.type = 'hidden';
                        input.name = 'student_id';
                        input.value = studentId;
                        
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