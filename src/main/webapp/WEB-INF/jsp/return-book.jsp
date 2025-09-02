<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
    <title>Borrowed Books</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        body {
            font-family: Arial, sans-serif;
            background: #f5f5f5;
            margin: 0;
            padding: 20px;
        }
        h2 {
            margin-bottom: 20px;
        }
        table {
            width: 100%;
            border-collapse: collapse;
            background: #fff;
            box-shadow: 0 2px 6px rgba(0,0,0,0.1);
        }
        th, td {
            padding: 12px;
            border: 1px solid #ddd;
            text-align: center;
        }
        th {
            background: #007bff;
            color: #fff;
        }
        .btn {
            padding: 5px 12px;
            border: none;
            border-radius: 4px;
            cursor: pointer;
            background: #007bff;
            color: white;
        }
        .btn:disabled {
            background: #aaa;
            cursor: not-allowed;
        }
        /* Modal styles */
        .modal {
            display: none;
            position: fixed;
            z-index: 9999;
            left: 0; top: 0;
            width: 100%; height: 100%;
            background: rgba(0,0,0,0.6);
            justify-content: center;
            align-items: center;
        }
        .modal-content {
            background: #fff;
            padding: 20px;
            width: 400px;
            border-radius: 8px;
            box-shadow: 0 4px 8px rgba(0,0,0,0.2);
        }
        .modal-header {
            font-size: 18px;
            margin-bottom: 15px;
        }
        .notification {
            padding: 10px;
            border-radius: 5px;
            margin-bottom: 15px;
        }
        .notification.success {
            background: #d4edda;
            color: #155724;
        }
        .notification.error {
            background: #f8d7da;
            color: #721c24;
        }
    </style>
</head>
<body>

<!-- Navigation -->
<%@ include file="fragments/nav.jspf" %>

<h2>Borrowed Books</h2>

<!-- Notification -->
<c:if test="${not empty message}">
    <div class="notification ${type}">
        <c:choose>
            <c:when test="${type eq 'success'}">
                <i class="fas fa-check-circle"></i>
            </c:when>
            <c:otherwise>
                <i class="fas fa-exclamation-circle"></i>
            </c:otherwise>
        </c:choose>
        ${message}
    </div>
</c:if>

<!-- Borrowed Books Table -->
<table>
    <thead>
    <tr>
        <th>ID</th>
        <th>User</th>
        <th>Book</th>
        <th>Borrow Date</th>
        <th>Due Date</th>
        <th>Status</th>
        <th>Action</th>
    </tr>
    </thead>
    <tbody id="borrowedBooksTableBody">
    <c:forEach var="record" items="${borrowedBooks}">
        <tr>
            <td>${record.id}</td>
            <td>${record.user.name}</td>
            <td>${record.book.title}</td>
            <td>${record.borrowDate}</td>
            <td>${record.dueDate}</td>
            <td>${record.status}</td>
            <td>
                <c:choose>
                    <c:when test="${record.status eq 'BORROWED'}">
                        <button class="btn" onclick="returnBook('${record.id}')">
                            <i class="fas fa-undo"></i> Return
                        </button>
                    </c:when>
                    <c:otherwise>
                        <span style="color: #28a745;">
                            <i class="fas fa-check"></i> Returned
                        </span>
                    </c:otherwise>
                </c:choose>
            </td>
        </tr>
    </c:forEach>
    </tbody>
</table>

<!-- Return Book Modal -->
<div id="returnBookModal" class="modal">
    <div class="modal-content">
        <div class="modal-header">Return Book</div>
        <form id="returnBookForm">
            <input type="hidden" id="returnRecordId" name="recordId"/>
            <p><b>Book:</b> <span id="returnBookName"></span></p>
            <p><b>User:</b> <span id="returnBorrowedBy"></span></p>
            <p><b>Borrow Date:</b> <span id="returnBorrowDate"></span></p>
            <p><b>Due Date:</b> <span id="returnDueDate"></span></p>
            <label>Return Date:</label>
            <input type="date" id="returnDate" name="returnDate" required/>
            <br><br>
            <button type="submit" class="btn">Confirm Return</button>
            <button type="button" class="btn" style="background:#6c757d;" onclick="closeReturnModal()">Cancel</button>
        </form>
    </div>
</div>

<script>
    let currentReturnId = null;

    function returnBook(borrowedBookId) {
        currentReturnId = borrowedBookId;

        const rows = document.querySelectorAll('#borrowedBooksTableBody tr');
        let bookTitle = '', userName = '', borrowDate = '', dueDate = '';

        rows.forEach(row => {
            const idCell = row.querySelector('td:first-child');
            if (idCell && idCell.textContent.trim() == borrowedBookId) {
                userName = row.querySelector('td:nth-child(2)').textContent.trim();
                bookTitle = row.querySelector('td:nth-child(3)').textContent.trim();
                borrowDate = row.querySelector('td:nth-child(4)').textContent.trim();
                dueDate = row.querySelector('td:nth-child(5)').textContent.trim();
            }
        });

        document.getElementById('returnRecordId').value = borrowedBookId;
        document.getElementById('returnBookName').textContent = bookTitle;
        document.getElementById('returnBorrowedBy').textContent = userName;
        document.getElementById('returnBorrowDate').textContent = borrowDate;
        document.getElementById('returnDueDate').textContent = dueDate;

        document.getElementById('returnBookModal').style.display = 'flex';
    }

    function closeReturnModal() {
        document.getElementById('returnBookModal').style.display = 'none';
    }

    document.getElementById('returnBookForm').addEventListener('submit', async function(e) {
        e.preventDefault();

        const borrowedBookId = document.getElementById('returnRecordId').value;
        const returnDate = document.getElementById('returnDate').value;

        try {
            const submitBtn = this.querySelector('button[type="submit"]');
            submitBtn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Processing...';
            submitBtn.disabled = true;

            const response = await fetch(`${pageContext.request.contextPath}/api/book-returns/${encodeURIComponent(borrowedBookId)}`, {
                method: 'PUT',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ returnDate })
            });

            if (response.ok) {
                const returnedBook = await response.json();
                updateReturnedBookInTable(returnedBook, borrowedBookId);
                alert('Book returned successfully!');
            } else {
                alert('Error returning book.');
            }
        } catch (error) {
            console.error('Error:', error);
            alert('Error connecting to server.');
        } finally {
            const submitBtn = this.querySelector('button[type="submit"]');
            submitBtn.innerHTML = 'Confirm Return';
            submitBtn.disabled = false;
            closeReturnModal();
        }
    });

    function updateReturnedBookInTable(returnedBook, borrowedBookId) {
        const rows = document.querySelectorAll('#borrowedBooksTableBody tr');
        rows.forEach(row => {
            const idCell = row.querySelector('td:first-child');
            if (idCell && idCell.textContent.trim() == borrowedBookId) {
                row.querySelector('td:nth-child(6)').textContent = returnedBook.status;
                row.querySelector('td:nth-child(7)').innerHTML =
                    '<span style="color: #28a745;"><i class="fas fa-check"></i> Returned</span>';
            }
        });
    }
</script>
</body>
</html>
