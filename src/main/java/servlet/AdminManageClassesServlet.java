package servlet;

import util.DBConnection;
import java.io.IOException;
import java.sql.*;
import jakarta.servlet.*;
import jakarta.servlet.http.*;

public class AdminManageClassesServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        // Check if admin is logged in
        HttpSession session = request.getSession();
        if (session.getAttribute("adminId") == null) {
            response.sendRedirect("admin_login.jsp");
            return;
        }
        
        String action = request.getParameter("action");
        String teacherId = request.getParameter("teacher_id");
        String className = request.getParameter("class_name");

        try (Connection conn = DBConnection.getConnection()) {
            if ("assign".equals(action)) {
                // Assign teacher to class
                String sql = "INSERT INTO teacher_classes (teacher_id, class_name) VALUES (?, ?)";
                PreparedStatement stmt = conn.prepareStatement(sql);
                stmt.setString(1, teacherId);
                stmt.setString(2, className);
                
                int result = stmt.executeUpdate();
                if (result > 0) {
                    request.setAttribute("success", "Teacher assigned to class successfully!");
                } else {
                    request.setAttribute("error", "Failed to assign teacher to class");
                }
            } else if ("remove".equals(action)) {
                // Remove teacher from class
                String sql = "DELETE FROM teacher_classes WHERE teacher_id=? AND class_name=?";
                PreparedStatement stmt = conn.prepareStatement(sql);
                stmt.setString(1, teacherId);
                stmt.setString(2, className);
                
                int result = stmt.executeUpdate();
                if (result > 0) {
                    request.setAttribute("success", "Teacher removed from class successfully!");
                } else {
                    request.setAttribute("error", "Failed to remove teacher from class");
                }
            }
            
            RequestDispatcher rd = request.getRequestDispatcher("admin_manage_classes.jsp");
            rd.forward(request, response);
            
        } catch (SQLException | ClassNotFoundException e) {
            request.setAttribute("error", "Database error: " + e.getMessage());
            RequestDispatcher rd = request.getRequestDispatcher("admin_manage_classes.jsp");
            rd.forward(request, response);
        }
    }
} 
