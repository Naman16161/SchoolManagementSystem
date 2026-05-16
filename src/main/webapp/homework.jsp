<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
    <%
    if (session.getAttribute("studentId") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<%@ page import="java.sql.*,java.util.*" %>
<%@ page session="true" %>
<%
    Integer studentId = (Integer) session.getAttribute("studentId");
    String className = (String) session.getAttribute("className");
    String selectedSubject = request.getParameter("subject");
    String view = request.getParameter("view");
    if (view == null) view = "today";

    List<String> subjects = new ArrayList<>();
    List<Map<String, Object>> homeworkList = new ArrayList<>();

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection conn = util.DBConnection.getConnection();

        // Get all subjects for filter
        PreparedStatement psSub = conn.prepareStatement("SELECT DISTINCT subject FROM homework WHERE class=?");
        psSub.setString(1, className);
        ResultSet rsSub = psSub.executeQuery();
        while (rsSub.next()) {
            subjects.add(rsSub.getString("subject"));
        }

        // Build query for homework
        String sql = "SELECT h.*, IFNULL(hc.completed, 0) AS completed FROM homework h " +
                     "LEFT JOIN homework_completion hc ON h.id=hc.homework_id AND hc.student_id=? " +
                     "WHERE h.class=? ";
        if (selectedSubject != null && !selectedSubject.isEmpty()) {
            sql += "AND h.subject=? ";
        }
        if ("today".equals(view)) {
            sql += "AND h.due_date=CURDATE() ";
        } else {
            sql += "AND h.due_date BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 6 DAY) ";
        }
        sql += "ORDER BY h.due_date ASC";
        PreparedStatement ps = conn.prepareStatement(sql);
        ps.setInt(1, studentId);
        ps.setString(2, className);
        int paramIndex = 3;
        if (selectedSubject != null && !selectedSubject.isEmpty()) {
            ps.setString(paramIndex++, selectedSubject);
        }
        ResultSet rs = ps.executeQuery();
        while (rs.next()) {
            Map<String, Object> hw = new HashMap<>();
            hw.put("id", rs.getInt("id"));
            hw.put("subject", rs.getString("subject"));
            hw.put("description", rs.getString("description"));
            hw.put("due_date", rs.getDate("due_date"));
            hw.put("completed", rs.getBoolean("completed"));
            homeworkList.add(hw);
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
    <title>Homework - School Management System</title>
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
                        <i class="fas fa-book me-2"></i>
                        Homework Management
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

        <!-- Filters -->
        <div class="form-container">
            <form method="get" class="row g-3">
                <div class="col-md-4">
                    <label for="view" class="form-label">
                        <i class="fas fa-calendar me-2"></i>View
                    </label>
                    <select name="view" id="view" class="form-select" onchange="this.form.submit()">
                        <option value="today" <%= "today".equals(view) ? "selected" : "" %>>Today's Homework</option>
                        <option value="week" <%= "week".equals(view) ? "selected" : "" %>>This Week</option>
                    </select>
                </div>
                <div class="col-md-4">
                    <label for="subject" class="form-label">
                        <i class="fas fa-book me-2"></i>Subject
                    </label>
                    <select name="subject" id="subject" class="form-select" onchange="this.form.submit()">
                        <option value="">All Subjects</option>
                        <% for (String subj : subjects) { %>
                            <option value="<%= subj %>" <%= subj.equals(selectedSubject) ? "selected" : "" %>><%= subj %></option>
                        <% } %>
                    </select>
                </div>
                <div class="col-md-4 d-flex align-items-end">
                    <button type="submit" class="btn btn-primary btn-custom">
                        <i class="fas fa-filter me-2"></i>Apply Filters
                    </button>
                </div>
            </form>
        </div>

        <!-- Homework List -->
        <div class="table-container">
            <h4 class="mb-4">
                <i class="fas fa-list me-2"></i>Homework Assignments
            </h4>
            
            <% if (homeworkList.isEmpty()) { %>
                <div class="text-center py-5">
                    <i class="fas fa-check-circle fa-3x text-success mb-3"></i>
                    <h5>No homework found!</h5>
                    <p class="text-muted">You're all caught up with your assignments.</p>
                </div>
            <% } else { %>
                <div class="row g-4">
                    <% for (Map<String, Object> hw : homeworkList) { %>
                        <div class="col-md-6 col-lg-4">
                            <div class="card dashboard-card h-100">
                                <div class="card-body">
                                    <div class="d-flex justify-content-between align-items-start mb-3">
                                        <h6 class="card-title text-primary">
                                            <i class="fas fa-book me-2"></i><%= hw.get("subject") %>
                                        </h6>
                                        <% if ((Boolean)hw.get("completed")) { %>
                                            <span class="badge bg-success">
                                                <i class="fas fa-check me-1"></i>Completed
                                            </span>
                                        <% } else { %>
                                            <span class="badge bg-warning">
                                                <i class="fas fa-clock me-1"></i>Pending
                                            </span>
                                        <% } %>
                                    </div>
                                    
                                    <p class="card-text"><%= hw.get("description") %></p>
                                    
                                    <div class="d-flex justify-content-between align-items-center">
                                        <small class="text-muted">
                                            <i class="fas fa-calendar me-1"></i>
                                            Due: <%= hw.get("due_date") %>
                                        </small>
                                        
                                        <% if (!(Boolean)hw.get("completed")) { %>
                                            <form action="MarkHomeworkServlet" method="post" class="d-inline">
                                                <input type="hidden" name="homeworkId" value="<%= hw.get("id") %>">
                                                <button type="submit" class="btn btn-danger btn-sm">
                                                    <i class="fas fa-check me-1"></i>Mark as Read
                                                </button>
                                            </form>
                                        <% } else { %>
                                            <span class="badge bg-success">
                                                <i class="fas fa-check me-1"></i>Marked as Read
                                            </span>
                                        <% } %>
                                    </div>
                                </div>
                            </div>
                        </div>
                    <% } %>
                </div>
            <% } %>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>