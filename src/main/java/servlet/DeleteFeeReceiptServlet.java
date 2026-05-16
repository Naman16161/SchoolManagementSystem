package servlet;

import util.DBConnection;
import java.io.IOException;
import java.sql.*;
import jakarta.servlet.*;
import jakarta.servlet.http.*;

public class DeleteFeeReceiptServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int receiptId = Integer.parseInt(request.getParameter("receiptId"));
        int studentId = Integer.parseInt(request.getParameter("studentId"));
        double amount = Double.parseDouble(request.getParameter("amount"));

        try (Connection conn = DBConnection.getConnection()) {
            // Start transaction
            conn.setAutoCommit(false);
            
            try {
                // Delete the receipt
                String deleteSql = "DELETE FROM fee_receipts WHERE id = ?";
                PreparedStatement deletePs = conn.prepareStatement(deleteSql);
                deletePs.setInt(1, receiptId);
                deletePs.executeUpdate();
                
                // Update fee_paid in fees table (subtract the amount)
                String updateSql = "UPDATE fees SET fee_paid = fee_paid - ? WHERE student_id = ?";
                PreparedStatement updatePs = conn.prepareStatement(updateSql);
                updatePs.setDouble(1, amount);
                updatePs.setInt(2, studentId);
                updatePs.executeUpdate();
                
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
        response.sendRedirect("manage_fee.jsp?studentId=" + studentId + "&success=Receipt deleted successfully");
    }
} 
