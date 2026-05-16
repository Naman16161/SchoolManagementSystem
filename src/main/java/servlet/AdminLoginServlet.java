package servlet;

import util.DBConnection;
import java.io.IOException;
import java.sql.*;
import jakarta.servlet.*;
import jakarta.servlet.http.*;

public class AdminLoginServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String username = request.getParameter("username");
        String password = request.getParameter("password");

        try (Connection conn = DBConnection.getConnection()) {
            String sql = "SELECT * FROM admins WHERE username=? AND password=?";
            PreparedStatement stmt = conn.prepareStatement(sql);
            stmt.setString(1, username);
            stmt.setString(2, password);
            ResultSet rs = stmt.executeQuery();

            if (rs.next()) {
                HttpSession session = request.getSession();
                
                // Clear any existing session attributes
                session.removeAttribute("studentId");
                session.removeAttribute("name");
                session.removeAttribute("className");
                session.removeAttribute("roll_no");
                session.removeAttribute("photo");
                session.removeAttribute("teacherId");
                session.removeAttribute("teacherName");
                session.removeAttribute("teacherEmail");
                session.removeAttribute("teacherPhoto");
                
                // Set admin session attributes
                session.setAttribute("adminId", rs.getInt("id"));
                session.setAttribute("adminName", rs.getString("name"));
                session.setAttribute("adminEmail", rs.getString("email"));
                session.setAttribute("userRole", "admin");
                
                response.sendRedirect("admin_dashboard.jsp");
            } else {
                request.setAttribute("error", "Invalid username or password");
                RequestDispatcher rd = request.getRequestDispatcher("admin_login.jsp");
                rd.forward(request, response);
            }
        } catch (SQLException | ClassNotFoundException e) {
            throw new ServletException(e);
        }
    }
} 