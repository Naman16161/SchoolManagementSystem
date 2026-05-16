<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,java.util.*" %>
<%@ page session="true" %>
<%
    if (session.getAttribute("studentId") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    String className = (String) session.getAttribute("className");
    String selectedSubject = request.getParameter("subject");

    // Fetch subjects for this class
    List<String> subjects = new ArrayList<>();
    try {
        Connection conn = util.DBConnection.getConnection();
        PreparedStatement ps = conn.prepareStatement(
            "SELECT DISTINCT subject FROM syllabus WHERE class=?");
        ps.setString(1, className);
        ResultSet rs = ps.executeQuery();
        while (rs.next()) {
            subjects.add(rs.getString("subject"));
        }
        conn.close();
    } catch (Exception e) {
        out.println("<div class='alert alert-danger'>Error: " + e.getMessage() + "</div>");
    }

    // Fetch syllabus for selected subject
    Map<String, String> ptSyllabus = new LinkedHashMap<>();
    if (selectedSubject != null && !selectedSubject.isEmpty()) {
        try {
            Connection conn = util.DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(
                "SELECT pt, syllabus_content FROM syllabus WHERE class=? AND subject=? ORDER BY pt");
            ps.setString(1, className);
            ps.setString(2, selectedSubject);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                ptSyllabus.put(rs.getString("pt"), rs.getString("syllabus_content"));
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
    <title>Syllabus - School Management System</title>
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
                        <i class="fas fa-file-alt me-2"></i>
                        Subject Syllabus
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

        <!-- Subject Selection -->
        <div class="form-container">
            <form method="get" class="row g-3">
                <div class="col-md-8">
                    <label for="subject" class="form-label">
                        <i class="fas fa-book me-2"></i>Select Subject
                    </label>
                    <select name="subject" id="subject" class="form-select" onchange="this.form.submit()">
                        <option value="">-- Select a subject to view syllabus --</option>
                        <% for (String subj : subjects) { %>
                            <option value="<%= subj %>" <%= subj.equals(selectedSubject) ? "selected" : "" %>><%= subj %></option>
                        <% } %>
                    </select>
                </div>
                <div class="col-md-4 d-flex align-items-end">
                    <button type="submit" class="btn btn-primary btn-custom">
                        <i class="fas fa-search me-2"></i>View Syllabus
                    </button>
                </div>
            </form>
        </div>

        <!-- Syllabus Content -->
        <% if (selectedSubject != null && !selectedSubject.isEmpty()) { %>
            <div class="table-container">
                <h4 class="mb-4">
                    <i class="fas fa-book-open me-2"></i>
                    <%= selectedSubject %> Syllabus
                </h4>
                
                <div class="row">
                    <% for (String pt : Arrays.asList("PT1", "PT2", "PT3", "PT4")) { %>
                        <div class="col-md-6 mb-4">
                            <div class="card dashboard-card h-100">
                                <div class="card-header bg-primary text-white">
                                    <h5 class="card-title mb-0">
                                        <i class="fas fa-file-text me-2"></i><%= pt %> Syllabus
                                    </h5>
                                </div>
                                <div class="card-body">
                                    <div class="syllabus-content">
                                        <% String content = ptSyllabus.getOrDefault(pt, "Not available"); %>
                                        <% if ("Not available".equals(content)) { %>
                                            <div class="text-center text-muted">
                                                <i class="fas fa-info-circle fa-2x mb-2"></i>
                                                <p>Syllabus content not yet available for <%= pt %></p>
                                            </div>
                                        <% } else { %>
                                            <div class="syllabus-text">
                                                <%= content.replace("\n", "<br>") %>
                                            </div>
                                        <% } %>
                                    </div>
                                </div>
                            </div>
                        </div>
                    <% } %>
                </div>
            </div>
        <% } else { %>
            <div class="table-container">
                <div class="text-center py-5">
                    <i class="fas fa-book fa-3x text-muted mb-3"></i>
                    <h5>Select a Subject</h5>
                    <p class="text-muted">Please select a subject from the dropdown above to view its syllabus.</p>
                </div>
            </div>
        <% } %>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>