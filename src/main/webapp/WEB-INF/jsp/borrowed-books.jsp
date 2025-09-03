<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>

<%-- Add custom function for formatting dates in JSP --%>
<%!
    public String formatDateString(String dateStr) {
        if (dateStr == null || dateStr.trim().isEmpty()) {
            return "-";
        }
        try {
            java.text.SimpleDateFormat inputFormat = new java.text.SimpleDateFormat("yyyy-MM-dd");
            java.text.SimpleDateFormat outputFormat = new java.text.SimpleDateFormat("dd/MM/yyyy");
            java.util.Date date = inputFormat.parse(dateStr);
            return outputFormat.format(date);
        } catch (Exception e) {
            return dateStr;
        }
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Borrowed Books - Library System</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <meta name="contextPath" content="${pageContext.request.contextPath}" />
    <style>
        .user-info {
            margin-left: auto;
            display: flex;
            align-items: center;
            color: #333;
            padding: 0 1rem;
        }
        
        .user-info .user-name {
            margin-right: 1rem;
            font-weight: 500;
            color: #333;
        }
        
        .user-info .user-role {
            background-color: #667eea;
            color: white;
            padding: 0.2rem 0.5rem;
            border-radius: 4px;
            font-size: 0.8rem;
            margin-right: 1rem;
        }
        
        .logout-btn {
            background-color: #667eea;
            color: white !important;
            border: none;
            padding: 0.4rem 0.8rem;
            border-radius: 4px;
            cursor: pointer;
            font-size: 0.9rem;
            text-decoration: none;
            transition: background-color 0.3s;
        }
        
        .logout-btn:hover {
            background-color: #5a67d8;
            color: white !important;
        }
        
        .nav-links {
            margin-left: 2rem;
        }
        
        .badge {
            padding: 0.25rem 0.5rem;
            border-radius: 0.25rem;
            font-size: 0.8rem;
            font-weight: bold;
        }
        
        .badge-borrowed {
            background-color: #4299e1;
            color: white;
        }
        
        .badge-returned {
            background-color: #48bb78;
            color: white;
        }
        
        .badge-overdue {
            background-color: #f56565;
            color: white;
        }
        
        .overdue-row {
            background-color: rgba(245, 87, 108, 0.1);
        }
        
        /* Notification styles */
        .notification {
            position: fixed;
            top: 20px;
            right: 20px;
            padding: 15px;
            border-radius: 4px;
            box-shadow: 0 4px 6px rgba(0,0,0,0.1);
            z-index: 9999;
            transition: all 0.3s ease;
            transform: translateX(120%);
            max-width: 350px;
            background-color: white;
            border-left: 4px solid #4299e1;
        }
        
        .notification.show {
            transform: translateX(0);
        }
        
        .notification.success {
            border-left-color: #48bb78;
        }
        
        .notification.error {
            border-left-color: #f56565;
        }
        
        .notification-content {
            display: flex;
            align-items: center;
        }
        
        .notification-content i {
            margin-right: 10px;
            font-size: 1.25rem;
        }
        
        .notification.success i {
            color: #48bb78;
        }
        
        .notification.error i {
            color: #f56565;
        }
    </style>
</head>
<body>
    <!-- Navigation -->
    <%@ include file="fragments/nav.jspf" %>

    <div class="container">
        <div class="hero">
            <h1><i class="fas fa-exchange-alt"></i> Borrowed Books</h1>
            <p>
                <c:choose>
                    <c:when test="${isStaffView}">Track and manage all borrow records.</c:when>
                    <c:otherwise>Your current and past borrowed books.</c:otherwise>
                </c:choose>
            </p>
            <c:if test="${param.forbidden eq 'true'}">
                <div style="background:#f56565;color:#fff;padding:0.75rem 1rem;border-radius:4px;margin-top:1rem;">
                    <i class="fas fa-ban"></i> You don't have permission to perform that action.
                </div>
            </c:if>
        </div>

        <!-- Status Filter Cards -->
    <div class="card-grid" style="grid-template-columns: repeat(auto-fit, minmax(180px, 1fr)); margin: 2rem 0;">
            <div class="card" style="text-align: center; padding: 1rem; cursor: pointer;" onclick="filterByStatus('all')">
                <div class="card-icon" style="font-size: 2rem;"><i class="fas fa-list"></i></div>
                <h4>All Records</h4>
                <span id="allRecordsCount">
                    <c:choose>
                        <c:when test="${not empty borrowedBooks}">${fn:length(borrowedBooks)}</c:when>
                        <c:otherwise>0</c:otherwise>
                    </c:choose>
                </span>
            </div>
            <div class="card" style="text-align: center; padding: 1rem; cursor: pointer;" onclick="filterByStatus('BORROWED')">
                <div class="card-icon" style="font-size: 2rem;"><i class="fas fa-hand-holding"></i></div>
                <h4>Currently Borrowed</h4>
                <span id="borrowedCount">
                    <c:set var="borrowedCount" value="0" />
                    <c:forEach var="record" items="${borrowedBooks}">
                        <c:if test="${record.status eq 'BORROWED'}">
                            <c:set var="borrowedCount" value="${borrowedCount + 1}" />
                        </c:if>
                    </c:forEach>
                    ${borrowedCount}
                </span>
            </div>
            <div class="card" style="text-align: center; padding: 1rem; cursor: pointer;" onclick="filterByStatus('OVERDUE')">
                <div class="card-icon" style="font-size: 2rem; color: #f5576c;"><i class="fas fa-exclamation-triangle"></i></div>
                <h4>Overdue</h4>
                <span id="overdueCount">
                    <c:set var="overdueCount" value="0" />
                    <c:forEach var="record" items="${borrowedBooks}">
                        <jsp:useBean id="now" class="java.util.Date" />
                        <fmt:parseDate var="dueDate" value="${record.dueDate}" pattern="yyyy-MM-dd" />
                        <c:if test="${record.status eq 'BORROWED' and dueDate.time lt now.time}">
                            <c:set var="overdueCount" value="${overdueCount + 1}" />
                        </c:if>
                    </c:forEach>
                    ${overdueCount}
                </span>
            </div>
            <div class="card" style="text-align: center; padding: 1rem; cursor: pointer;" onclick="filterByStatus('RETURNED')">
                <div class="card-icon" style="font-size: 2rem; color: #28a745;"><i class="fas fa-check-circle"></i></div>
                <h4>Returned</h4>
                <span id="returnedCount">
                    <c:set var="returnedCount" value="0" />
                    <c:forEach var="record" items="${borrowedBooks}">
                        <c:if test="${record.status eq 'RETURNED'}">
                            <c:set var="returnedCount" value="${returnedCount + 1}" />
                        </c:if>
                    </c:forEach>
                    ${returnedCount}
                </span>
            </div>
        </div>

        <!-- Quick Actions -->
        <c:if test="${isStaffView}">
            <div class="card">
                <h3><i class="fas fa-bolt"></i> Quick Actions</h3>
                <div style="display: flex; gap: 1rem; flex-wrap: wrap; margin-top: 1rem;">
                    <a href="${pageContext.request.contextPath}/borrow-book" class="btn">
                        <i class="fas fa-hand-holding"></i> Borrow Book
                    </a>
                    <!-- Removed obsolete Return Book quick action (handled inline now) -->
                    <button class="btn btn-secondary" onclick="filterByStatus('OVERDUE')">
                        <i class="fas fa-exclamation-triangle"></i> View Overdue
                    </button>
                </div>
            </div>
        </c:if>

        <!-- Search -->
        <div class="search-container">
            <input type="text" id="searchBorrowedBooks" class="search-input" placeholder="Search by user name, book title, or ID...">
            <button class="search-btn"><i class="fas fa-search"></i></button>
        </div>

        <!-- Borrowed Books Table -->
        <div class="table-container">
            <table class="table" id="borrowedBooksTable">
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>User</th>
                        <th>Book</th>
                        <th>Borrow Date</th>
                        <th>Due Date</th>
                        <th>Return Date</th>
                        <th>Status</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody id="borrowedBooksTableBody">
                    <c:choose>
                        <c:when test="${empty borrowedBooks}">
                            <tr><td colspan="8" style="text-align:center;">No borrowed records found.</td></tr>
                        </c:when>
                        <c:otherwise>
                            <!-- Display actual borrowed books data -->
                            <c:forEach var="record" items="${borrowedBooks}">
                                <!-- Check overdue using LocalDate -->
                                <c:set var="isOverdue" value="${record.status eq 'BORROWED' and record.dueDate lt java.time.LocalDate.now()}" />

                                <tr class="${isOverdue ? 'overdue-row' : ''}">
                                    <td>${record.id}</td>
                                    <td>${record.user.name}</td>
                                    <td>${record.book.name}</td> <!-- use 'name' if that is your book field -->
                                    <td>${record.borrowedDateStr}</td>
                                    <td>${record.dueDateStr}</td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${not empty record.returnDateStr}">
                                                ${record.returnDateStr}
                                            </c:when>
                                            <c:otherwise>-</c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${record.status eq 'RETURNED'}">
                                                <span class="badge badge-returned">RETURNED</span>
                                            </c:when>
                                            <c:when test="${isOverdue}">
                                                <span class="badge badge-overdue">OVERDUE</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge badge-borrowed">BORROWED</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${record.status eq 'BORROWED'}">
                                                <button class="btn btn-return" data-id="${record.id}" style="padding: 5px 10px; margin-right: 5px;">
                                                    <i class="fas fa-undo"></i> Return
                                                </button>
                                            </c:when>
                                            <c:when test="${record.status ne 'BORROWED'}">
                                                <span style="color: #28a745; margin-right: 5px;"><i class="fas fa-check"></i> Returned</span>
                                            </c:when>
                                            <c:otherwise>
                                                <!-- Student view borrowed but not returned: no return button -->
                                            </c:otherwise>
                                            </c:choose>
                                            <c:if test="${isStaffView}">
                                                <button class="btn btn-edit" data-id="${record.id}" style="padding: 5px 10px; margin-right: 5px;">
                                                    <i class="fas fa-edit"></i>
                                                </button>
                                                <button class="btn btn-delete" data-id="${record.id}" style="padding: 5px 10px;">
                                                    <i class="fas fa-trash"></i>
                                                </button>
                                            </c:if>
                                    </td>
                                </tr>
                            </c:forEach>
                        </c:otherwise>
                    </c:choose>
                </tbody>
            </table>
        </div>
    </div>

    <!-- Return Book Modal -->
    <div id="returnBookModal" style="display: none; position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(0,0,0,0.8); z-index: 2000;">
        <div class="form-container" style="position: absolute; top: 50%; left: 50%; transform: translate(-50%, -50%); max-width: 500px; width: 90%;">
            <h3><i class="fas fa-undo"></i> Return Book</h3>
            <form id="returnBookForm">
                <input type="hidden" id="returnRecordId">
                
                <div class="form-group">
                    <label>Book Name</label>
                    <p id="returnBookName" style="font-size: 1.1rem; font-weight: bold;"></p>
                </div>
                
                <div class="form-group">
                    <label>Borrowed By</label>
                    <p id="returnBorrowedBy" style="font-size: 1.1rem;"></p>
                </div>
                
                <div class="form-group">
                    <label>Borrow Date</label>
                    <p id="returnBorrowDate"></p>
                </div>
                
                <div class="form-group">
                    <label>Due Date</label>
                    <p id="returnDueDate"></p>
                </div>
                
                <div class="form-group">
                    <label for="returnDate">Return Date</label>
                    <input type="date" id="returnDate" class="form-control" required>
                </div>
                
                <div style="display: flex; gap: 1rem; margin-top: 1rem;">
                    <button type="submit" class="btn">Confirm Return</button>
                    <button type="button" class="btn btn-secondary" id="cancelReturnBtn">Cancel</button>
                </div>
            </form>
        </div>
    </div>

    <!-- Edit Borrowed Record Modal -->
    <div id="editBorrowedRecordModal" style="display: none; position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(0,0,0,0.8); z-index: 2000;">
        <div class="form-container" style="position: absolute; top: 50%; left: 50%; transform: translate(-50%, -50%); max-width: 500px; width: 90%;">
            <h3><i class="fas fa-edit"></i> Edit Borrowed Record</h3>
            <form id="editBorrowedRecordForm">
                <input type="hidden" id="editRecordId">
                
                <div class="form-group">
                    <label for="editBookSelect">Book</label>
                    <select id="editBookSelect" class="form-control" required>
                        <!-- Books will be loaded dynamically -->
                    </select>
                </div>
                
                <div class="form-group">
                    <label for="editUserSelect">Borrower</label>
                    <select id="editUserSelect" class="form-control" required>
                        <!-- Users will be loaded dynamically -->
                    </select>
                </div>
                
                <div class="form-group">
                    <label for="editBorrowDate">Borrow Date</label>
                    <input type="date" id="editBorrowDate" class="form-control" required>
                </div>
                
                <div class="form-group">
                    <label for="editDueDate">Due Date</label>
                    <input type="date" id="editDueDate" class="form-control" required>
                </div>
                
                <div class="form-group">
                    <label for="editReturnDate">Return Date</label>
                    <input type="date" id="editReturnDate" class="form-control">
                    <small>Leave empty if not returned yet</small>
                </div>
                
                <div class="form-group">
                    <label for="editStatus">Status</label>
                    <select id="editStatus" class="form-control" required>
                        <option value="BORROWED">Borrowed</option>
                        <option value="RETURNED">Returned</option>
                    </select>
                </div>
                
                <div style="display: flex; gap: 1rem; margin-top: 1rem;">
                    <button type="submit" class="btn">Update Record</button>
                    <button type="button" class="btn btn-secondary" onclick="closeEditBorrowedRecordModal()">Cancel</button>
                </div>
            </form>
        </div>
    </div>

    <script>
        // Provide context and role flag to JS
        const contextPath='${pageContext.request.contextPath}';
        const staffViewFlag = "${isStaffView}";
    </script>
    <script src="${pageContext.request.contextPath}/js/borrowed-books-fix.js"></script>
</body>
</html>