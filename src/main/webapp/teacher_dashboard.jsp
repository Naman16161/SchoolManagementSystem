<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" import="java.sql.*, util.DBConnection" %>
<%@ page session="true" %>
<%
    // Check if user is logged in as a teacher
    if (session.getAttribute("teacherId") == null) {
        response.sendRedirect("teacher_login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Teacher Dashboard - School Management System</title>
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
                    <img src="images/<%= session.getAttribute("teacherPhoto") %>" alt="Teacher Photo" 
                         class="rounded-circle" width="80" height="80">
                </div>
                <div class="col-md-8">
                    <h3 class="mb-1">
                        <i class="fas fa-chalkboard-teacher me-2"></i>
                        Welcome, <%= session.getAttribute("teacherName") %>
                    </h3>
                    <p class="mb-0">
                        <i class="fas fa-envelope me-2"></i>Email: <%= session.getAttribute("teacherEmail") %>
                    </p>
                </div>
                <div class="col-md-2 text-end">
                    <a href="index.jsp" class="btn btn-outline-light btn-sm">
                        <i class="fas fa-sign-out-alt me-1"></i>Logout
                    </a>
                </div>
            </div>
        </div>

        <!-- Teacher's Assigned Classes -->
        <div class="row mb-4">
            <div class="col-12">
                <div class="card dashboard-card">
                    <div class="card-header bg-primary text-white">
                        <h5 class="mb-0">
                            <i class="fas fa-school me-2"></i>Your Assigned Classes
                        </h5>
                    </div>
                    <div class="card-body">
                        <%
                            try {
                                Connection conn = util.DBConnection.getConnection();
                                String teacherId = session.getAttribute("teacherId").toString();
                                
                                String sql = "SELECT tc.class_name FROM teacher_classes tc WHERE tc.teacher_id = ? ORDER BY tc.class_name";
                                PreparedStatement stmt = conn.prepareStatement(sql);
                                stmt.setString(1, teacherId);
                                ResultSet rs = stmt.executeQuery();
                                
                                boolean hasClasses = false;
                                while (rs.next()) {
                                    hasClasses = true;
                        %>
                                    <span class="badge bg-success me-2 mb-2 fs-6">
                                        <i class="fas fa-graduation-cap me-1"></i><%= rs.getString("class_name") %>
                                    </span>
                        <%
                                }
                                
                                if (!hasClasses) {
                        %>
                                    <div class="alert alert-warning">
                                        <i class="fas fa-exclamation-triangle me-2"></i>
                                        You are not assigned to any classes yet. Please contact the administrator.
                                    </div>
                        <%
                                }
                                conn.close();
                            } catch (Exception e) {
                                e.printStackTrace();
                            }
                        %>
                    </div>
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
                        <h5 class="card-title">Manage Homework</h5>
                        <p class="card-text">Create and manage homework assignments for your classes</p>
                        <a href="manage_homework.jsp" class="btn btn-primary btn-custom">
                            <i class="fas fa-arrow-right me-2"></i>Manage Homework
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
                        <h5 class="card-title">Manage Fee</h5>
                        <p class="card-text">Update fee details and add payment receipts</p>
                        <a href="manage_fee.jsp" class="btn btn-success btn-custom">
                            <i class="fas fa-arrow-right me-2"></i>Manage Fee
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
                        <h5 class="card-title">Manage Attendance</h5>
                        <p class="card-text">Mark daily attendance for your classes</p>
                        <a href="manage_attendance.jsp" class="btn btn-info btn-custom">
                            <i class="fas fa-arrow-right me-2"></i>Manage Attendance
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
                        <h5 class="card-title">Manage Performance</h5>
                        <p class="card-text">Update student grades and performance records</p>
                        <a href="manage_performance.jsp" class="btn btn-warning btn-custom">
                            <i class="fas fa-arrow-right me-2"></i>Manage Performance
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
                        <h5 class="card-title">Manage Syllabus</h5>
                        <p class="card-text">Update subject syllabus and curriculum content</p>
                        <a href="manage_syllabus.jsp" class="btn btn-secondary btn-custom">
                            <i class="fas fa-arrow-right me-2"></i>Manage Syllabus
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
                        <h5 class="card-title">Manage Time Table</h5>
                        <p class="card-text">Create and manage class schedules</p>
                        <a href="manage_timetable.jsp" class="btn btn-danger btn-custom">
                            <i class="fas fa-arrow-right me-2"></i>Manage Time Table
                        </a>
                    </div>
                </div>
            </div>
        </div>

        <!-- Quick Stats -->
        <div class="row mt-5">
            <div class="col-12">
                <h4 class="text-center text-white mb-4">
                    <i class="fas fa-chart-bar me-2"></i>Management Overview
                </h4>
            </div>
        </div>

        <div class="row g-3">
            <div class="col-md-3">
                <div class="card dashboard-card text-center">
                    <div class="card-body">
                        <i class="fas fa-users fa-2x text-primary mb-2"></i>
                        <h6 class="card-title">Total Students</h6>
                        <p class="card-text">Manage student records</p>
                    </div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="card dashboard-card text-center">
                    <div class="card-body">
                        <i class="fas fa-book-open fa-2x text-success mb-2"></i>
                        <h6 class="card-title">Active Homework</h6>
                        <p class="card-text">Track assignments</p>
                    </div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="card dashboard-card text-center">
                    <div class="card-body">
                        <i class="fas fa-chart-pie fa-2x text-info mb-2"></i>
                        <h6 class="card-title">Attendance Rate</h6>
                        <p class="card-text">Monitor attendance</p>
                    </div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="card dashboard-card text-center">
                    <div class="card-body">
                        <i class="fas fa-star fa-2x text-warning mb-2"></i>
                        <h6 class="card-title">Performance</h6>
                        <p class="card-text">Track grades</p>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
