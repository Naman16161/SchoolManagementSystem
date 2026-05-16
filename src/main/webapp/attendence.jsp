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
    Calendar cal = Calendar.getInstance();
    int year = cal.get(Calendar.YEAR);
    int month = cal.get(Calendar.MONTH) + 1; // 1-based for SQL
    String monthStr = request.getParameter("month");
    String yearStr = request.getParameter("year");
    if (monthStr != null) month = Integer.parseInt(monthStr);
    if (yearStr != null) year = Integer.parseInt(yearStr);

    // Get number of days in month
    cal.set(year, month - 1, 1);
    int daysInMonth = cal.getActualMaximum(Calendar.DAY_OF_MONTH);

    // Fetch attendance
    Map<Integer, String> attendanceMap = new HashMap<>();
    try {
        Connection conn = util.DBConnection.getConnection();
        PreparedStatement ps = conn.prepareStatement(
            "SELECT DAY(date) as day, status FROM attendance WHERE student_id=? AND MONTH(date)=? AND YEAR(date)=?");
        ps.setInt(1, studentId);
        ps.setInt(2, month);
        ps.setInt(3, year);
        ResultSet rs = ps.executeQuery();
        while (rs.next()) {
            attendanceMap.put(rs.getInt("day"), rs.getString("status"));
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
    <title>Attendance - School Management System</title>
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
                        <i class="fas fa-calendar-check me-2"></i>
                        Attendance Record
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

        <!-- Month/Year Selector -->
        <div class="form-container">
            <form method="get" class="row g-3">
                <div class="col-md-4">
                    <label for="month" class="form-label">
                        <i class="fas fa-calendar me-2"></i>Month
                    </label>
                    <select name="month" id="month" class="form-select">
                        <% for (int m = 1; m <= 12; m++) { %>
                            <option value="<%= m %>" <%= m == month ? "selected" : "" %>>
                                <%= new java.text.DateFormatSymbols().getMonths()[m-1] %>
                            </option>
                        <% } %>
                    </select>
                </div>
                <div class="col-md-4">
                    <label for="year" class="form-label">
                        <i class="fas fa-calendar-alt me-2"></i>Year
                    </label>
                    <select name="year" id="year" class="form-select">
                        <% for (int y = year-2; y <= year+1; y++) { %>
                            <option value="<%= y %>" <%= y == year ? "selected" : "" %>><%= y %></option>
                        <% } %>
                    </select>
                </div>
                <div class="col-md-4 d-flex align-items-end">
                    <button type="submit" class="btn btn-primary btn-custom">
                        <i class="fas fa-search me-2"></i>View Attendance
                    </button>
                </div>
            </form>
        </div>

        <!-- Attendance Calendar -->
        <div class="table-container">
            <h4 class="mb-4">
                <i class="fas fa-calendar-alt me-2"></i>
                <%= new java.text.DateFormatSymbols().getMonths()[month-1] %> <%= year %>
            </h4>
            
            <div class="table-responsive">
                <table class="table table-bordered table-hover">
                    <thead class="table-dark">
                        <tr>
                            <th><i class="fas fa-calendar-day me-2"></i>Date</th>
                            <th><i class="fas fa-user-check me-2"></i>Status</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (int d = 1; d <= daysInMonth; d++) { 
                            String status = attendanceMap.getOrDefault(d, "Absent");
                            String cssClass = "Present".equals(status) ? "attendance-present" : "attendance-absent";
                        %>
                            <tr>
                                <td>
                                    <strong><%= d %></strong> 
                                    <small class="text-muted"><%= new java.text.DateFormatSymbols().getMonths()[month-1].substring(0,3) %></small>
                                </td>
                                <td>
                                    <span class="badge <%= cssClass %>">
                                        <i class="fas <%= "Present".equals(status) ? "fa-check" : "fa-times" %> me-1"></i>
                                        <%= status %>
                                    </span>
                                </td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>

            <!-- Attendance Summary -->
            <div class="row mt-4">
                <div class="col-md-4">
                    <div class="card dashboard-card text-center">
                        <div class="card-body">
                            <i class="fas fa-check-circle fa-2x text-success mb-2"></i>
                            <h6 class="card-title">Present Days</h6>
                            <p class="card-text">
                                <% 
                                    long presentDays = attendanceMap.values().stream().filter(s -> "Present".equals(s)).count();
                                %>
                                <strong><%= presentDays %></strong>
                            </p>
                        </div>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="card dashboard-card text-center">
                        <div class="card-body">
                            <i class="fas fa-times-circle fa-2x text-danger mb-2"></i>
                            <h6 class="card-title">Absent Days</h6>
                            <p class="card-text">
                                <% 
                                    long absentDays = attendanceMap.values().stream().filter(s -> "Absent".equals(s)).count();
                                %>
                                <strong><%= absentDays %></strong>
                            </p>
                        </div>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="card dashboard-card text-center">
                        <div class="card-body">
                            <i class="fas fa-percentage fa-2x text-info mb-2"></i>
                            <h6 class="card-title">Attendance Rate</h6>
                            <p class="card-text">
                                <% 
                                    double attendanceRate = daysInMonth > 0 ? (presentDays * 100.0 / daysInMonth) : 0;
                                %>
                                <strong><%= String.format("%.1f", attendanceRate) %>%</strong>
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