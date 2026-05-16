<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,java.util.*" %>
<%@ page session="true" %>
<%
    if (session.getAttribute("teacherId") == null) {
        response.sendRedirect("teacher_login.jsp");
        return;
    }
    String selectedClass = request.getParameter("class");
    if (selectedClass == null) selectedClass = "";

    // Fetch classes assigned to this teacher
    List<String> classes = new ArrayList<>();
    try {
        Connection conn = util.DBConnection.getConnection();
        String teacherId = session.getAttribute("teacherId").toString();
        PreparedStatement ps = conn.prepareStatement("SELECT class_name FROM teacher_classes WHERE teacher_id = ? ORDER BY class_name");
        ps.setString(1, teacherId);
        ResultSet rs = ps.executeQuery();
        while (rs.next()) {
            classes.add(rs.getString("class_name"));
        }
        conn.close();
    } catch (Exception e) {
        out.println("<div class='alert alert-danger'>Error: " + e.getMessage() + "</div>");
    }

    // Fetch homework for selected class
    List<Map<String, Object>> homeworkList = new ArrayList<>();
    if (!selectedClass.isEmpty()) {
        try {
            Connection conn = util.DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement("SELECT * FROM homework WHERE class=? ORDER BY due_date DESC");
            ps.setString(1, selectedClass);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Map<String, Object> hw = new HashMap<>();
                hw.put("id", rs.getInt("id"));
                hw.put("subject", rs.getString("subject"));
                hw.put("description", rs.getString("description"));
                hw.put("due_date", rs.getDate("due_date"));
                homeworkList.add(hw);
            }
            conn.close();
        } catch (Exception e) {
            out.println("<div class='alert alert-danger'>Error: " + e.getMessage() + "</div>");
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Homework - School Management System</title>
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
                        <i class="fas fa-book me-2"></i>
                        Manage Homework
                    </h3>
                    <p class="mb-0">
                        <i class="fas fa-chalkboard-teacher me-2"></i><%= session.getAttribute("teacherName") %> | 
                        <i class="fas fa-envelope me-2"></i><%= session.getAttribute("teacherEmail") %>
                    </p>
                </div>
                <div class="col-md-2 text-end">
                    <a href="teacher_dashboard.jsp" class="btn btn-outline-light btn-sm">
                        <i class="fas fa-arrow-left me-1"></i>Back to Dashboard
                    </a>
                </div>
            </div>
        </div>

        <!-- Class Selection -->
        <div class="form-container">
            <form method="get" class="row g-3">
                <div class="col-md-8">
                    <label for="class" class="form-label">
                        <i class="fas fa-graduation-cap me-2"></i>Select Class
                    </label>
                    <select name="class" id="class" class="form-select" onchange="this.form.submit()">
                        <option value="">-- Select a class to manage homework --</option>
                        <% for (String c : classes) { %>
                            <option value="<%= c %>" <%= c.equals(selectedClass) ? "selected" : "" %>><%= c %></option>
                        <% } %>
                    </select>
                </div>
                <div class="col-md-4 d-flex align-items-end">
                    <button type="submit" class="btn btn-primary btn-custom">
                        <i class="fas fa-search me-2"></i>View Homework
                    </button>
                </div>
            </form>
        </div>

        <% if (!selectedClass.isEmpty()) { %>
            <!-- Add Homework Form -->
            <div class="form-container">
                <h5 class="mb-3">
                    <i class="fas fa-plus-circle me-2"></i>Add New Homework
                </h5>
                <form action="AddHomeworkServlet" method="post" class="row g-3">
                    <input type="hidden" name="class" value="<%= selectedClass %>">
                    <div class="col-md-3">
                        <label for="subject" class="form-label">
                            <i class="fas fa-book me-2"></i>Subject
                        </label>
                        <input type="text" class="form-control" id="subject" name="subject" required>
                    </div>
                    <div class="col-md-6">
                        <label for="description" class="form-label">
                            <i class="fas fa-file-text me-2"></i>Description
                        </label>
                        <input type="text" class="form-control" id="description" name="description" required>
                    </div>
                    <div class="col-md-3">
                        <label for="due_date" class="form-label">
                            <i class="fas fa-calendar me-2"></i>Due Date
                        </label>
                        <input type="date" class="form-control" id="due_date" name="due_date" required>
                    </div>
                    <div class="col-12">
                        <button type="submit" class="btn btn-success btn-custom">
                            <i class="fas fa-plus me-2"></i>Add Homework
                        </button>
                    </div>
                </form>
            </div>

            <!-- Homework List -->
            <div class="table-container">
                <h5 class="mb-3">
                    <i class="fas fa-list me-2"></i>Homework List for <%= selectedClass %>
                </h5>
                
                <% if (homeworkList.isEmpty()) { %>
                    <div class="text-center py-5">
                        <i class="fas fa-book fa-3x text-muted mb-3"></i>
                        <h5>No homework found</h5>
                        <p class="text-muted">No homework assignments have been created for this class yet.</p>
                    </div>
                <% } else { %>
                    <div class="table-responsive">
                        <table class="table table-hover">
                            <thead class="table-dark">
                                <tr>
                                    <th><i class="fas fa-book me-2"></i>Subject</th>
                                    <th><i class="fas fa-file-text me-2"></i>Description</th>
                                    <th><i class="fas fa-calendar me-2"></i>Due Date</th>
                                    <th><i class="fas fa-cogs me-2"></i>Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for (Map<String, Object> hw : homeworkList) { %>
                                    <tr>
                                        <td>
                                            <span class="badge bg-primary"><%= hw.get("subject") %></span>
                                        </td>
                                        <td><%= hw.get("description") %></td>
                                        <td>
                                            <span class="badge bg-info"><%= hw.get("due_date") %></span>
                                        </td>
                                        <td>
                                            <form action="DeleteHomeworkServlet" method="post" class="d-inline">
                                                <input type="hidden" name="id" value="<%= hw.get("id") %>">
                                                <input type="hidden" name="class" value="<%= selectedClass %>">
                                                <button type="submit" class="btn btn-danger btn-sm" 
                                                        onclick="return confirm('Are you sure you want to delete this homework?')">
                                                    <i class="fas fa-trash me-1"></i>Delete
                                                </button>
                                            </form>
                                        </td>
                                    </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                <% } %>
            </div>
        <% } else { %>
            <div class="table-container">
                <div class="text-center py-5">
                    <i class="fas fa-graduation-cap fa-3x text-muted mb-3"></i>
                    <h5>Select a Class</h5>
                    <p class="text-muted">Please select a class from the dropdown above to manage homework.</p>
                </div>
            </div>
        <% } %>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>