<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Student Dashboard - Library System</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css" />
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" />
  <style>
    .quick-cards {display:grid; gap:1rem; grid-template-columns:repeat(auto-fit,minmax(230px,1fr)); margin-top:1.5rem;}
    .qcard {background:#fff; padding:1rem; border-radius:.6rem; box-shadow:0 2px 5px rgba(0,0,0,.08); position:relative; overflow:hidden; display:flex; flex-direction:column;}
    .qcard h3 {margin:.2rem 0 .5rem 0; font-size:1.05rem;}
    .qcard p {flex:1; font-size:.8rem; color:#555;}
    .qcard a.btn {margin-top:.6rem; align-self:flex-start;}
    .section {margin-top:2rem;}
    .empty {font-size:.85rem; color:#777;}
    .borrow-list {list-style:none; padding:0; margin:0;}
    .borrow-list li {background:#f8f9fa; margin-bottom:.5rem; padding:.6rem .7rem; border-radius:.4rem; display:flex; justify-content:space-between; align-items:center; font-size:.85rem;}
    .due-soon {color:#b35c00; font-weight:600;}
    .overdue {color:#b00020; font-weight:600;}
    .badge-role {background:#667eea; color:#fff; padding:.15rem .5rem; border-radius:.4rem; font-size:.65rem; margin-left:.4rem; letter-spacing:.5px;}
  </style>
</head>
<body>
  <%@ include file="fragments/nav.jspf" %>
  <div class="container" style="padding:1.5rem;">
    <div class="hero" style="margin-bottom:1.2rem;">
      <h1 style="margin:0 0 .4rem 0;"><i class="fas fa-user-graduate"></i> Student Dashboard</h1>
      <p style="margin:0;">Welcome <strong>${sessionScope.userName}</strong><span class="badge-role">STUDENT</span>. Your personalized library overview.</p>
    </div>

    <!-- Quick Actions -->
    <div class="quick-cards">
      <div class="qcard">
        <h3><i class="fas fa-book-open"></i> Browse Catalog</h3>
        <p>Explore all available books and find your next read.</p>
  <a class="btn" href="${pageContext.request.contextPath}/find-book">Find Book</a>
      </div>
      <div class="qcard">
        <h3><i class="fas fa-list"></i> My Borrowed Books</h3>
        <p>View books you currently have and their due dates.</p>
        <a class="btn" href="${pageContext.request.contextPath}/borrowed-books">View Borrowed</a>
      </div>
      <div class="qcard">
        <h3><i class="fas fa-id-badge"></i> My Profile</h3>
        <p>Review or update your profile information.</p>
        <a class="btn" href="${pageContext.request.contextPath}/profile">Profile</a>
      </div>
  <!-- Removed obsolete Return Book card -->
    </div>

    <!-- Current Borrowings Summary (populated by controller) -->
    <div class="section">
      <h2 style="font-size:1.1rem; margin-bottom:.6rem;"><i class="fas fa-exchange-alt"></i> Current Borrowings</h2>
      <c:choose>
        <c:when test="${not empty currentBorrowings}">
          <ul class="borrow-list">
            <c:forEach var="bb" items="${currentBorrowings}">
              <c:set var="statusClass" value="" />
              <c:if test="${bb.overdue}"><c:set var="statusClass" value="overdue" /></c:if>
              <c:if test="${bb.dueSoon and not bb.overdue}"><c:set var="statusClass" value="due-soon" /></c:if>
              <li>
                <span><strong>${bb.bookTitle}</strong> &mdash; due ${bb.dueDate}</span>
                <span class="${statusClass}">
                  <c:if test="${bb.overdue}">OVERDUE (${bb.daysOverdue}d)</c:if>
                  <c:if test="${bb.dueSoon and not bb.overdue}">Due Soon</c:if>
                  <c:if test="${!bb.overdue and !bb.dueSoon}">On Time</c:if>
                </span>
              </li>
            </c:forEach>
          </ul>
        </c:when>
        <c:otherwise>
          <div class="empty">You have no active borrowings.</div>
        </c:otherwise>
      </c:choose>
    </div>

    <!-- Recommendations (simple placeholder / future enhancement) -->
    <div class="section">
      <h2 style="font-size:1.1rem; margin-bottom:.6rem;"><i class="fas fa-lightbulb"></i> Suggestions</h2>
      <c:choose>
        <c:when test="${not empty suggestedBooks}">
          <ul class="borrow-list">
            <c:forEach var="s" items="${suggestedBooks}">
              <li><span><strong>${s.title}</strong> by ${s.author}</span><span>${s.status}</span></li>
            </c:forEach>
          </ul>
        </c:when>
        <c:otherwise>
          <div class="empty">Browse books to see personalized suggestions later.</div>
        </c:otherwise>
      </c:choose>
    </div>
  </div>
</body>
</html>
