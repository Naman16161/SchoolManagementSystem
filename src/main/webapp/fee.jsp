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
    String tab = request.getParameter("tab");
    if (tab == null) tab = "total";

    double totalFee = 0, feePaid = 0, lateFee = 0, admissionFee = 0;
    List<Map<String, Object>> receipts = new ArrayList<>();

    try {
        Connection conn = util.DBConnection.getConnection();
        PreparedStatement ps = conn.prepareStatement("SELECT * FROM fees WHERE student_id=?");
        ps.setInt(1, studentId);
        ResultSet rs = ps.executeQuery();
        if (rs.next()) {
            totalFee = rs.getDouble("total_fee");
            feePaid = rs.getDouble("fee_paid");
            lateFee = rs.getDouble("late_fee");
            admissionFee = rs.getDouble("admission_fee");
        }

        // Get receipts with ID
        PreparedStatement ps2 = conn.prepareStatement("SELECT * FROM fee_receipts WHERE student_id=? ORDER BY payment_date DESC");
        ps2.setInt(1, studentId);
        ResultSet rs2 = ps2.executeQuery();
        while (rs2.next()) {
            Map<String, Object> rec = new HashMap<>();
            rec.put("id", rs2.getInt("id"));
            rec.put("amount", rs2.getDouble("amount"));
            rec.put("payment_date", rs2.getDate("payment_date"));
            rec.put("receipt_url", rs2.getString("receipt_url"));
            receipts.add(rec);
        }
        

        
        conn.close();
    } catch (Exception e) {
        out.println("<div class='alert alert-danger'>Error: " + e.getMessage() + "</div>");
        e.printStackTrace();
    }
    double remainingFee = totalFee - feePaid;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Fee Management - School Management System</title>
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
                        <i class="fas fa-money-bill-wave me-2"></i>
                        Fee Management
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

        <!-- Fee Tabs -->
        <div class="table-container">
            <ul class="nav nav-tabs" id="feeTabs" role="tablist">
                <li class="nav-item" role="presentation">
                    <button class="nav-link <%= "total".equals(tab) ? "active" : "" %>" 
                            onclick="window.location.href='fee.jsp?tab=total'">
                        <i class="fas fa-calculator me-2"></i>Total Fee
                    </button>
                </li>
                <li class="nav-item" role="presentation">
                    <button class="nav-link <%= "paid".equals(tab) ? "active" : "" %>" 
                            onclick="window.location.href='fee.jsp?tab=paid'">
                        <i class="fas fa-credit-card me-2"></i>Fee Paid
                    </button>
                </li>
                <li class="nav-item" role="presentation">
                    <button class="nav-link <%= "late".equals(tab) ? "active" : "" %>" 
                            onclick="window.location.href='fee.jsp?tab=late'">
                        <i class="fas fa-exclamation-triangle me-2"></i>Late Fee
                    </button>
                </li>
                <li class="nav-item" role="presentation">
                    <button class="nav-link <%= "admission".equals(tab) ? "active" : "" %>" 
                            onclick="window.location.href='fee.jsp?tab=admission'">
                        <i class="fas fa-graduation-cap me-2"></i>Admission Fee
                    </button>
                </li>
            </ul>

            <div class="tab-content mt-4">
                <% if ("total".equals(tab)) { %>
                    <div class="fee-summary-card">
                        <div class="row text-center">
                            <div class="col-md-3">
                                <h6 class="text-white-50">Total Fee</h6>
                                <div class="fee-amount">₹<%= String.format("%.2f", totalFee) %></div>
                            </div>
                            <div class="col-md-3">
                                <h6 class="text-white-50">Fee Paid</h6>
                                <div class="fee-amount">₹<%= String.format("%.2f", feePaid) %></div>
                            </div>
                            <div class="col-md-3">
                                <h6 class="text-white-50">Remaining</h6>
                                <div class="fee-amount" style="color: #ff6b6b;">₹<%= String.format("%.2f", remainingFee) %></div>
                            </div>
                            <div class="col-md-3">
                                <h6 class="text-white-50">Late Fee</h6>
                                <div class="fee-amount">₹<%= String.format("%.2f", lateFee) %></div>
                            </div>
                        </div>
                    </div>
                <% } else if ("paid".equals(tab)) { %>
                    <div class="fee-summary-card">
                        <div class="row text-center">
                            <div class="col-md-6">
                                <h6 class="text-white-50">Fee Paid</h6>
                                <div class="fee-amount">₹<%= String.format("%.2f", feePaid) %></div>
                            </div>
                            <div class="col-md-6">
                                <h6 class="text-white-50">Total Receipts</h6>
                                <div class="fee-amount"><%= receipts.size() %></div>
                            </div>
                        </div>
                    </div>
                    


                    <% if (!receipts.isEmpty()) { %>
                        <div class="table-responsive mt-4">
                            <table class="table table-hover">
                                <thead class="table-dark">
                                    <tr>
                                        <th><i class="fas fa-hashtag me-2"></i>Receipt ID</th>
                                        <th><i class="fas fa-money-bill me-2"></i>Amount</th>
                                        <th><i class="fas fa-calendar me-2"></i>Payment Date</th>
                                        <th><i class="fas fa-file-pdf me-2"></i>Receipt</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% 
                                        int receiptCounter = 1;
                                        for (Map<String, Object> rec : receipts) { 
                                    %>
                                        <tr>
                                            <td><strong>#<%= receiptCounter %></strong></td>
                                            <td><span class="badge bg-success">₹<%= String.format("%.2f", rec.get("amount")) %></span></td>
                                            <td><%= rec.get("payment_date") %></td>
                                            <td>
                                                <button type="button" class="btn btn-primary btn-sm" 
                                                        data-bs-toggle="modal" 
                                                        data-bs-target="#receiptModal<%= rec.get("id") %>">
                                                    <i class="fas fa-eye me-1"></i>View Receipt
                                                </button>
                                            </td>
                                        </tr>
                                        
                                        <!-- Receipt Modal -->
                                        <div class="modal fade" id="receiptModal<%= rec.get("id") %>" tabindex="-1">
                                            <div class="modal-dialog modal-lg">
                                                <div class="modal-content">
                                                    <div class="modal-header bg-primary text-white">
                                                        <h5 class="modal-title">
                                                            <i class="fas fa-receipt me-2"></i>Fee Receipt
                                                        </h5>
                                                        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                                                    </div>
                                                    <div class="modal-body">
                                                        <div class="row">
                                                            <div class="col-12 text-center mb-4">
                                                                <h3 class="text-primary mb-0">VIPS</h3>
                                                                <p class="text-muted">Fee Receipt</p>
                                                            </div>
                                                        </div>
                                                        
                                                        <div class="row mb-3">
                                                            <div class="col-md-6">
                                                                <strong>Receipt No:</strong> VIPS-<%= String.format("%06d", receiptCounter) %>
                                                            </div>
                                                            <div class="col-md-6 text-end">
                                                                <strong>Date:</strong> <%= rec.get("payment_date") %>
                                                            </div>
                                                        </div>
                                                        
                                                        <hr>
                                                        
                                                        <div class="row mb-3">
                                                            <div class="col-md-6">
                                                                <strong>Student Name:</strong> <%= session.getAttribute("name") %>
                                                            </div>
                                                            <div class="col-md-6">
                                                                <strong>Class:</strong> <%= session.getAttribute("className") %>
                                                            </div>
                                                        </div>
                                                        
                                                        <div class="row mb-3">
                                                            <div class="col-md-6">
                                                                <strong>Roll No:</strong> <%= session.getAttribute("roll_no") %>
                                                            </div>
                                                            <div class="col-md-6">
                                                                <strong>Amount Paid:</strong> ₹<%= String.format("%.2f", rec.get("amount")) %>
                                                            </div>
                                                        </div>
                                                        
                                                        <hr>
                                                        
                                                        <div class="row">
                                                            <div class="col-12 text-center">
                                                                <p class="text-muted mb-0">This is a computer generated receipt</p>
                                                                <p class="text-muted">Thank you for your payment</p>
                                                            </div>
                                                        </div>
                                                    </div>
                                                    <div class="modal-footer">
                                                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Close</button>
                                                    </div>
                                                </div>
                                                                                    </div>
                                    </div>
                                <% 
                                    receiptCounter++;
                                } %>
                                </tbody>
                            </table>
                        </div>
                    <% } else { %>
                        <div class="text-center py-5">
                            <i class="fas fa-receipt fa-3x text-muted mb-3"></i>
                            <h5>No receipts found</h5>
                            <p class="text-muted">No payment receipts available.</p>
                        </div>
                    <% } %>
                <% } else if ("late".equals(tab)) { %>
                    <div class="fee-summary-card">
                        <div class="row text-center">
                            <div class="col-md-6">
                                <h6 class="text-white-50">Late Fee</h6>
                                <div class="fee-amount" style="color: #ff6b6b;">₹<%= String.format("%.2f", lateFee) %></div>
                            </div>
                            <div class="col-md-6">
                                <% if (lateFee > 0) { %>
                                    <div class="alert alert-warning mt-3">
                                        <i class="fas fa-exclamation-triangle me-2"></i>
                                        Please pay the late fee as soon as possible to avoid additional charges.
                                    </div>
                                <% } else { %>
                                    <div class="alert alert-success mt-3">
                                        <i class="fas fa-check-circle me-2"></i>
                                        No late fee pending.
                                    </div>
                                <% } %>
                            </div>
                        </div>
                    </div>
                <% } else if ("admission".equals(tab)) { %>
                    <div class="fee-summary-card">
                        <div class="row text-center">
                            <div class="col-md-6">
                                <h6 class="text-white-50">Admission Fee</h6>
                                <div class="fee-amount">₹<%= String.format("%.2f", admissionFee) %></div>
                            </div>
                            <div class="col-md-6">
                                <% if (admissionFee > 0) { %>
                                    <div class="alert alert-info mt-3">
                                        <i class="fas fa-info-circle me-2"></i>
                                        This is a one-time admission fee.
                                    </div>
                                <% } %>
                            </div>
                        </div>
                    </div>
                <% } %>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>


