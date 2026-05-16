<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page session="true" %>
<%
    // Clear all session attributes
    session.removeAttribute("studentId");
    session.removeAttribute("name");
    session.removeAttribute("className");
    session.removeAttribute("roll_no");
    session.removeAttribute("photo");
    session.removeAttribute("teacherId");
    session.removeAttribute("teacherName");
    session.removeAttribute("teacherEmail");
    session.removeAttribute("teacherPhoto");
    
    // Invalidate the session completely
    session.invalidate();
    
    // Redirect to home page
    response.sendRedirect("index.jsp");
%> 