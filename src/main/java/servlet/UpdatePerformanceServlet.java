package servlet;

import util.DBConnection;
import java.io.IOException;
import java.sql.*;
import java.util.*;
import jakarta.servlet.*;
import jakarta.servlet.http.*;

public class UpdatePerformanceServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int studentId = Integer.parseInt(request.getParameter("studentId"));
        String testName = request.getParameter("testName");
        String subject = request.getParameter("subject");
        double marksObtained = Double.parseDouble(request.getParameter("marksObtained"));
        double totalMarks = Double.parseDouble(request.getParameter("totalMarks"));
        String remark = request.getParameter("remark");

        try (Connection conn = DBConnection.getConnection()) {
            // Check if record exists
            PreparedStatement check = conn.prepareStatement(
                "SELECT id FROM performance WHERE student_id=? AND test_name=? AND subject=?");
            check.setInt(1, studentId);
            check.setString(2, testName);
            check.setString(3, subject);
            ResultSet rsCheck = check.executeQuery();
            if (rsCheck.next()) {
                // Update
                PreparedStatement update = conn.prepareStatement(
                    "UPDATE performance SET marks_obtained=?, total_marks=? WHERE student_id=? AND test_name=? AND subject=?");
                update.setDouble(1, marksObtained);
                update.setDouble(2, totalMarks);
                update.setInt(3, studentId);
                update.setString(4, testName);
                update.setString(5, subject);
                update.executeUpdate();
            } else {
                // Insert
                PreparedStatement insert = conn.prepareStatement(
                    "INSERT INTO performance (student_id, test_name, subject, marks_obtained, total_marks) VALUES (?, ?, ?, ?, ?)");
                insert.setInt(1, studentId);
                insert.setString(2, testName);
                insert.setString(3, subject);
                insert.setDouble(4, marksObtained);
                insert.setDouble(5, totalMarks);
                insert.executeUpdate();
            }

            // Update or insert teacher remark
            PreparedStatement checkRemark = conn.prepareStatement(
                "SELECT id FROM teacher_remarks WHERE student_id=? AND test_name=? AND subject=?");
            checkRemark.setInt(1, studentId);
            checkRemark.setString(2, testName);
            checkRemark.setString(3, subject);
            ResultSet rsRemark = checkRemark.executeQuery();
            if (rsRemark.next()) {
                PreparedStatement update = conn.prepareStatement(
                    "UPDATE teacher_remarks SET remark=? WHERE student_id=? AND test_name=? AND subject=?");
                update.setString(1, remark);
                update.setInt(2, studentId);
                update.setString(3, testName);
                update.setString(4, subject);
                update.executeUpdate();
            } else {
                PreparedStatement insert = conn.prepareStatement(
                    "INSERT INTO teacher_remarks (student_id, test_name, subject, remark) VALUES (?, ?, ?, ?)");
                insert.setInt(1, studentId);
                insert.setString(2, testName);
                insert.setString(3, subject);
                insert.setString(4, remark);
                insert.executeUpdate();
            }
        } catch (Exception e) {
            throw new ServletException(e);
        }
        response.sendRedirect("manage_performance.jsp?class=&studentId=" + studentId + "&test=" + testName);
    }
}


