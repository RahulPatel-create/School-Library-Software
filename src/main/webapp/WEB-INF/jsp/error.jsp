<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <title>Error - Library System</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css" />
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" />
  <style>
    .error-wrapper {max-width:680px;margin:3rem auto;background:#fff;padding:2rem 2.2rem;border-radius:.8rem;box-shadow:0 4px 18px rgba(0,0,0,.07);}
    h1 {margin:0 0 .75rem 0;font-size:1.6rem;display:flex;align-items:center;gap:.6rem;}
    .code {display:inline-block;background:#2d3748;color:#edf2f7;padding:.25rem .55rem;border-radius:.35rem;font-size:.75rem;letter-spacing:.5px;}
    .details {margin-top:1rem;font-size:.8rem;color:#555;background:#f8f9fa;border:1px solid #e2e8f0;padding:.75rem .9rem;border-radius:.5rem;white-space:pre-wrap;word-break:break-word;}
    .actions {margin-top:1.25rem;display:flex;gap:.75rem;flex-wrap:wrap;}
    a.btn-small {text-decoration:none;padding:.55rem .9rem;background:#667eea;color:#fff;border-radius:.4rem;font-size:.75rem;}
    a.btn-small.secondary {background:#4a5568;}
  </style>
</head>
<body>
  <%@ include file="fragments/nav.jspf" %>
  <div class="error-wrapper fade-in">
    <h1><i class="fas fa-triangle-exclamation" style="color:#e53e3e;"></i> Oops, something went wrong</h1>
    <p>We encountered an unexpected error while processing your request.</p>
    <p>Status: <span class="code">${status}</span>
       <c:if test="${not empty error}"> | Error: <span class="code">${error}</span></c:if>
    </p>
    <c:if test="${not empty message}"><div class="details"><strong>Message:</strong> ${message}</div></c:if>
    <c:if test="${not empty exception}"><div class="details"><strong>Exception:</strong> ${exception}</div></c:if>
    <c:if test="${not empty trace}"><div class="details"><strong>Trace:</strong> ${trace}</div></c:if>
    <div class="actions">
      <a class="btn-small" href="${pageContext.request.contextPath}/">Home</a>
      <a class="btn-small secondary" href="javascript:history.back()">Go Back</a>
      <a class="btn-small" href="${pageContext.request.contextPath}/browse-books">Browse Books</a>
    </div>
  </div>
</body>
</html>