package servlet;

import util.DBConnection;
import java.io.IOException;
import java.sql.*;
import java.io.File;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;

@MultipartConfig(
    fileSizeThreshold = 1024 * 1024, // 1 MB
    maxFileSize = 1024 * 1024 * 2,   // 2 MB
    maxRequestSize = 1024 * 1024 * 10 // 10 MB
)
public class AdminRegisterStudentServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        // Check if admin is logged in
        HttpSession session = request.getSession();
        if (session.getAttribute("adminId") == null) {
            response.sendRedirect("admin_login.jsp");
            return;
        }
        
        String name = request.getParameter("name");
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String className = request.getParameter("class");
        String rollNo = request.getParameter("roll_no");
        
        // Validate required fields
        if (name == null || name.trim().isEmpty()) {
            request.setAttribute("error", "Name is required");
            RequestDispatcher rd = request.getRequestDispatcher("admin_register_student.jsp");
            rd.forward(request, response);
            return;
        }
        if (username == null || username.trim().isEmpty()) {
            request.setAttribute("error", "Username is required");
            RequestDispatcher rd = request.getRequestDispatcher("admin_register_student.jsp");
            rd.forward(request, response);
            return;
        }
        if (password == null || password.trim().isEmpty()) {
            request.setAttribute("error", "Password is required");
            RequestDispatcher rd = request.getRequestDispatcher("admin_register_student.jsp");
            rd.forward(request, response);
            return;
        }
        if (className == null || className.trim().isEmpty()) {
            request.setAttribute("error", "Class is required");
            RequestDispatcher rd = request.getRequestDispatcher("admin_register_student.jsp");
            rd.forward(request, response);
            return;
        }
        if (rollNo == null || rollNo.trim().isEmpty()) {
            request.setAttribute("error", "Roll number is required");
            RequestDispatcher rd = request.getRequestDispatcher("admin_register_student.jsp");
            rd.forward(request, response);
            return;
        }
        
        // Handle file upload
        String photo = "default.jpg"; // Default photo
        Part filePart = request.getPart("photo");
        if (filePart != null && filePart.getSize() > 0) {
            String fileName = System.currentTimeMillis() + "_" + getSubmittedFileName(filePart);
            String uploadPath = getServletContext().getRealPath("/images/");
            File uploadDir = new File(uploadPath);
            if (!uploadDir.exists()) {
                uploadDir.mkdir();
            }
            
            filePart.write(uploadPath + File.separator + fileName);
            photo = fileName;
        }

        try (Connection conn = DBConnection.getConnection()) {
            // Check if username already exists
            String checkSql = "SELECT * FROM students WHERE username=?";
            PreparedStatement checkStmt = conn.prepareStatement(checkSql);
            checkStmt.setString(1, username);
            ResultSet rs = checkStmt.executeQuery();
            
            if (rs.next()) {
                request.setAttribute("error", "Username already exists");
                RequestDispatcher rd = request.getRequestDispatcher("admin_register_student.jsp");
                rd.forward(request, response);
                return;
            }
            
            // Insert new student
            String sql = "INSERT INTO students (name, username, password, class, roll_no, photo) VALUES (?, ?, ?, ?, ?, ?)";
            PreparedStatement stmt = conn.prepareStatement(sql);
            stmt.setString(1, name);
            stmt.setString(2, username);
            stmt.setString(3, password);
            stmt.setString(4, className);
            stmt.setString(5, rollNo);
            stmt.setString(6, photo);
            
            int result = stmt.executeUpdate();
            
            if (result > 0) {
                request.setAttribute("success", "Student registered successfully!");
                RequestDispatcher rd = request.getRequestDispatcher("admin_register_student.jsp");
                rd.forward(request, response);
            } else {
                request.setAttribute("error", "Failed to register student");
                RequestDispatcher rd = request.getRequestDispatcher("admin_register_student.jsp");
                rd.forward(request, response);
            }
        } catch (SQLException | ClassNotFoundException e) {
            request.setAttribute("error", "Database error: " + e.getMessage());
            RequestDispatcher rd = request.getRequestDispatcher("admin_register_student.jsp");
            rd.forward(request, response);
        }
    }
    
    private String getSubmittedFileName(Part part) {
        String contentDisp = part.getHeader("content-disposition");
        String[] tokens = contentDisp.split(";");
        for (String token : tokens) {
            if (token.trim().startsWith("filename")) {
                return token.substring(token.indexOf("=") + 2, token.length() - 1);
            }
        }
        return "";
    }
} 


