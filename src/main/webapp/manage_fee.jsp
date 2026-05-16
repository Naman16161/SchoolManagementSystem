<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,java.util.*" %>
<%@ page session="true" %>
<%
    if (session.getAttribute("teacherId") == null) {
        response.sendRedirect("teacher_login.jsp");
        return;
    }
    String selectedClass = request.getParameter("class");
    String selectedStudentId = request.getParameter("studentId");

    // Fetch classes assigned to this teacher
    List<String> classes = new ArrayList<>();
    try {
        Connection conn = util.DBConnection.getConnection();
        String teacherId = session.getAttribute("teacherId").toString();
        PreparedStatement ps = conn.prepareStatement("SELECT class_name FROM teacher_classes WHERE teacher_id = ? ORDER BY class_name");
        ps.setString(1, teacherId);
        ResultSet rs = ps.executeQuery();
        while (rs.next()) {
            classes.add(rs.getString("class_name"));
        }
        conn.close();
    } catch (Exception e) {
        out.println("<div class='alert alert-danger'>Error: " + e.getMessage() + "</div>");
    }

    // Fetch students for selected class
    List<Map<String, Object>> students = new ArrayList<>();
    if (selectedClass != null && !selectedClass.isEmpty()) {
        try {
            Connection conn = util.DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement("SELECT id, name, roll_no FROM students WHERE class=? ORDER BY name");
            ps.setString(1, selectedClass);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Map<String, Object> stu = new HashMap<>();
                stu.put("id", rs.getInt("id"));
                stu.put("name", rs.getString("name"));
                stu.put("roll_no", rs.getString("roll_no"));
                students.add(stu);
            }
            conn.close();
        } catch (Exception e) {
            out.println("<div class='alert alert-danger'>Error: " + e.getMessage() + "</div>");
        }
    }

    // Fetch fee details for selected student
    double totalFee = 0, feePaid = 0, lateFee = 0, admissionFee = 0;
    List<Map<String, Object>> receipts = new ArrayList<>();
    String studentName = "";
    if (selectedStudentId != null && !selectedStudentId.isEmpty()) {
        try {
            Connection conn = util.DBConnection.getConnection();
            
            // Get student name
            PreparedStatement psName = conn.prepareStatement("SELECT name FROM students WHERE id=?");
            psName.setInt(1, Integer.parseInt(selectedStudentId));
            ResultSet rsName = psName.executeQuery();
            if (rsName.next()) {
                studentName = rsName.getString("name");
            }
            
            // Get fee details
            PreparedStatement ps = conn.prepareStatement("SELECT * FROM fees WHERE student_id=?");
            ps.setInt(1, Integer.parseInt(selectedStudentId));
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                totalFee = rs.getDouble("total_fee");
                feePaid = rs.getDouble("fee_paid");
                lateFee = rs.getDouble("late_fee");
                admissionFee = rs.getDouble("admission_fee");
            }
            
            // Get receipts
            PreparedStatement ps2 = conn.prepareStatement("SELECT * FROM fee_receipts WHERE student_id=? ORDER BY payment_date DESC");
            ps2.setInt(1, Integer.parseInt(selectedStudentId));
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
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Fee - School Management System</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link rel="stylesheet" href="style.css">
</head>
<body>
    <div class="main-container">
        <!-- Success/Error Messages -->
        <% if (request.getParameter("success") != null) { %>
            <div class="alert alert-success alert-dismissible fade show" role="alert">
                <i class="fas fa-check-circle me-2"></i><%= request.getParameter("success") %>
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        <% } %>
        <% if (request.getParameter("error") != null) { %>
            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                <i class="fas fa-exclamation-circle me-2"></i><%= request.getParameter("error") %>
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        <% } %>
        <!-- User Header -->
        <div class="user-header">
            <div class="row align-items-center">
                <div class="col-md-2 text-center">
                    <img src="images/<%= session.getAttribute("teacherPhoto") %>" alt="Teacher Photo" 
                         class="rounded-circle" width="80" height="80">
                </div>
                <div class="col-md-8">
                    <h3 class="mb-1">
                        <i class="fas fa-money-bill-wave me-2"></i>
                        Manage Student Fees
                    </h3>
                    <p class="mb-0">
                        <i class="fas fa-chalkboard-teacher me-2"></i><%= session.getAttribute("teacherName") %> | 
                        <i class="fas fa-envelope me-2"></i><%= session.getAttribute("teacherEmail") %>
                    </p>
                </div>
                <div class="col-md-2 text-end">
                    <a href="teacher_dashboard.jsp" class="btn btn-outline-light btn-sm">
                        <i class="fas fa-arrow-left me-1"></i>Back to Dashboard
                    </a>
                </div>
            </div>
        </div>

        <!-- Class and Student Selection -->
        <div class="form-container">
            <form method="get" class="row g-3">
                <div class="col-md-4">
                    <label for="class" class="form-label">
                        <i class="fas fa-graduation-cap me-2"></i>Select Class
                    </label>
                    <select name="class" id="class" class="form-select" onchange="this.form.submit()">
                        <option value="">-- Select a class --</option>
                        <% for (String c : classes) { %>
                            <option value="<%= c %>" <%= c.equals(selectedClass) ? "selected" : "" %>><%= c %></option>
                        <% } %>
                    </select>
                </div>
                <div class="col-md-4">
                    <label for="studentId" class="form-label">
                        <i class="fas fa-user-graduate me-2"></i>Select Student
                    </label>
                    <select name="studentId" id="studentId" class="form-select" onchange="this.form.submit()">
                        <option value="">-- Select a student --</option>
                        <% for (Map<String, Object> stu : students) { %>
                            <option value="<%= stu.get("id") %>" 
                                    <%= String.valueOf(stu.get("id")).equals(selectedStudentId) ? "selected" : "" %>>
                                <%= stu.get("name") %> (Roll: <%= stu.get("roll_no") %>)
                            </option>
                        <% } %>
                    </select>
                </div>
                <div class="col-md-4 d-flex align-items-end">
                    <button type="submit" class="btn btn-primary btn-custom">
                        <i class="fas fa-search me-2"></i>View Details
                    </button>
                </div>
            </form>
        </div>

        <% if (selectedStudentId != null && !selectedStudentId.isEmpty()) { %>
            <!-- Fee Summary -->
            <div class="fee-summary-card">
                <div class="row text-center">
                    <div class="col-md-3">
                        <h6 class="text-white-50">Student</h6>
                        <div class="fee-amount"><%= studentName %></div>
                    </div>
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
                        <div class="fee-amount" style="color: #ff6b6b;">₹<%= String.format("%.2f", totalFee - feePaid) %></div>
                    </div>
                </div>
            </div>

            <!-- Update Fee Form -->
            <div class="form-container">
                <h5 class="mb-3">
                    <i class="fas fa-edit me-2"></i>Update Fee Details
                </h5>
                <form action="UpdateFeeServlet" method="post" class="row g-3">
                    <input type="hidden" name="studentId" value="<%= selectedStudentId %>">
                    <div class="col-md-3">
                        <label for="totalFee" class="form-label">
                            <i class="fas fa-calculator me-2"></i>Total Fee
                        </label>
                        <input type="number" step="0.01" class="form-control" id="totalFee" name="totalFee" 
                               value="<%= totalFee %>" required>
                    </div>
                    <div class="col-md-3">
                        <label for="feePaid" class="form-label">
                            <i class="fas fa-credit-card me-2"></i>Fee Paid
                        </label>
                        <input type="number" step="0.01" class="form-control" id="feePaid" name="feePaid" 
                               value="<%= feePaid %>" required>
                    </div>
                    <div class="col-md-3">
                        <label for="lateFee" class="form-label">
                            <i class="fas fa-exclamation-triangle me-2"></i>Late Fee
                        </label>
                        <input type="number" step="0.01" class="form-control" id="lateFee" name="lateFee" 
                               value="<%= lateFee %>" required>
                    </div>
                    <div class="col-md-3">
                        <label for="admissionFee" class="form-label">
                            <i class="fas fa-graduation-cap me-2"></i>Admission Fee
                        </label>
                        <input type="number" step="0.01" class="form-control" id="admissionFee" name="admissionFee" 
                               value="<%= admissionFee %>" required>
                    </div>
                    <div class="col-12">
                        <button type="submit" class="btn btn-success btn-custom">
                            <i class="fas fa-save me-2"></i>Update Fee Details
                        </button>
                    </div>
                </form>
            </div>

            <!-- Add Fee Receipt Form -->
            <div class="form-container">
                <h5 class="mb-3">
                    <i class="fas fa-plus-circle me-2"></i>Add Fee Receipt
                </h5>
                <form action="AddFeeReceiptServlet" method="post" class="row g-3">
                    <input type="hidden" name="studentId" value="<%= selectedStudentId %>">
                    <input type="hidden" name="class" value="<%= selectedClass %>">
                    <div class="col-md-6">
                        <label for="amount" class="form-label">
                            <i class="fas fa-money-bill me-2"></i>Amount
                        </label>
                        <input type="number" step="0.01" class="form-control" id="amount" name="amount" required>
                    </div>
                    <div class="col-md-6 d-flex align-items-end">
                        <button type="submit" class="btn btn-primary btn-custom">
                            <i class="fas fa-plus me-2"></i>Add Receipt
                        </button>
                    </div>
                </form>
            </div>

            <!-- Receipts List -->
            <div class="table-container">
                <h5 class="mb-3">
                    <i class="fas fa-list me-2"></i>Payment Receipts
                </h5>
                
                <% if (receipts.isEmpty()) { %>
                    <div class="text-center py-5">
                        <i class="fas fa-receipt fa-3x text-muted mb-3"></i>
                        <h5>No receipts found</h5>
                        <p class="text-muted">No payment receipts available for this student.</p>
                    </div>
                <% } else { %>
                    <div class="table-responsive">
                        <table class="table table-hover">
                            <thead class="table-dark">
                                <tr>
                                    <th><i class="fas fa-hashtag me-2"></i>Receipt ID</th>
                                    <th><i class="fas fa-money-bill me-2"></i>Amount</th>
                                    <th><i class="fas fa-calendar me-2"></i>Payment Date</th>
                                    <th><i class="fas fa-file-pdf me-2"></i>Receipt</th>
                                    <th><i class="fas fa-cogs me-2"></i>Actions</th>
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
                                        <td>
                                            <form action="DeleteFeeReceiptServlet" method="post" class="d-inline" 
                                                  onsubmit="return confirm('Are you sure you want to delete this receipt?')">
                                                <input type="hidden" name="receiptId" value="<%= rec.get("id") %>">
                                                <input type="hidden" name="studentId" value="<%= selectedStudentId %>">
                                                <input type="hidden" name="amount" value="<%= rec.get("amount") %>">
                                                <button type="submit" class="btn btn-danger btn-sm">
                                                    <i class="fas fa-trash me-1"></i>Delete
                                                </button>
                                            </form>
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
                                                            <strong>Student Name:</strong> <%= studentName %>
                                                        </div>
                                                        <div class="col-md-6">
                                                            <strong>Class:</strong> 
                                                            <%
                                                                try (Connection conn = util.DBConnection.getConnection()) {
                                                                    PreparedStatement ps = conn.prepareStatement("SELECT class FROM students WHERE id = ?");
                                                                    ps.setString(1, selectedStudentId);
                                                                    ResultSet rs = ps.executeQuery();
                                                                    if (rs.next()) {
                                                                        out.print(rs.getString("class"));
                                                                    } else {
                                                                        out.print("N/A");
                                                                    }
                                                                } catch (Exception e) {
                                                                    out.print("N/A");
                                                                }
                                                            %>
                                                        </div>
                                                    </div>
                                                    
                                                    <div class="row mb-3">
                                                        <div class="col-md-6">
                                                            <strong>Roll No:</strong> 
                                                            <%
                                                                try (Connection conn = util.DBConnection.getConnection()) {
                                                                    PreparedStatement ps = conn.prepareStatement("SELECT roll_no FROM students WHERE id = ?");
                                                                    ps.setString(1, selectedStudentId);
                                                                    ResultSet rs = ps.executeQuery();
                                                                    if (rs.next()) {
                                                                        out.print(rs.getString("roll_no"));
                                                                    }
                                                                } catch (Exception e) {
                                                                    out.print("N/A");
                                                                }
                                                            %>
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
                <% } %>
            </div>
        <% } else { %>
            <div class="table-container">
                <div class="text-center py-5">
                    <i class="fas fa-user-graduate fa-3x text-muted mb-3"></i>
                    <h5>Select a Student</h5>
                    <p class="text-muted">Please select a class and student to manage their fee details.</p>
                </div>
            </div>
        <% } %>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>