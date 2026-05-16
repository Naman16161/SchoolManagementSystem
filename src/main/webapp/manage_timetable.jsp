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
    String selectedDay = request.getParameter("day");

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

    // Days of the week
    String[] days = {"Monday", "Tuesday", "Wednesday", "Thursday", "Friday"};

    // Fetch timetable for selected class and day
    List<Map<String, Object>> timetable = new ArrayList<>();
    if (selectedClass != null && !selectedClass.isEmpty() && selectedDay != null && !selectedDay.isEmpty()) {
        try {
            Connection conn = util.DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(
                "SELECT * FROM timetable WHERE class=? AND day=? ORDER BY period, start_time");
            ps.setString(1, selectedClass);
            ps.setString(2, selectedDay);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Map<String, Object> period = new HashMap<>();
                period.put("id", rs.getInt("id"));
                period.put("period", rs.getInt("period"));
                period.put("start_time", rs.getTime("start_time"));
                period.put("end_time", rs.getTime("end_time"));
                period.put("subject", rs.getString("subject"));
                period.put("is_break", rs.getBoolean("is_break"));
                period.put("break_type", rs.getString("break_type"));
                timetable.add(period);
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
    <title>Manage Time Table - School Management System</title>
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
                        <i class="fas fa-clock me-2"></i>
                        Manage Time Table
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

        <!-- Class and Day Selection -->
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
                    <label for="day" class="form-label">
                        <i class="fas fa-calendar-day me-2"></i>Select Day
                    </label>
                    <select name="day" id="day" class="form-select" onchange="this.form.submit()">
                        <option value="">-- Select a day --</option>
                        <% for (String d : days) { %>
                            <option value="<%= d %>" <%= d.equals(selectedDay) ? "selected" : "" %>><%= d %></option>
                        <% } %>
                    </select>
                </div>
                <div class="col-md-4 d-flex align-items-end">
                    <button type="submit" class="btn btn-primary btn-custom">
                        <i class="fas fa-search me-2"></i>View Time Table
                    </button>
                </div>
            </form>
        </div>

        <% if (selectedClass != null && !selectedClass.isEmpty() && selectedDay != null && !selectedDay.isEmpty()) { %>
            <!-- Time Table Summary -->
            <div class="fee-summary-card">
                <div class="row text-center">
                    <div class="col-md-6">
                        <h6 class="text-white-50">Class</h6>
                        <div class="fee-amount"><%= selectedClass %></div>
                    </div>
                    <div class="col-md-6">
                        <h6 class="text-white-50">Day</h6>
                        <div class="fee-amount"><%= selectedDay %></div>
                    </div>
                </div>
            </div>

            <!-- Add New Period Form -->
            <div class="form-container">
                <h5 class="mb-3">
                    <i class="fas fa-plus-circle me-2"></i>Add New Period
                </h5>
                <form action="AddTimetableServlet" method="post" class="row g-3">
                    <input type="hidden" name="class" value="<%= selectedClass %>">
                    <input type="hidden" name="day" value="<%= selectedDay %>">
                    <div class="col-md-2">
                        <label for="period" class="form-label">
                            <i class="fas fa-hashtag me-2"></i>Period
                        </label>
                        <input type="number" class="form-control" id="period" name="period" required>
                    </div>
                    <div class="col-md-2">
                        <label for="startTime" class="form-label">
                            <i class="fas fa-clock me-2"></i>Start Time
                        </label>
                        <input type="time" class="form-control" id="startTime" name="startTime" required>
                    </div>
                    <div class="col-md-2">
                        <label for="endTime" class="form-label">
                            <i class="fas fa-clock me-2"></i>End Time
                        </label>
                        <input type="time" class="form-control" id="endTime" name="endTime" required>
                    </div>
                    <div class="col-md-3">
                        <label for="subject" class="form-label">
                            <i class="fas fa-book me-2"></i>Subject
                        </label>
                        <input type="text" class="form-control" id="subject" name="subject" 
                               placeholder="Enter subject name">
                    </div>
                    <div class="col-md-3">
                        <label for="isBreak" class="form-label">
                            <i class="fas fa-question-circle me-2"></i>Is Break?
                        </label>
                        <select class="form-select" id="isBreak" name="isBreak" onchange="toggleBreakType()">
                            <option value="false">No (Subject Period)</option>
                            <option value="true">Yes (Break Period)</option>
                        </select>
                    </div>
                    <div class="col-md-3" id="breakTypeDiv" style="display: none;">
                        <label for="breakType" class="form-label">
                            <i class="fas fa-utensils me-2"></i>Break Type
                        </label>
                        <select class="form-select" id="breakType" name="breakType">
                            <option value="Fruits">Fruits Break</option>
                            <option value="Lunch">Lunch Break</option>
                        </select>
                    </div>
                    <div class="col-12">
                        <button type="submit" class="btn btn-success btn-custom">
                            <i class="fas fa-plus me-2"></i>Add Period
                        </button>
                    </div>
                </form>
            </div>

            <!-- Time Table List -->
            <div class="table-container">
                <h5 class="mb-3">
                    <i class="fas fa-list me-2"></i>Time Table for <%= selectedDay %>
                </h5>
                
                <% if (timetable.isEmpty()) { %>
                    <div class="text-center py-5">
                        <i class="fas fa-clock fa-3x text-muted mb-3"></i>
                        <h5>No periods found</h5>
                        <p class="text-muted">No timetable periods have been created for <%= selectedDay %> yet.</p>
                    </div>
                <% } else { %>
                    <div class="table-responsive">
                        <table class="table table-hover">
                            <thead class="table-dark">
                                <tr>
                                    <th><i class="fas fa-hashtag me-2"></i>Period</th>
                                    <th><i class="fas fa-clock me-2"></i>Time</th>
                                    <th><i class="fas fa-book me-2"></i>Subject / Break</th>
                                    <th><i class="fas fa-cogs me-2"></i>Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for (Map<String, Object> period : timetable) { %>
                                    <tr>
                                        <td>
                                            <span class="badge bg-secondary">Period <%= period.get("period") %></span>
                                        </td>
                                        <td>
                                            <small class="text-muted">
                                                <%= period.get("start_time") %> - <%= period.get("end_time") %>
                                            </small>
                                        </td>
                                        <% if ((Boolean) period.get("is_break")) { %>
                                            <td>
                                                <span class="badge <%= "Fruits".equals(period.get("break_type")) ? "break-fruits" : "break-lunch" %>">
                                                    <i class="fas <%= "Fruits".equals(period.get("break_type")) ? "fa-apple-alt" : "fa-utensils" %> me-1"></i>
                                                    <%= period.get("break_type") %> Break
                                                </span>
                                            </td>
                                        <% } else { %>
                                            <td>
                                                <span class="badge bg-primary">
                                                    <i class="fas fa-book me-1"></i><%= period.get("subject") %>
                                                </span>
                                            </td>
                                        <% } %>
                                        <td>
                                            <form action="DeleteTimetableServlet" method="post" class="d-inline">
                                                <input type="hidden" name="id" value="<%= period.get("id") %>">
                                                <input type="hidden" name="class" value="<%= selectedClass %>">
                                                <input type="hidden" name="day" value="<%= selectedDay %>">
                                                <button type="submit" class="btn btn-danger btn-sm" 
                                                        onclick="return confirm('Are you sure you want to delete this period?')">
                                                    <i class="fas fa-trash me-1"></i>Delete
                                                </button>
                                            </form>
                                        </td>
                                    </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>

                    <!-- Time Table Summary -->
                    <div class="row mt-4">
                        <div class="col-md-3">
                            <div class="card dashboard-card text-center">
                                <div class="card-body">
                                    <i class="fas fa-clock fa-2x text-primary mb-2"></i>
                                    <h6 class="card-title">Total Periods</h6>
                                    <p class="card-text">
                                        <strong><%= timetable.size() %></strong>
                                    </p>
                                </div>
                            </div>
                        </div>
                        <div class="col-md-3">
                            <div class="card dashboard-card text-center">
                                <div class="card-body">
                                    <i class="fas fa-book fa-2x text-success mb-2"></i>
                                    <h6 class="card-title">Study Periods</h6>
                                    <p class="card-text">
                                        <% 
                                            long studyPeriods = timetable.stream()
                                                .filter(p -> !(Boolean)p.get("is_break"))
                                                .count();
                                        %>
                                        <strong><%= studyPeriods %></strong>
                                    </p>
                                </div>
                            </div>
                        </div>
                        <div class="col-md-3">
                            <div class="card dashboard-card text-center">
                                <div class="card-body">
                                    <i class="fas fa-apple-alt fa-2x text-warning mb-2"></i>
                                    <h6 class="card-title">Break Periods</h6>
                                    <p class="card-text">
                                        <% 
                                            long breakPeriods = timetable.stream()
                                                .filter(p -> (Boolean)p.get("is_break"))
                                                .count();
                                        %>
                                        <strong><%= breakPeriods %></strong>
                                    </p>
                                </div>
                            </div>
                        </div>
                        <div class="col-md-3">
                            <div class="card dashboard-card text-center">
                                <div class="card-body">
                                    <i class="fas fa-calendar-day fa-2x text-info mb-2"></i>
                                    <h6 class="card-title">Day</h6>
                                    <p class="card-text">
                                        <strong><%= selectedDay %></strong>
                                    </p>
                                </div>
                            </div>
                        </div>
                    </div>
                <% } %>
            </div>
        <% } else { %>
            <div class="table-container">
                <div class="text-center py-5">
                    <i class="fas fa-clock fa-3x text-muted mb-3"></i>
                    <h5>Select Class and Day</h5>
                    <p class="text-muted">Please select a class and day to manage the timetable.</p>
                </div>
            </div>
        <% } %>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        function toggleBreakType() {
            const isBreak = document.getElementById('isBreak').value;
            const breakTypeDiv = document.getElementById('breakTypeDiv');
            const subjectInput = document.getElementById('subject');
            
            if (isBreak === 'true') {
                breakTypeDiv.style.display = 'block';
                subjectInput.placeholder = 'Not needed for break';
                subjectInput.disabled = true;
            } else {
                breakTypeDiv.style.display = 'none';
                subjectInput.placeholder = 'Enter subject name';
                subjectInput.disabled = false;
            }
        }
    </script>
</body>
</html>