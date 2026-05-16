<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,java.util.*" %>
<%@ page session="true" %>
<%
    if (session.getAttribute("studentId") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    Integer studentId = (Integer) session.getAttribute("studentId");

    // Fetch test results
    List<Map<String, Object>> results = new ArrayList<>();
    try {
        Connection conn = util.DBConnection.getConnection();
        PreparedStatement ps = conn.prepareStatement(
            "SELECT p.test_name, p.subject, p.marks_obtained, p.total_marks, tr.remark " +
            "FROM performance p " +
            "LEFT JOIN teacher_remarks tr ON p.student_id = tr.student_id AND p.test_name = tr.test_name AND p.subject = tr.subject " +
            "WHERE p.student_id=? ORDER BY p.test_name, p.subject");
        ps.setInt(1, studentId);
        ResultSet rs = ps.executeQuery();
        while (rs.next()) {
            Map<String, Object> row = new HashMap<>();
            row.put("test_name", rs.getString("test_name"));
            row.put("subject", rs.getString("subject"));
            row.put("marks_obtained", rs.getDouble("marks_obtained"));
            row.put("total_marks", rs.getDouble("total_marks"));
            row.put("remark", rs.getString("remark"));
            results.add(row);
        }
        conn.close();
    } catch (Exception e) {
        out.println("<div class='alert alert-danger'>Error: " + e.getMessage() + "</div>");
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Performance - School Management System</title>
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
                        <i class="fas fa-chart-line me-2"></i>
                        Academic Performance
                    </h3>
                    <p class="mb-0">
                        <i class="fas fa-user-graduate me-2"></i><%= session.getAttribute("name") %> | 
                        <i class="fas fa-graduation-cap me-2"></i>Class: <%= session.getAttribute("className") %>
                    </p>
                </div>
                <div class="col-md-2 text-end">
                    <a href="dashboard.jsp" class="btn btn-outline-light btn-sm">
                        <i class="fas fa-arrow-left me-1"></i>Back to Dashboard
                    </a>
                </div>
            </div>
        </div>

        <!-- Performance Overview -->
        <div class="table-container">
            <h4 class="mb-4">
                <i class="fas fa-chart-bar me-2"></i>Performance Overview
            </h4>
            

            
            <% if (results.isEmpty()) { %>
                <div class="text-center py-5">
                    <i class="fas fa-chart-line fa-3x text-muted mb-3"></i>
                    <h5>No performance records found</h5>
                    <p class="text-muted">Your test results will appear here once they are updated by your teachers.</p>
                </div>
            <% } else { %>
                <div class="table-responsive">
                    <table class="table table-hover">
                        <thead class="table-dark">
                            <tr>
                                <th><i class="fas fa-file-alt me-2"></i>Test Name</th>
                                <th><i class="fas fa-book me-2"></i>Subject</th>
                                <th><i class="fas fa-star me-2"></i>Marks Obtained</th>
                                <th><i class="fas fa-trophy me-2"></i>Total Marks</th>
                                <th><i class="fas fa-percentage me-2"></i>Percentage</th>
                                <th><i class="fas fa-comment me-2"></i>Teacher's Remark</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Map<String, Object> row : results) { 
                                double marks = (Double)row.get("marks_obtained");
                                double total = (Double)row.get("total_marks");
                                double percent = total > 0 ? (marks * 100.0 / total) : 0;
                                String gradeClass = percent >= 90 ? "success" : 
                                                  percent >= 80 ? "info" : 
                                                  percent >= 70 ? "warning" : "danger";
                            %>
                                <tr>
                                    <td>
                                        <strong><%= row.get("test_name") %></strong>
                                    </td>
                                    <td>
                                        <span class="badge bg-primary"><%= row.get("subject") %></span>
                                    </td>
                                    <td>
                                        <span class="badge bg-secondary"><%= marks %></span>
                                    </td>
                                    <td>
                                        <span class="badge bg-dark"><%= total %></span>
                                    </td>
                                    <td>
                                        <span class="badge bg-<%= gradeClass %>">
                                            <%= String.format("%.2f", percent) %>%
                                        </span>
                                    </td>
                                    <td>
                                        <% if (row.get("remark") != null && !row.get("remark").toString().trim().isEmpty()) { %>
                                            <span class="text-muted">
                                                <i class="fas fa-quote-left me-1"></i>
                                                <%= row.get("remark") %>
                                            </span>
                                        <% } else { %>
                                            <span class="text-muted">No remark</span>
                                        <% } %>
                                    </td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>

                <!-- Performance Summary -->
                <div class="row mt-4">
                    <div class="col-md-3">
                        <div class="card dashboard-card text-center">
                            <div class="card-body">
                                <i class="fas fa-trophy fa-2x text-warning mb-2"></i>
                                <h6 class="card-title">Total Tests</h6>
                                <p class="card-text">
                                    <% 
                                        long totalTests = results.stream().map(r -> r.get("test_name")).distinct().count();
                                    %>
                                    <strong><%= totalTests %></strong>
                                </p>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="card dashboard-card text-center">
                            <div class="card-body">
                                <i class="fas fa-book fa-2x text-primary mb-2"></i>
                                <h6 class="card-title">Subjects</h6>
                                <p class="card-text">
                                    <% 
                                        long totalSubjects = results.stream().map(r -> r.get("subject")).distinct().count();
                                    %>
                                    <strong><%= totalSubjects %></strong>
                                </p>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="card dashboard-card text-center">
                            <div class="card-body">
                                <i class="fas fa-star fa-2x text-success mb-2"></i>
                                <h6 class="card-title">Average Score</h6>
                                <p class="card-text">
                                    <% 
                                        double avgScore = results.stream()
                                            .mapToDouble(r -> (Double)r.get("marks_obtained"))
                                            .average().orElse(0.0);
                                    %>
                                    <strong><%= String.format("%.1f", avgScore) %></strong>
                                </p>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="card dashboard-card text-center">
                            <div class="card-body">
                                <i class="fas fa-percentage fa-2x text-info mb-2"></i>
                                <h6 class="card-title">Average %</h6>
                                <p class="card-text">
                                    <% 
                                        double avgPercent = results.stream()
                                            .mapToDouble(r -> {
                                                double marks = (Double)r.get("marks_obtained");
                                                double total = (Double)r.get("total_marks");
                                                return total > 0 ? (marks * 100.0 / total) : 0;
                                            })
                                            .average().orElse(0.0);
                                    %>
                                    <strong><%= String.format("%.1f", avgPercent) %>%</strong>
                                </p>
                            </div>
                        </div>
                    </div>
                </div>
            <% } %>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>