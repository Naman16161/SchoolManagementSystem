<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Educrypt</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link rel="stylesheet" href="style.css">
</head>
<body>
    <div class="main-container" style="background: #000; color: white;">
        <!-- Hero Section -->
        <div class="text-center mb-5">
            <div class="row justify-content-center">
                <div class="col-lg-8">
                    <h1 class="display-4 fw-bold text-white mb-4">
                        <i class="fas fa-graduation-cap me-3"></i>
                        Educrypt
                    </h1>
                    <p class="lead text-white mb-5">
                        Comprehensive digital platform for modern education management
                    </p>
                </div>
            </div>
        </div>

        <!-- Login Options -->
        <div class="row justify-content-center">
            <div class="col-md-6 col-lg-4 mb-4">
                <div class="card dashboard-card h-100" style="background: #1a1a1a; color: white; border: 1px solid #333;">
                    <div class="card-body text-center">
                        <div class="mb-4">
                            <i class="fas fa-user-shield fa-3x text-danger"></i>
                        </div>
                        <h5 class="card-title text-white">Admin Portal</h5>
                        <p class="card-text text-white-50">Administrative control panel for system management.</p>
                        <a href="admin_login.jsp" class="btn btn-danger btn-custom w-100">
                            <i class="fas fa-sign-in-alt me-2"></i>Admin Login
                        </a>
                    </div>
                </div>
            </div>
            <div class="col-md-6 col-lg-4 mb-4">
                <div class="card dashboard-card h-100" style="background: #1a1a1a; color: white; border: 1px solid #333;">
                    <div class="card-body text-center">
                        <div class="mb-4">
                            <i class="fas fa-chalkboard-teacher fa-3x text-success"></i>
                        </div>
                        <h5 class="card-title text-white">Teacher Portal</h5>
                        <p class="card-text text-white-50">Manage classes, grades, attendance, and academic content.</p>
                        <a href="teacher_login.jsp" class="btn btn-success btn-custom w-100">
                            <i class="fas fa-sign-in-alt me-2"></i>Teacher Login
                        </a>
                    </div>
                </div>
            </div>
             <div class="col-md-6 col-lg-4 mb-4">
                <div class="card dashboard-card h-100" style="background: #1a1a1a; color: white; border: 1px solid #333;">
                    <div class="card-body text-center">
                        <div class="mb-4">
                            <i class="fas fa-user-graduate fa-3x text-primary"></i>
                        </div>
                        <h5 class="card-title text-white">Student Portal</h5>
                        <p class="card-text text-white-50">Access your academic information, homework, and performance records.</p>
                        <a href="login.jsp" class="btn btn-primary btn-custom w-100">
                            <i class="fas fa-sign-in-alt me-2"></i>Student Login
                        </a>
                    </div>
                </div>
            </div>
            
        </div>

        <!-- Features Section -->
        <div class="row mt-5">
            <div class="col-12">
                <h3 class="text-center text-white mb-4">
                    <i class="fas fa-star me-2"></i>Key Features
                </h3>
            </div>
        </div>

        <div class="row g-4">
            <div class="col-md-6 col-lg-3">
                <div class="card dashboard-card text-center" style="background: #1a1a1a; color: white; border: 1px solid #333;">
                    <div class="card-body">
                        <i class="fas fa-book fa-2x text-primary mb-3"></i>
                        <h6 class="card-title text-white">Homework Management</h6>
                        <p class="card-text small text-white-50">Track assignments and deadlines</p>
                    </div>
                </div>
            </div>
            <div class="col-md-6 col-lg-3">
                <div class="card dashboard-card text-center" style="background: #1a1a1a; color: white; border: 1px solid #333;">
                    <div class="card-body">
                        <i class="fas fa-money-bill-wave fa-2x text-success mb-3"></i>
                        <h6 class="card-title text-white">Fee Management</h6>
                        <p class="card-text small text-white-50">Monitor payments and receipts</p>
                    </div>
                </div>
            </div>
            <div class="col-md-6 col-lg-3">
                <div class="card dashboard-card text-center" style="background: #1a1a1a; color: white; border: 1px solid #333;">
                    <div class="card-body">
                        <i class="fas fa-calendar-check fa-2x text-info mb-3"></i>
                        <h6 class="card-title text-white">Attendance Tracking</h6>
                        <p class="card-text small text-white-50">Daily attendance records</p>
                    </div>
                </div>
            </div>
            <div class="col-md-6 col-lg-3">
                <div class="card dashboard-card text-center" style="background: #1a1a1a; color: white; border: 1px solid #333;">
                    <div class="card-body">
                        <i class="fas fa-chart-line fa-2x text-warning mb-3"></i>
                        <h6 class="card-title text-white">Performance Analytics</h6>
                        <p class="card-text small text-white-50">Track academic progress</p>
                    </div>
                </div>
            </div>
        </div>

        <!-- Footer -->
        <div class="text-center mt-5">
            <p class="text-white-50">
                <i class="fas fa-copyright me-1"></i>2024 School Management System. All rights reserved.
            </p>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>