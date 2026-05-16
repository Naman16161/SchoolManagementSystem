package servlet;

import util.DBConnection;
import java.io.IOException;
import java.sql.*;
import jakarta.servlet.*;
import jakarta.servlet.http.*;

public class AdminDeleteTeacherServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        // Check if admin is logged in
        HttpSession session = request.getSession();
        if (session.getAttribute("adminId") == null) {
            response.sendRedirect("admin_login.jsp");
            return;
        }
        
        String teacherId = request.getParameter("teacher_id");

        try (Connection conn = DBConnection.getConnection()) {
            // Delete the teacher
            String sql = "DELETE FROM teachers WHERE id=?";
            PreparedStatement stmt = conn.prepareStatement(sql);
            stmt.setString(1, teacherId);
            
            int result = stmt.executeUpdate();
            
            if (result > 0) {
                request.setAttribute("success", "Teacher deleted successfully!");
            } else {
                request.setAttribute("error", "Failed to delete teacher");
            }
            
            RequestDispatcher rd = request.getRequestDispatcher("admin_view_teachers.jsp");
            rd.forward(request, response);
            
        } catch (SQLException | ClassNotFoundException e) {
            request.setAttribute("error", "Database error: " + e.getMessage());
            RequestDispatcher rd = request.getRequestDispatcher("admin_view_teachers.jsp");
            rd.forward(request, response);
        }
    }
} 
