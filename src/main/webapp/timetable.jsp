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

    // Days of the week
    String[] days = {"Monday", "Tuesday", "Wednesday", "Thursday", "Friday"};

    // Fetch timetable for this class
    Map<String, List<Map<String, Object>>> timetable = new LinkedHashMap<>();
    try {
        Connection conn = util.DBConnection.getConnection();
        for (String day : days) {
            PreparedStatement ps = conn.prepareStatement(
                "SELECT * FROM timetable WHERE class=? AND day=? ORDER BY period, start_time");
            ps.setString(1, className);
            ps.setString(2, day);
            ResultSet rs = ps.executeQuery();
            List<Map<String, Object>> periods = new ArrayList<>();
            while (rs.next()) {
                Map<String, Object> period = new HashMap<>();
                period.put("period", rs.getInt("period"));
                period.put("start_time", rs.getTime("start_time"));
                period.put("end_time", rs.getTime("end_time"));
                period.put("subject", rs.getString("subject"));
                period.put("is_break", rs.getBoolean("is_break"));
                period.put("break_type", rs.getString("break_type"));
                periods.add(period);
            }
            timetable.put(day, periods);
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
    <title>Time Table - School Management System</title>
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
                        <i class="fas fa-clock me-2"></i>
                        Class Time Table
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

        <!-- Time Table -->
        <div class="table-container">
            <h4 class="mb-4">
                <i class="fas fa-calendar-alt me-2"></i>Weekly Schedule
            </h4>
            
            <div class="table-responsive">
                <table class="table table-bordered table-hover">
                    <thead class="table-dark">
                        <tr>
                            <th><i class="fas fa-calendar-day me-2"></i>Day</th>
                            <th><i class="fas fa-hashtag me-2"></i>Period</th>
                            <th><i class="fas fa-clock me-2"></i>Time</th>
                            <th><i class="fas fa-book me-2"></i>Subject / Break</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (String day : days) { 
                            List<Map<String, Object>> periods = timetable.get(day);
                            if (periods == null || periods.isEmpty()) {
                        %>
                            <tr>
                                <td>
                                    <strong><%= day %></strong>
                                </td>
                                <td colspan="3" class="text-center text-muted">
                                    <i class="fas fa-info-circle me-2"></i>No schedule available
                                </td>
                            </tr>
                        <% } else {
                                for (Map<String, Object> period : periods) {
                                    String time = period.get("start_time") + " - " + period.get("end_time");
                                    boolean isBreak = (Boolean) period.get("is_break");
                                    String breakType = (String) period.get("break_type");
                                    String subject = (String) period.get("subject");
                        %>
                            <tr>
                                <td>
                                    <strong><%= day %></strong>
                                </td>
                                <td>
                                    <span class="badge bg-secondary">Period <%= period.get("period") %></span>
                                </td>
                                <td>
                                    <small class="text-muted"><%= time %></small>
                                </td>
                                <% if (isBreak) { %>
                                    <td>
                                        <span class="badge <%= "Fruits".equals(breakType) ? "break-fruits" : "break-lunch" %>">
                                            <i class="fas <%= "Fruits".equals(breakType) ? "fa-apple-alt" : "fa-utensils" %> me-1"></i>
                                            <%= breakType %> Break
                                        </span>
                                    </td>
                                <% } else { %>
                                    <td>
                                        <span class="badge bg-primary">
                                            <i class="fas fa-book me-1"></i><%= subject %>
                                        </span>
                                    </td>
                                <% } %>
                            </tr>
                        <%
                                }
                            }
                        } %>
                    </tbody>
                </table>
            </div>

            <!-- Schedule Summary -->
            <div class="row mt-4">
                <div class="col-md-3">
                    <div class="card dashboard-card text-center">
                        <div class="card-body">
                            <i class="fas fa-calendar-week fa-2x text-primary mb-2"></i>
                            <h6 class="card-title">Total Days</h6>
                            <p class="card-text">
                                <strong><%= days.length %></strong>
                            </p>
                        </div>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="card dashboard-card text-center">
                        <div class="card-body">
                            <i class="fas fa-book fa-2x text-success mb-2"></i>
                            <h6 class="card-title">Total Periods</h6>
                            <p class="card-text">
                                <% 
                                    long totalPeriods = timetable.values().stream()
                                        .mapToLong(List::size).sum();
                                %>
                                <strong><%= totalPeriods %></strong>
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
                                    long breakPeriods = timetable.values().stream()
                                        .flatMap(List::stream)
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
                            <i class="fas fa-clock fa-2x text-info mb-2"></i>
                            <h6 class="card-title">Study Hours</h6>
                            <p class="card-text">
                                <% 
                                    long studyPeriods = totalPeriods - breakPeriods;
                                %>
                                <strong><%= studyPeriods %></strong>
                            </p>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>