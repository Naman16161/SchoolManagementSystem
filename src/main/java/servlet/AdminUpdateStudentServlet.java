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
public class AdminUpdateStudentServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // Check if admin is logged in
        HttpSession session = request.getSession();
        if (session.getAttribute("adminId") == null) {
            response.sendRedirect("admin_login.jsp");
            return;
        }

        // Get form data
        String studentId = request.getParameter("student_id");
        String name = request.getParameter("name");
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String className = request.getParameter("class");
        String rollNo = request.getParameter("roll_no");
        
        // Handle file upload
        String photo = null; // Will be set to current photo if no new file uploaded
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
        } else {
            // No new file uploaded, keep current photo
            try (Connection conn = DBConnection.getConnection()) {
                PreparedStatement ps = conn.prepareStatement("SELECT photo FROM students WHERE id = ?");
                ps.setString(1, studentId);
                ResultSet rs = ps.executeQuery();
                if (rs.next()) {
                    photo = rs.getString("photo");
                }
            } catch (Exception e) {
                photo = "default.jpg";
            }
        }

        try (Connection conn = DBConnection.getConnection()) {
            // Check if username already exists (excluding current student)
            String checkSql = "SELECT id FROM students WHERE username = ? AND id != ?";
            PreparedStatement checkStmt = conn.prepareStatement(checkSql);
            checkStmt.setString(1, username);
            checkStmt.setString(2, studentId);
            ResultSet checkRs = checkStmt.executeQuery();
            
            if (checkRs.next()) {
                // Username already exists
                request.setAttribute("error", "Username already exists. Please choose a different username.");
                request.getRequestDispatcher("admin_edit_student.jsp?id=" + studentId).forward(request, response);
                return;
            }

            // Update student
            String sql;
            if (password != null && !password.trim().isEmpty()) {
                // Update with new password
                sql = "UPDATE students SET name = ?, username = ?, password = ?, class = ?, roll_no = ?, photo = ? WHERE id = ?";
            } else {
                // Update without changing password
                sql = "UPDATE students SET name = ?, username = ?, class = ?, roll_no = ?, photo = ? WHERE id = ?";
            }

            PreparedStatement stmt = conn.prepareStatement(sql);
            int paramIndex = 1;
            stmt.setString(paramIndex++, name);
            stmt.setString(paramIndex++, username);
            
            if (password != null && !password.trim().isEmpty()) {
                stmt.setString(paramIndex++, password);
            }
            
            stmt.setString(paramIndex++, className);
            stmt.setString(paramIndex++, rollNo);
            stmt.setString(paramIndex++, photo);
            stmt.setString(paramIndex++, studentId);

            int rowsAffected = stmt.executeUpdate();

            if (rowsAffected > 0) {
                // Success
                session.setAttribute("success", "Student updated successfully!");
                response.sendRedirect("admin_view_students.jsp");
            } else {
                // No rows affected
                request.setAttribute("error", "Student not found or no changes made.");
                request.getRequestDispatcher("admin_edit_student.jsp?id=" + studentId).forward(request, response);
            }

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Error updating student: " + e.getMessage());
            request.getRequestDispatcher("admin_edit_student.jsp?id=" + studentId).forward(request, response);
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

    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        response.sendRedirect("admin_view_students.jsp");
    }
} 

