package servlet;

import util.DBConnection;
import java.io.IOException;
import java.sql.*;
import jakarta.servlet.*;
import jakarta.servlet.http.*;

public class AddTimetableServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String className = request.getParameter("class");
        String day = request.getParameter("day");
        String startTime = request.getParameter("startTime");
        String endTime = request.getParameter("endTime");
        String isBreak = request.getParameter("isBreak");
        String subject = request.getParameter("subject");
        String breakType = request.getParameter("breakType");

        try (Connection conn = DBConnection.getConnection()) {
            // Get the next period number for this class and day
            PreparedStatement getPeriod = conn.prepareStatement(
                "SELECT COALESCE(MAX(period), 0) + 1 FROM timetable WHERE class=? AND day=?");
            getPeriod.setString(1, className);
            getPeriod.setString(2, day);
            ResultSet rs = getPeriod.executeQuery();
            int period = 1;
            if (rs.next()) {
                period = rs.getInt(1);
            }
            
            String sql = "INSERT INTO timetable (class, day, period, start_time, end_time, subject, is_break, break_type) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, className);
            ps.setString(2, day);
            ps.setInt(3, period);
            ps.setString(4, startTime);
            ps.setString(5, endTime);
            if ("false".equals(isBreak)) {
                ps.setString(6, subject);
                ps.setBoolean(7, false);
                ps.setNull(8, java.sql.Types.VARCHAR);
            } else {
                ps.setNull(6, java.sql.Types.VARCHAR);
                ps.setBoolean(7, true);
                ps.setString(8, breakType);
            }
            ps.executeUpdate();
        } catch (Exception e) {
            throw new ServletException(e);
        }
        response.sendRedirect("manage_timetable.jsp?class=" + className + "&day=" + day);
    }
}

