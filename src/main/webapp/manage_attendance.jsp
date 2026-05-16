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
    String selectedDate = request.getParameter("date");
    if (selectedDate == null) {
        Calendar cal = Calendar.getInstance();
        selectedDate = String.format("%04d-%02d-%02d", cal.get(Calendar.YEAR), 
                                   cal.get(Calendar.MONTH) + 1, cal.get(Calendar.DAY_OF_MONTH));
    }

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

    // Fetch existing attendance for selected date and class
    Map<Integer, String> attendanceMap = new HashMap<>();
    if (selectedClass != null && !selectedClass.isEmpty() && selectedDate != null) {
        try {
            Connection conn = util.DBConnection.getConnection();
            // Join with students table to get attendance for students in the selected class
            PreparedStatement ps = conn.prepareStatement(
                "SELECT a.student_id, a.status FROM attendance a " +
                "JOIN students s ON a.student_id = s.id " +
                "WHERE s.class = ? AND a.date = ?");
            ps.setString(1, selectedClass);
            ps.setDate(2, java.sql.Date.valueOf(selectedDate));
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                attendanceMap.put(rs.getInt("student_id"), rs.getString("status"));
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
    <title>Manage Attendance - School Management System</title>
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
                        <i class="fas fa-calendar-check me-2"></i>
                        Manage Attendance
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

        <!-- Class and Date Selection -->
        <div class="form-container">
            <form method="get" class="row g-3">
                <div class="col-md-4">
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
                <div class="col-md-4">
                    <label for="date" class="form-label">
                        <i class="fas fa-calendar me-2"></i>Select Date
                    </label>
                    <input type="date" class="form-control" id="date" name="date" 
                           value="<%= selectedDate %>" onchange="this.form.submit()">
                </div>
                <div class="col-md-4 d-flex align-items-end">
                    <button type="submit" class="btn btn-primary btn-custom">
                        <i class="fas fa-search me-2"></i>View Attendance
                    </button>
                </div>
            </form>
        </div>

        <% if (selectedClass != null && !selectedClass.isEmpty() && !students.isEmpty()) { %>
            <!-- Attendance Form -->
            <div class="form-container">
                <h5 class="mb-3">
                    <i class="fas fa-users me-2"></i>Mark Attendance for <%= selectedClass %> - <%= selectedDate %>
                </h5>
                
                <form action="UpdateAttendanceServlet" method="post">
                    <input type="hidden" name="class" value="<%= selectedClass %>">
                    <input type="hidden" name="date" value="<%= selectedDate %>">
                    
                    <div class="table-responsive">
                        <table class="table table-hover">
                            <thead class="table-dark">
                                <tr>
                                    <th><i class="fas fa-hashtag me-2"></i>Roll No</th>
                                    <th><i class="fas fa-user me-2"></i>Student Name</th>
                                    <th><i class="fas fa-check-circle me-2"></i>Present</th>
                                    <th><i class="fas fa-times-circle me-2"></i>Absent</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for (Map<String, Object> stu : students) { 
                                    String currentStatus = attendanceMap.getOrDefault(stu.get("id"), "Present");
                                %>
                                    <tr>
                                        <td>
                                            <strong><%= stu.get("roll_no") %></strong>
                                        </td>
                                        <td><%= stu.get("name") %></td>
                                        <td>
                                            <div class="form-check">
                                                <input class="form-check-input" type="radio" 
                                                       name="attendance_<%= stu.get("id") %>" 
                                                       value="Present" id="present_<%= stu.get("id") %>"
                                                       <%= "Present".equals(currentStatus) ? "checked" : "" %>>
                                                <label class="form-check-label" for="present_<%= stu.get("id") %>">
                                                    <i class="fas fa-check text-success"></i>
                                                </label>
                                            </div>
                                        </td>
                                        <td>
                                            <div class="form-check">
                                                <input class="form-check-input" type="radio" 
                                                       name="attendance_<%= stu.get("id") %>" 
                                                       value="Absent" id="absent_<%= stu.get("id") %>"
                                                       <%= "Absent".equals(currentStatus) ? "checked" : "" %>>
                                                <label class="form-check-label" for="absent_<%= stu.get("id") %>">
                                                    <i class="fas fa-times text-danger"></i>
                                                </label>
                                            </div>
                                        </td>
                                    </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                    
                    <div class="text-center mt-4">
                        <button type="submit" class="btn btn-success btn-custom">
                            <i class="fas fa-save me-2"></i>Save Attendance
                        </button>
                    </div>
                </form>
            </div>

            <!-- Attendance Summary -->
            <div class="row mt-4">
                <div class="col-md-4">
                    <div class="card dashboard-card text-center">
                        <div class="card-body">
                            <i class="fas fa-users fa-2x text-primary mb-2"></i>
                            <h6 class="card-title">Total Students</h6>
                            <p class="card-text">
                                <strong><%= students.size() %></strong>
                            </p>
                        </div>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="card dashboard-card text-center">
                        <div class="card-body">
                            <i class="fas fa-check-circle fa-2x text-success mb-2"></i>
                            <h6 class="card-title">Present</h6>
                            <p class="card-text">
                                <% 
                                    long presentCount = attendanceMap.values().stream()
                                        .filter(s -> "Present".equals(s)).count();
                                %>
                                <strong><%= presentCount %></strong>
                            </p>
                        </div>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="card dashboard-card text-center">
                        <div class="card-body">
                            <i class="fas fa-times-circle fa-2x text-danger mb-2"></i>
                            <h6 class="card-title">Absent</h6>
                            <p class="card-text">
                                <% 
                                    long absentCount = attendanceMap.values().stream()
                                        .filter(s -> "Absent".equals(s)).count();
                                %>
                                <strong><%= absentCount %></strong>
                            </p>
                        </div>
                    </div>
                </div>
            </div>
        <% } else if (selectedClass != null && !selectedClass.isEmpty()) { %>
            <div class="table-container">
                <div class="text-center py-5">
                    <i class="fas fa-users fa-3x text-muted mb-3"></i>
                    <h5>No students found</h5>
                    <p class="text-muted">No students are registered in class <%= selectedClass %>.</p>
                </div>
            </div>
        <% } else { %>
            <div class="table-container">
                <div class="text-center py-5">
                    <i class="fas fa-graduation-cap fa-3x text-muted mb-3"></i>
                    <h5>Select a Class</h5>
                    <p class="text-muted">Please select a class from the dropdown above to manage attendance.</p>
                </div>
            </div>
        <% } %>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>