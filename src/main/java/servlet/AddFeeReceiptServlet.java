package servlet;

import util.DBConnection;
import java.io.IOException;
import java.sql.*;
import jakarta.servlet.*;
import jakarta.servlet.http.*;

public class AddFeeReceiptServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        // Get studentId with null check
        String studentIdParam = request.getParameter("studentId");
        
        if (studentIdParam == null || studentIdParam.trim().isEmpty()) {
            response.sendRedirect("manage_fee.jsp?error=Student ID is required");
            return;
        }
        int studentId = Integer.parseInt(studentIdParam);
        
        // Get class parameter for redirect
        String classParam = request.getParameter("class");
        
        // Get amount with null check
        String amountParam = request.getParameter("amount");
        if (amountParam == null || amountParam.trim().isEmpty()) {
            throw new ServletException("Amount is required");
        }
        double amount = Double.parseDouble(amountParam);
        
        // Use current date to make each receipt unique
        java.time.LocalDate today = java.time.LocalDate.now();
        String paymentDate = today.toString();
        
        // No file upload needed - receipt is generated dynamically
        String receiptUrl = "";

        try (Connection conn = DBConnection.getConnection()) {
            // Start transaction
            conn.setAutoCommit(false);
            
            try {
                // Insert receipt
                String sql = "INSERT INTO fee_receipts (student_id, amount, payment_date, receipt_url) VALUES (?, ?, ?, ?)";
                PreparedStatement ps = conn.prepareStatement(sql);
                ps.setInt(1, studentId);
                ps.setDouble(2, amount);
                ps.setString(3, paymentDate);
                ps.setString(4, receiptUrl);
                ps.executeUpdate();
                
                // Update fee_paid in fees table
                String updateSql = "UPDATE fees SET fee_paid = fee_paid + ? WHERE student_id = ?";
                PreparedStatement updatePs = conn.prepareStatement(updateSql);
                updatePs.setDouble(1, amount);
                updatePs.setInt(2, studentId);
                int rows = updatePs.executeUpdate();
                
                // If no fee record exists, create one
                if (rows == 0) {
                    String insertFeeSql = "INSERT INTO fees (student_id, total_fee, fee_paid, late_fee, admission_fee) VALUES (?, ?, ?, 0, 0)";
                    PreparedStatement insertFeePs = conn.prepareStatement(insertFeeSql);
                    insertFeePs.setInt(1, studentId);
                    insertFeePs.setDouble(2, amount); // Set total_fee equal to amount initially
                    insertFeePs.setDouble(3, amount);
                    insertFeePs.executeUpdate();
                }
                
                conn.commit();
            } catch (Exception e) {
                conn.rollback();
                throw e;
            } finally {
                conn.setAutoCommit(true);
            }
        } catch (Exception e) {
            throw new ServletException(e);
        }
        
        // Build redirect URL with both class and studentId parameters
        String redirectUrl = "manage_fee.jsp?studentId=" + studentId + "&success=Receipt added successfully";
        if (classParam != null && !classParam.trim().isEmpty()) {
            redirectUrl += "&class=" + classParam;
        }
        response.sendRedirect(redirectUrl);
    }
}