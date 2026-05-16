<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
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
    <title>Admin Dashboard - School Management System</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link rel="stylesheet" href="style.css">
</head>
<body>
    <div class="main-container">
        <nav class="navbar navbar-expand-lg navbar-dark bg-danger">
            <div class="container">
                <a class="navbar-brand" href="#">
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
                        <i class="fas fa-tachometer-alt me-2"></i>Administrative Control Panel
                    </h2>
                </div>
            </div>

            <div class="row">
                <!-- Register New Student -->
                <div class="col-md-6 col-lg-4 mb-4">
                    <div class="card dashboard-card h-100">
                        <div class="card-body text-center">
                            <i class="fas fa-user-graduate fa-3x text-primary mb-3"></i>
                            <h5 class="card-title">Register New Student</h5>
                            <p class="card-text">Add new students to the system</p>
                            <a href="admin_register_student.jsp" class="btn btn-primary">
                                <i class="fas fa-plus me-2"></i>Register Student
                            </a>
                        </div>
                    </div>
                </div>

                <!-- Register New Teacher -->
                <div class="col-md-6 col-lg-4 mb-4">
                    <div class="card dashboard-card h-100">
                        <div class="card-body text-center">
                            <i class="fas fa-chalkboard-teacher fa-3x text-success mb-3"></i>
                            <h5 class="card-title">Register New Teacher</h5>
                            <p class="card-text">Add new teachers to the system</p>
                            <a href="admin_register_teacher.jsp" class="btn btn-success">
                                <i class="fas fa-plus me-2"></i>Register Teacher
                            </a>
                        </div>
                    </div>
                </div>

                <!-- Manage Classes -->
                <div class="col-md-6 col-lg-4 mb-4">
                    <div class="card dashboard-card h-100">
                        <div class="card-body text-center">
                            <i class="fas fa-school fa-3x text-info mb-3"></i>
                            <h5 class="card-title">Manage Classes</h5>
                            <p class="card-text">Assign teachers to classes</p>
                            <a href="admin_manage_classes.jsp" class="btn btn-info">
                                <i class="fas fa-cog me-2"></i>Manage Classes
                            </a>
                        </div>
                    </div>
                </div>

                <!-- View All Students -->
                <div class="col-md-6 col-lg-4 mb-4">
                    <div class="card dashboard-card h-100">
                        <div class="card-body text-center">
                            <i class="fas fa-users fa-3x text-warning mb-3"></i>
                            <h5 class="card-title">View All Students</h5>
                            <p class="card-text">View and manage all students</p>
                            <a href="admin_view_students.jsp" class="btn btn-warning">
                                <i class="fas fa-eye me-2"></i>View Students
                            </a>
                        </div>
                    </div>
                </div>

                <!-- View All Teachers -->
                <div class="col-md-6 col-lg-4 mb-4">
                    <div class="card dashboard-card h-100">
                        <div class="card-body text-center">
                            <i class="fas fa-user-tie fa-3x text-secondary mb-3"></i>
                            <h5 class="card-title">View All Teachers</h5>
                            <p class="card-text">View and manage all teachers</p>
                            <a href="admin_view_teachers.jsp" class="btn btn-secondary">
                                <i class="fas fa-eye me-2"></i>View Teachers
                            </a>
                        </div>
                    </div>
                </div>

                <!-- System Statistics -->
                <div class="col-md-6 col-lg-4 mb-4">
                    <div class="card dashboard-card h-100">
                        <div class="card-body text-center">
                            <i class="fas fa-chart-bar fa-3x text-dark mb-3"></i>
                            <h5 class="card-title">System Statistics</h5>
                            <p class="card-text">View system overview and statistics</p>
                            <a href="admin_statistics.jsp" class="btn btn-dark">
                                <i class="fas fa-chart-line me-2"></i>View Statistics
                            </a>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html> 