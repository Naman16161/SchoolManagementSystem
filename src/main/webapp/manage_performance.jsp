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
    String selectedStudentId = request.getParameter("studentId");
    String selectedTest = request.getParameter("test");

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

    // Fetch students for selected class
    List<Map<String, Object>> students = new ArrayList<>();
    if (selectedClass != null && !selectedClass.isEmpty()) {
        try {
            Connection conn = util.DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement("SELECT id, name, roll_no FROM students WHERE class=? ORDER BY name");
            ps.setString(1, selectedClass);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Map<String, Object> stu = new HashMap<>();
                stu.put("id", rs.getInt("id"));
                stu.put("name", rs.getString("name"));
                stu.put("roll_no", rs.getString("roll_no"));
                students.add(stu);
            }
            conn.close();
        } catch (Exception e) {
            out.println("<div class='alert alert-danger'>Error: " + e.getMessage() + "</div>");
        }
    }

    // Fetch tests for selected class
    List<String> tests = new ArrayList<>();
    if (selectedClass != null && !selectedClass.isEmpty()) {
        try {
            Connection conn = util.DBConnection.getConnection();
            // Get existing tests for students in the selected class
            PreparedStatement ps = conn.prepareStatement(
                "SELECT DISTINCT p.test_name FROM performance p " +
                "JOIN students s ON p.student_id = s.id " +
                "WHERE s.class = ? ORDER BY p.test_name");
            ps.setString(1, selectedClass);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                tests.add(rs.getString("test_name"));
            }
            
            // Always add PT test options (PT1, PT2, PT3, PT4)
            // Remove duplicates if they already exist
            if (!tests.contains("PT1")) tests.add("PT1");
            if (!tests.contains("PT2")) tests.add("PT2");
            if (!tests.contains("PT3")) tests.add("PT3");
            if (!tests.contains("PT4")) tests.add("PT4");
            
            // Sort the tests list to keep PT tests in order
            tests.sort((a, b) -> {
                if (a.startsWith("PT") && b.startsWith("PT")) {
                    return a.compareTo(b);
                } else if (a.startsWith("PT")) {
                    return -1;
                } else if (b.startsWith("PT")) {
                    return 1;
                } else {
                    return a.compareTo(b);
                }
            });
            
            conn.close();
        } catch (Exception e) {
            out.println("<div class='alert alert-danger'>Error: " + e.getMessage() + "</div>");
        }
    }

    // Fetch performance for selected student and test
    Map<String, Object> performance = new HashMap<>();
    String studentName = "";
    if (selectedStudentId != null && !selectedStudentId.isEmpty() && selectedTest != null && !selectedTest.isEmpty()) {
        try {
            Connection conn = util.DBConnection.getConnection();
            
            // Get student name
            PreparedStatement psName = conn.prepareStatement("SELECT name FROM students WHERE id=?");
            psName.setInt(1, Integer.parseInt(selectedStudentId));
            ResultSet rsName = psName.executeQuery();
            if (rsName.next()) {
                studentName = rsName.getString("name");
            }
            
            // Get performance
            PreparedStatement ps = conn.prepareStatement("SELECT * FROM performance WHERE student_id=? AND test_name=?");
            ps.setInt(1, Integer.parseInt(selectedStudentId));
            ps.setString(2, selectedTest);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                performance.put("marks_obtained", rs.getDouble("marks_obtained"));
                performance.put("total_marks", rs.getDouble("total_marks"));
                performance.put("subject", rs.getString("subject"));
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
    <title>Manage Performance - School Management System</title>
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
                        <i class="fas fa-chart-line me-2"></i>
                        Manage Student Performance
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

        <!-- Class, Student, and Test Selection -->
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
                    <label for="studentId" class="form-label">
                        <i class="fas fa-user-graduate me-2"></i>Select Student
                    </label>
                    <select name="studentId" id="studentId" class="form-select" onchange="this.form.submit()">
                        <option value="">-- Select a student --</option>
                        <% for (Map<String, Object> stu : students) { %>
                            <option value="<%= stu.get("id") %>" 
                                    <%= String.valueOf(stu.get("id")).equals(selectedStudentId) ? "selected" : "" %>>
                                <%= stu.get("name") %> (Roll: <%= stu.get("roll_no") %>)
                            </option>
                        <% } %>
                    </select>
                </div>
                <div class="col-md-3">
                    <label for="test" class="form-label">
                        <i class="fas fa-file-alt me-2"></i>Select Test
                    </label>
                    <select name="test" id="test" class="form-select" onchange="this.form.submit()">
                        <option value="">-- Select a test --</option>
                        <% for (String t : tests) { %>
                            <option value="<%= t %>" <%= t.equals(selectedTest) ? "selected" : "" %>><%= t %></option>
                        <% } %>
                        <option value="custom">-- Add Custom Test --</option>
                    </select>
                </div>
                <div class="col-md-3" id="customTestDiv" style="display: none;">
                    <label for="customTest" class="form-label">
                        <i class="fas fa-plus me-2"></i>Custom Test Name
                    </label>
                    <input type="text" class="form-control" id="customTest" name="customTest" 
                           placeholder="Enter test name">
                </div>
                <div class="col-md-3 d-flex align-items-end">
                    <button type="submit" class="btn btn-primary btn-custom">
                        <i class="fas fa-search me-2"></i>View Performance
                    </button>
                </div>
            </form>
        </div>

        <% if (selectedStudentId != null && !selectedStudentId.isEmpty() && selectedTest != null && !selectedTest.isEmpty()) { %>
            <!-- Performance Summary -->
            <div class="fee-summary-card">
                <div class="row text-center">
                    <div class="col-md-3">
                        <h6 class="text-white-50">Student</h6>
                        <div class="fee-amount"><%= studentName %></div>
                    </div>
                    <div class="col-md-3">
                        <h6 class="text-white-50">Test</h6>
                        <div class="fee-amount"><%= selectedTest %></div>
                    </div>
                    <div class="col-md-3">
                        <h6 class="text-white-50">Marks Obtained</h6>
                        <div class="fee-amount">
                            <%= performance.get("marks_obtained") != null ? performance.get("marks_obtained") : "0" %>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <h6 class="text-white-50">Total Marks</h6>
                        <div class="fee-amount">
                            <%= performance.get("total_marks") != null ? performance.get("total_marks") : "0" %>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Update Performance Form -->
            <div class="form-container">
                <h5 class="mb-3">
                    <i class="fas fa-edit me-2"></i>Update Performance
                </h5>
                <form action="UpdatePerformanceServlet" method="post" class="row g-3">
                    <input type="hidden" name="studentId" value="<%= selectedStudentId %>">
                    <input type="hidden" name="testName" value="<%= selectedTest %>">
                    <div class="col-md-3">
                        <label for="subject" class="form-label">
                            <i class="fas fa-book me-2"></i>Subject
                        </label>
                        <input type="text" class="form-control" id="subject" name="subject" 
                               value="<%= performance.get("subject") != null ? performance.get("subject") : "" %>" required>
                    </div>
                    <div class="col-md-3">
                        <label for="marksObtained" class="form-label">
                            <i class="fas fa-star me-2"></i>Marks Obtained
                        </label>
                        <input type="number" step="0.01" class="form-control" id="marksObtained" name="marksObtained" 
                               value="<%= performance.get("marks_obtained") != null ? performance.get("marks_obtained") : "0" %>" required>
                    </div>
                    <div class="col-md-3">
                        <label for="totalMarks" class="form-label">
                            <i class="fas fa-trophy me-2"></i>Total Marks
                        </label>
                        <input type="number" step="0.01" class="form-control" id="totalMarks" name="totalMarks" 
                               value="<%= performance.get("total_marks") != null ? performance.get("total_marks") : "0" %>" required>
                    </div>
                    <div class="col-md-3">
                        <label for="remark" class="form-label">
                            <i class="fas fa-comment me-2"></i>Teacher's Remark
                        </label>
                        <input type="text" class="form-control" id="remark" name="remark" 
                               placeholder="Enter your remark">
                    </div>
                    <div class="col-12">
                        <button type="submit" class="btn btn-success btn-custom">
                            <i class="fas fa-save me-2"></i>Update Performance
                        </button>
                    </div>
                </form>
            </div>

            <!-- Performance Analysis -->
            <div class="row mt-4">
                <div class="col-md-4">
                    <div class="card dashboard-card text-center">
                        <div class="card-body">
                            <i class="fas fa-percentage fa-2x text-primary mb-2"></i>
                            <h6 class="card-title">Percentage</h6>
                            <p class="card-text">
                                <% 
                                    double marks = performance.get("marks_obtained") != null ? (Double)performance.get("marks_obtained") : 0;
                                    double total = performance.get("total_marks") != null ? (Double)performance.get("total_marks") : 0;
                                    double percent = total > 0 ? (marks * 100.0 / total) : 0;
                                %>
                                <strong><%= String.format("%.1f", percent) %>%</strong>
                            </p>
                        </div>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="card dashboard-card text-center">
                        <div class="card-body">
                            <i class="fas fa-star fa-2x text-warning mb-2"></i>
                            <h6 class="card-title">Grade</h6>
                            <p class="card-text">
                                <% 
                                    String grade = percent >= 90 ? "A+" : 
                                                  percent >= 80 ? "A" : 
                                                  percent >= 70 ? "B" : 
                                                  percent >= 60 ? "C" : 
                                                  percent >= 50 ? "D" : "F";
                                %>
                                <strong><%= grade %></strong>
                            </p>
                        </div>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="card dashboard-card text-center">
                        <div class="card-body">
                            <i class="fas fa-chart-line fa-2x text-info mb-2"></i>
                            <h6 class="card-title">Status</h6>
                            <p class="card-text">
                                <% 
                                    String status = percent >= 50 ? "Pass" : "Fail";
                                    String statusClass = percent >= 50 ? "text-success" : "text-danger";
                                %>
                                <strong class="<%= statusClass %>"><%= status %></strong>
                            </p>
                        </div>
                    </div>
                </div>
            </div>
        <% } else { %>
            <div class="table-container">
                <div class="text-center py-5">
                    <i class="fas fa-chart-line fa-3x text-muted mb-3"></i>
                    <h5>Select Student and Test</h5>
                    <p class="text-muted">Please select a class, student, and test to manage performance.</p>
                </div>
            </div>
        <% } %>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Show/hide custom test input based on selection
        document.getElementById('test').addEventListener('change', function() {
            const customDiv = document.getElementById('customTestDiv');
            if (this.value === 'custom') {
                customDiv.style.display = 'block';
                document.getElementById('customTest').focus();
            } else {
                customDiv.style.display = 'none';
            }
        });
        
        // Handle form submission for custom test
        document.querySelector('form').addEventListener('submit', function(e) {
            const testSelect = document.getElementById('test');
            const customTest = document.getElementById('customTest');
            
            if (testSelect.value === 'custom' && customTest.value.trim() === '') {
                e.preventDefault();
                alert('Please enter a custom test name');
                customTest.focus();
                return false;
            }
            
            if (testSelect.value === 'custom') {
                testSelect.value = customTest.value.trim();
            }
        });
    </script>
</body>
</html>


