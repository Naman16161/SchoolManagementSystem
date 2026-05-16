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
    
    String studentId = request.getParameter("id");
    if (studentId == null || studentId.isEmpty()) {
        response.sendRedirect("admin_view_students.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Edit Student - Admin</title>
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
            <div class="row justify-content-center">
                <div class="col-md-8">
                    <div class="card dashboard-card">
                        <div class="card-header bg-warning text-dark">
                            <h4 class="mb-0">
                                <i class="fas fa-edit me-2"></i>Edit Student
                            </h4>
                        </div>
                        <div class="card-body p-4">
                            <%
                                try (Connection conn = DBConnection.getConnection()) {
                                    String sql = "SELECT * FROM students WHERE id = ?";
                                    PreparedStatement stmt = conn.prepareStatement(sql);
                                    stmt.setString(1, studentId);
                                    ResultSet rs = stmt.executeQuery();
                                    
                                    if (rs.next()) {
                            %>
                                <form action="AdminUpdateStudentServlet" method="post" enctype="multipart/form-data">
                                    <input type="hidden" name="student_id" value="<%= rs.getInt("id") %>">
                                    
                                    <div class="row">
                                        <div class="col-md-6 mb-3">
                                            <label for="name" class="form-label">
                                                <i class="fas fa-user me-2"></i>Full Name
                                            </label>
                                            <input type="text" class="form-control" id="name" name="name" 
                                                   value="<%= rs.getString("name") %>" required>
                                        </div>
                                        <div class="col-md-6 mb-3">
                                            <label for="username" class="form-label">
                                                <i class="fas fa-at me-2"></i>Username
                                            </label>
                                            <input type="text" class="form-control" id="username" name="username" 
                                                   value="<%= rs.getString("username") %>" required>
                                        </div>
                                    </div>
                                    
                                    <div class="row">
                                        <div class="col-md-6 mb-3">
                                            <label for="password" class="form-label">
                                                <i class="fas fa-lock me-2"></i>Password
                                            </label>
                                            <input type="password" class="form-control" id="password" name="password" 
                                                   placeholder="Enter new password (leave blank to keep current)">
                                        </div>
                                        <div class="col-md-6 mb-3">
                                            <label for="roll_no" class="form-label">
                                                <i class="fas fa-id-card me-2"></i>Roll Number
                                            </label>
                                            <input type="text" class="form-control" id="roll_no" name="roll_no" 
                                                   value="<%= rs.getString("roll_no") %>" required>
                                        </div>
                                    </div>
                                    
                                    <div class="row">
                                        <div class="col-md-6 mb-3">
                                            <label for="class" class="form-label">
                                                <i class="fas fa-school me-2"></i>Class
                                            </label>
                                            <select class="form-select" id="class" name="class" required>
                                                <option value="">Select Class</option>
                                                <option value="Class 1" <%= "Class 1".equals(rs.getString("class")) ? "selected" : "" %>>Class 1</option>
                                                <option value="Class 2" <%= "Class 2".equals(rs.getString("class")) ? "selected" : "" %>>Class 2</option>
                                                <option value="Class 3" <%= "Class 3".equals(rs.getString("class")) ? "selected" : "" %>>Class 3</option>
                                                <option value="Class 4" <%= "Class 4".equals(rs.getString("class")) ? "selected" : "" %>>Class 4</option>
                                                <option value="Class 5" <%= "Class 5".equals(rs.getString("class")) ? "selected" : "" %>>Class 5</option>
                                                <option value="Class 6" <%= "Class 6".equals(rs.getString("class")) ? "selected" : "" %>>Class 6</option>
                                                <option value="Class 7" <%= "Class 7".equals(rs.getString("class")) ? "selected" : "" %>>Class 7</option>
                                                <option value="Class 8" <%= "Class 8".equals(rs.getString("class")) ? "selected" : "" %>>Class 8</option>
                                                <option value="Class 9" <%= "Class 9".equals(rs.getString("class")) ? "selected" : "" %>>Class 9</option>
                                                <option value="Class 10" <%= "Class 10".equals(rs.getString("class")) ? "selected" : "" %>>Class 10</option>
                                                <option value="Class 11" <%= "Class 11".equals(rs.getString("class")) ? "selected" : "" %>>Class 11</option>
                                                <option value="Class 12" <%= "Class 12".equals(rs.getString("class")) ? "selected" : "" %>>Class 12</option>
                                            </select>
                                        </div>
                                        <div class="col-md-6 mb-3">
                                            <label for="photo" class="form-label">
                                                <i class="fas fa-image me-2"></i>Profile Photo
                                            </label>
                                            <input type="file" class="form-control" id="photo" name="photo" 
                                                   accept="image/*" onchange="previewImage(this)">
                                            <small class="text-muted">Supported formats: JPG, PNG, GIF (Max 2MB)</small>
                                        </div>
                                    </div>
                                    
                                    <div class="row">
                                        <div class="col-md-6 mb-3">
                                            <label class="form-label">
                                                <i class="fas fa-eye me-2"></i>Current Photo
                                            </label>
                                            <div class="text-center">
                                                <img src="images/<%= rs.getString("photo") != null ? rs.getString("photo") : "default.jpg" %>" 
                                                     alt="Current Photo" class="img-thumbnail" style="max-width: 150px; max-height: 150px;">
                                            </div>
                                        </div>
                                        <div class="col-md-6 mb-3">
                                            <label class="form-label">
                                                <i class="fas fa-eye me-2"></i>New Photo Preview
                                            </label>
                                            <div id="imagePreview" class="text-center" style="display: none;">
                                                <img id="preview" src="" alt="Preview" class="img-thumbnail" style="max-width: 150px; max-height: 150px;">
                                            </div>
                                            <div id="noImage" class="text-center text-muted">
                                                <i class="fas fa-user fa-3x"></i>
                                                <p class="mt-2">No new image selected</p>
                                            </div>
                                        </div>
                                    </div>
                                    

                                    
                                    <div class="d-grid gap-2 d-md-flex justify-content-md-end">
                                        <a href="admin_view_students.jsp" class="btn btn-secondary me-md-2">
                                            <i class="fas fa-arrow-left me-2"></i>Back to Students
                                        </a>
                                        <button type="submit" class="btn btn-warning">
                                            <i class="fas fa-save me-2"></i>Update Student
                                        </button>
                                    </div>
                                </form>
                            <%
                                    } else {
                            %>
                                <div class="alert alert-danger">
                                    <i class="fas fa-exclamation-triangle me-2"></i>
                                    Student not found!
                                </div>
                                <a href="admin_view_students.jsp" class="btn btn-secondary">
                                    <i class="fas fa-arrow-left me-2"></i>Back to Students
                                </a>
                            <%
                                    }
                                } catch (Exception e) {
                            %>
                                <div class="alert alert-danger">
                                    <i class="fas fa-exclamation-triangle me-2"></i>
                                    Error loading student: <%= e.getMessage() %>
                                </div>
                                <a href="admin_view_students.jsp" class="btn btn-secondary">
                                    <i class="fas fa-arrow-left me-2"></i>Back to Students
                                </a>
                            <%
                                }
                            %>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        function previewImage(input) {
            const preview = document.getElementById('preview');
            const imagePreview = document.getElementById('imagePreview');
            const noImage = document.getElementById('noImage');
            
            if (input.files && input.files[0]) {
                const reader = new FileReader();
                
                reader.onload = function(e) {
                    preview.src = e.target.result;
                    imagePreview.style.display = 'block';
                    noImage.style.display = 'none';
                }
                
                reader.readAsDataURL(input.files[0]);
            } else {
                imagePreview.style.display = 'none';
                noImage.style.display = 'block';
            }
        }
    </script>
</body>
</html> 