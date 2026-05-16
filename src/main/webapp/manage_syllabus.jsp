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
    String selectedSubject = request.getParameter("subject");
    String selectedPT = request.getParameter("pt");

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

    // Fetch subjects for selected class
    List<String> subjects = new ArrayList<>();
    if (selectedClass != null && !selectedClass.isEmpty()) {
        try {
            Connection conn = util.DBConnection.getConnection();
            // Get existing subjects from syllabus table
            PreparedStatement ps = conn.prepareStatement("SELECT DISTINCT subject FROM syllabus WHERE class=? ORDER BY subject");
            ps.setString(1, selectedClass);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                subjects.add(rs.getString("subject"));
            }
            
            // Always add common subjects (remove duplicates)
            List<String> commonSubjects = Arrays.asList(
                "Mathematics", "Science", "English", "Hindi", "Social Studies", 
                "Computer Science", "Physical Education", "Art", "Music"
            );
            
            for (String subject : commonSubjects) {
                if (!subjects.contains(subject)) {
                    subjects.add(subject);
                }
            }
            
            // Sort the subjects list
            Collections.sort(subjects);
            
            conn.close();
        } catch (Exception e) {
            out.println("<div class='alert alert-danger'>Error: " + e.getMessage() + "</div>");
        }
    }

    // Fetch existing syllabus content
    String syllabusContent = "";
    if (selectedClass != null && !selectedClass.isEmpty() && selectedSubject != null && !selectedSubject.isEmpty() && selectedPT != null && !selectedPT.isEmpty()) {
        try {
            Connection conn = util.DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement("SELECT syllabus_content FROM syllabus WHERE class=? AND subject=? AND pt=?");
            ps.setString(1, selectedClass);
            ps.setString(2, selectedSubject);
            ps.setString(3, selectedPT);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                syllabusContent = rs.getString("syllabus_content");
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
    <title>Manage Syllabus - School Management System</title>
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
                        <i class="fas fa-file-alt me-2"></i>
                        Manage Syllabus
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

        <!-- Class, Subject, and PT Selection -->
        <div class="form-container">
            <form method="get" class="row g-3">
                <div class="col-md-3">
                    <label for="class" class="form-label">
                        <i class="fas fa-graduation-cap me-2"></i>Select Class
                    </label>
                    <select name="class" id="class" class="form-select" onchange="this.form.submit()">
                        <option value="">-- Select a class --</option>
                        <% for (String c : classes) { %>
                            <option value="<%= c %>" <%= c.equals(selectedClass) ? "selected" : "" %>><%= c %></option>
                        <% } %>
                    </select>
                </div>
                <div class="col-md-3">
                    <label for="subject" class="form-label">
                        <i class="fas fa-book me-2"></i>Select Subject
                    </label>
                    <select name="subject" id="subject" class="form-select" onchange="this.form.submit()">
                        <option value="">-- Select a subject --</option>
                        <% for (String s : subjects) { %>
                            <option value="<%= s %>" <%= s.equals(selectedSubject) ? "selected" : "" %>><%= s %></option>
                        <% } %>
                    </select>
                </div>
                <div class="col-md-3">
                    <label for="pt" class="form-label">
                        <i class="fas fa-file-text me-2"></i>Select PT
                    </label>
                    <select name="pt" id="pt" class="form-select" onchange="this.form.submit()">
                        <option value="">-- Select PT --</option>
                        <option value="PT1" <%= "PT1".equals(selectedPT) ? "selected" : "" %>>PT1</option>
                        <option value="PT2" <%= "PT2".equals(selectedPT) ? "selected" : "" %>>PT2</option>
                        <option value="PT3" <%= "PT3".equals(selectedPT) ? "selected" : "" %>>PT3</option>
                        <option value="PT4" <%= "PT4".equals(selectedPT) ? "selected" : "" %>>PT4</option>
                    </select>
                </div>
                <div class="col-md-3 d-flex align-items-end">
                    <button type="submit" class="btn btn-primary btn-custom">
                        <i class="fas fa-search me-2"></i>View Syllabus
                    </button>
                </div>
            </form>
        </div>

        <% if (selectedClass != null && !selectedClass.isEmpty() && selectedSubject != null && !selectedSubject.isEmpty() && selectedPT != null && !selectedPT.isEmpty()) { %>
            <!-- Syllabus Summary -->
            <div class="fee-summary-card">
                <div class="row text-center">
                    <div class="col-md-4">
                        <h6 class="text-white-50">Class</h6>
                        <div class="fee-amount"><%= selectedClass %></div>
                    </div>
                    <div class="col-md-4">
                        <h6 class="text-white-50">Subject</h6>
                        <div class="fee-amount"><%= selectedSubject %></div>
                    </div>
                    <div class="col-md-4">
                        <h6 class="text-white-50">Periodic Test</h6>
                        <div class="fee-amount"><%= selectedPT %></div>
                    </div>
                </div>
            </div>

            <!-- Update Syllabus Form -->
            <div class="form-container">
                <h5 class="mb-3">
                    <i class="fas fa-edit me-2"></i>Update Syllabus Content
                </h5>
                <form action="UpdateSyllabusServlet" method="post" class="row g-3">
                    <input type="hidden" name="class" value="<%= selectedClass %>">
                    <input type="hidden" name="subject" value="<%= selectedSubject %>">
                    <input type="hidden" name="pt" value="<%= selectedPT %>">
                    <div class="col-12">
                        <label for="syllabusContent" class="form-label">
                            <i class="fas fa-file-text me-2"></i>Syllabus Content
                        </label>
                        <textarea class="form-control" id="syllabusContent" name="syllabusContent" 
                                  rows="10" placeholder="Enter the syllabus content for <%= selectedPT %> of <%= selectedSubject %>..."><%= syllabusContent %></textarea>
                    </div>
                    <div class="col-12">
                        <button type="submit" class="btn btn-success btn-custom">
                            <i class="fas fa-save me-2"></i>Update Syllabus
                        </button>
                    </div>
                </form>
            </div>

            <!-- Syllabus Preview -->
            <div class="table-container">
                <h5 class="mb-3">
                    <i class="fas fa-eye me-2"></i>Current Syllabus Preview
                </h5>
                <div class="syllabus-content">
                    <% if (syllabusContent != null && !syllabusContent.trim().isEmpty()) { %>
                        <div class="syllabus-text">
                            <%= syllabusContent.replace("\n", "<br>") %>
                        </div>
                    <% } else { %>
                        <div class="text-center text-muted">
                            <i class="fas fa-info-circle fa-2x mb-2"></i>
                            <p>No syllabus content available for <%= selectedPT %> of <%= selectedSubject %>.</p>
                            <p>Please add content using the form above.</p>
                        </div>
                    <% } %>
                </div>
            </div>
        <% } else { %>
            <div class="table-container">
                <div class="text-center py-5">
                    <i class="fas fa-file-alt fa-3x text-muted mb-3"></i>
                    <h5>Select Class, Subject, and PT</h5>
                    <p class="text-muted">Please select a class, subject, and periodic test to manage syllabus.</p>
                </div>
            </div>
        <% } %>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>