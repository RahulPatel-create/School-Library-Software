<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>Browse Books</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css"/>
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css"/>
  <style>
    .book-grid {display:grid; gap:1rem; grid-template-columns:repeat(auto-fill,minmax(220px,1fr));}
    .book-card {background:#fff; padding:1rem; border-radius:.5rem; box-shadow:0 2px 4px rgba(0,0,0,.08); position:relative; display:flex; flex-direction:column;}
    .status {position:absolute; top:.5rem; right:.5rem; padding:.25rem .5rem; border-radius:.25rem; font-size:.7rem; text-transform:uppercase; letter-spacing:.5px;}
    .status.available {background:#198754; color:#fff;}
    .status.borrowed {background:#dc3545; color:#fff;}
    .status.overdue {background:#fd7e14; color:#fff;}
    .search-bar {display:flex; gap:.5rem; margin:1rem 0;}
    .search-bar input {flex:1; padding:.55rem .75rem;}
    .denied {background:#fff3cd; color:#664d03; padding:.75rem 1rem; border:1px solid #ffecb5; border-radius:.5rem; margin-bottom:1rem;}
  </style>
</head>
<body>
  <%@ include file="fragments/nav.jspf" %>

  <div class="container" style="padding:2rem;">
    <h1><i class="fas fa-book-open"></i> Browse Books</h1>
  <p>Explore available books. Management actions are reserved for staff members.</p>

    <c:if test="${accessDenied}">
      <div class="denied"><strong>Access denied:</strong> You tried to open a restricted page.</div>
    </c:if>

    <div class="search-bar">
      <input id="searchInput" type="text" placeholder="Search by title or author..." oninput="filterBooks()" />
      <button onclick="clearSearch()" class="btn">Clear</button>
    </div>

    <div id="booksContainer" class="book-grid">
      <c:forEach var="book" items="${books}">
        <div class="book-card" data-name="${fn:toLowerCase(book.name)}" data-author="${fn:toLowerCase(book.author)}">
          <c:set var="statusLower" value="${fn:toLowerCase(book.status)}" />
          <div class="status ${statusLower}">${book.status}</div>
          <h3 style="margin-top:0;">${book.name}</h3>
          <p style="flex:1; margin:.25rem 0 .5rem 0; font-size:.9rem; color:#555;">by ${book.author}</p>
          <div style="font-size:.8rem; color:#666;">Price: $${book.price}</div>
          <div style="font-size:.8rem; color:#666;">Borrowed For: ${book.borrowedForDays} days</div>
          <c:if test="${statusLower == 'available'}">
            <div style="margin-top:.75rem;">
              <a href="${pageContext.request.contextPath}/borrow-book" class="btn btn-primary" style="padding:.4rem .8rem; font-size:.8rem;">Borrow</a>
            </div>
          </c:if>
        </div>
      </c:forEach>
    </div>

    <c:if test="${empty books}">
      <p>No books found.</p>
    </c:if>
  </div>

  <script>
    function filterBooks(){
      const term = (document.getElementById('searchInput').value||'').toLowerCase().trim();
      const cards = document.querySelectorAll('.book-card');
      cards.forEach(c => {
        const name = c.getAttribute('data-name');
        const author = c.getAttribute('data-author');
        if(!term || name.includes(term) || author.includes(term)){
          c.style.display='flex';
        } else {
          c.style.display='none';
        }
      });
    }
    function clearSearch(){
      document.getElementById('searchInput').value='';
      filterBooks();
    }
  </script>
</body>
</html>
