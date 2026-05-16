<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page session="true" %>
<%
    // Check if user is logged in as a student
    if (session.getAttribute("studentId") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Student Dashboard - School Management System</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link rel="stylesheet" href="style.css">
</head>
<body>
    <div class="main-container">
        <!-- User Header -->
        <div class="user-header">
            <div class="row align-items-center">
                <div class="col-md-2 text-center">
                    <img src="images/<%= session.getAttribute("photo") %>" alt="Student Photo" 
                         class="rounded-circle" width="80" height="80">
                </div>
                <div class="col-md-8">
                    <h3 class="mb-1">
                        <i class="fas fa-user-graduate me-2"></i>
                        Welcome, <%= session.getAttribute("name") %>
                    </h3>
                    <p class="mb-0">
                        <i class="fas fa-graduation-cap me-2"></i>Class: <%= session.getAttribute("className") %> | 
                        <i class="fas fa-hashtag me-2"></i>Roll No: <%= session.getAttribute("roll_no") %>
                    </p>
                </div>
                <div class="col-md-2 text-end">
                    <a href="index.jsp" class="btn btn-outline-light btn-sm">
                        <i class="fas fa-sign-out-alt me-1"></i>Logout
                    </a>
                </div>
            </div>
        </div>

        <!-- Dashboard Navigation -->
        <div class="row g-4">
            <div class="col-md-6 col-lg-4">
                <div class="card dashboard-card h-100">
                    <div class="card-body text-center">
                        <div class="mb-3">
                            <i class="fas fa-book fa-3x text-primary"></i>
                        </div>
                        <h5 class="card-title">Homework</h5>
                        <p class="card-text">View and manage your homework assignments</p>
                        <a href="homework.jsp" class="btn btn-primary btn-custom">
                            <i class="fas fa-arrow-right me-2"></i>View Homework
                        </a>
                    </div>
                </div>
            </div>

            <div class="col-md-6 col-lg-4">
                <div class="card dashboard-card h-100">
                    <div class="card-body text-center">
                        <div class="mb-3">
                            <i class="fas fa-money-bill-wave fa-3x text-success"></i>
                        </div>
                        <h5 class="card-title">Fee Management</h5>
                        <p class="card-text">Check your fee details and payment history</p>
                        <a href="fee.jsp" class="btn btn-success btn-custom">
                            <i class="fas fa-arrow-right me-2"></i>View Fees
                        </a>
                    </div>
                </div>
            </div>

            <div class="col-md-6 col-lg-4">
                <div class="card dashboard-card h-100">
                    <div class="card-body text-center">
                        <div class="mb-3">
                            <i class="fas fa-calendar-check fa-3x text-info"></i>
                        </div>
                        <h5 class="card-title">Attendance</h5>
                        <p class="card-text">Track your daily attendance records</p>
                        <a href="attendence.jsp" class="btn btn-info btn-custom">
                            <i class="fas fa-arrow-right me-2"></i>View Attendance
                        </a>
                    </div>
                </div>
            </div>

            <div class="col-md-6 col-lg-4">
                <div class="card dashboard-card h-100">
                    <div class="card-body text-center">
                        <div class="mb-3">
                            <i class="fas fa-chart-line fa-3x text-warning"></i>
                        </div>
                        <h5 class="card-title">Performance</h5>
                        <p class="card-text">View your academic performance and grades</p>
                        <a href="performance.jsp" class="btn btn-warning btn-custom">
                            <i class="fas fa-arrow-right me-2"></i>View Performance
                        </a>
                    </div>
                </div>
            </div>

            <div class="col-md-6 col-lg-4">
                <div class="card dashboard-card h-100">
                    <div class="card-body text-center">
                        <div class="mb-3">
                            <i class="fas fa-file-alt fa-3x text-secondary"></i>
                        </div>
                        <h5 class="card-title">Syllabus</h5>
                        <p class="card-text">Access subject syllabus and curriculum</p>
                        <a href="syllabus.jsp" class="btn btn-secondary btn-custom">
                            <i class="fas fa-arrow-right me-2"></i>View Syllabus
                        </a>
                    </div>
                </div>
            </div>

            <div class="col-md-6 col-lg-4">
                <div class="card dashboard-card h-100">
                    <div class="card-body text-center">
                        <div class="mb-3">
                            <i class="fas fa-clock fa-3x text-danger"></i>
                        </div>
                        <h5 class="card-title">Time Table</h5>
                        <p class="card-text">View your class schedule and timetable</p>
                        <a href="timetable.jsp" class="btn btn-danger btn-custom">
                            <i class="fas fa-arrow-right me-2"></i>View Time Table
                        </a>
                    </div>
                </div>
            </div>
        </div>

        <!-- Quick Stats -->
        <div class="row mt-5">
            <div class="col-12">
                <h4 class="text-center text-white mb-4">
                    <i class="fas fa-chart-bar me-2"></i>Quick Overview
                </h4>
            </div>
        </div>

        <div class="row g-3">
            <div class="col-md-3">
                <div class="card dashboard-card text-center">
                    <div class="card-body">
                        <i class="fas fa-book-open fa-2x text-primary mb-2"></i>
                        <h6 class="card-title">Active Homework</h6>
                        <p class="card-text">Track assignments</p>
                    </div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="card dashboard-card text-center">
                    <div class="card-body">
                        <i class="fas fa-calendar-check fa-2x text-success mb-2"></i>
                        <h6 class="card-title">Attendance Rate</h6>
                        <p class="card-text">Monitor attendance</p>
                    </div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="card dashboard-card text-center">
                    <div class="card-body">
                        <i class="fas fa-chart-line fa-2x text-info mb-2"></i>
                        <h6 class="card-title">Performance</h6>
                        <p class="card-text">Track grades</p>
                    </div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="card dashboard-card text-center">
                    <div class="card-body">
                        <i class="fas fa-money-bill-wave fa-2x text-warning mb-2"></i>
                        <h6 class="card-title">Fee Status</h6>
                        <p class="card-text">Check payments</p>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>