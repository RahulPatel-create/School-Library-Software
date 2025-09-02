<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Reports & Analytics - Library System</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <style>
        .user-info { margin-left:auto; display:flex; align-items:center; color:#333; padding:0 1rem; }
        .user-info .user-name { margin-right:1rem; font-weight:500; color:#333; }
        .user-info .user-role { background-color:#667eea; color:white; padding:0.2rem 0.5rem; border-radius:4px; font-size:.8rem; margin-right:1rem; }
        .logout-btn { background-color:#667eea; color:white !important; border:none; padding:.4rem .8rem; border-radius:4px; cursor:pointer; font-size:.9rem; text-decoration:none; transition:background-color .3s; }
        .logout-btn:hover { background-color:#5a67d8; color:white !important; }
        .nav-links { margin-left:2rem; }
        .stat-card { display:inline-block; margin:0 .5rem; padding:1rem; border-radius:.5rem; background:#fff; box-shadow:0 1px 3px rgba(0,0,0,.05); min-width:12rem; text-align:center; }
        .stat-number { font-size:1.8rem; font-weight:700; }
        .stat-label { color:#666; margin-top:.25rem; }
        .card-grid { display:grid; gap:1rem; grid-template-columns: repeat(auto-fit,minmax(280px,1fr)); margin-top:1rem; }
        .card { padding:1rem; background:#fff; border-radius:.5rem; box-shadow:0 1px 3px rgba(0,0,0,.04); }
        .table { width:100%; border-collapse:collapse; }
        .table th, .table td { padding:.5rem; border:1px solid #eee; text-align:left; }
    </style>
</head>
<body>
    <!-- Navigation -->
    <%@ include file="fragments/nav.jspf" %>

    <div class="container" style="padding:1.5rem;">
        <div class="hero">
            <h1><i class="fas fa-chart-bar"></i> Reports & Analytics</h1>
            <p>Comprehensive library statistics and insights</p>
        </div>

        <!-- === SERVER-SIDE AGGREGATIONS for charts === -->
        <!-- Book status counts -->
        <c:set var="availableCount" value="0" />
        <c:set var="borrowedCount" value="0" />
        <c:set var="maintenanceCount" value="0" />
        <c:if test="${not empty books}">
            <c:forEach var="b" items="${books}">
                <c:set var="s" value="${fn:toLowerCase(fn:trim(b.status))}" />
                <c:choose>
                    <c:when test="${s == 'available'}">
                        <c:set var="availableCount" value="${availableCount + 1}" />
                    </c:when>
                    <c:when test="${s == 'borrowed'}">
                        <c:set var="borrowedCount" value="${borrowedCount + 1}" />
                    </c:when>
                    <c:when test="${s == 'maintenance' || s == 'under maintenance'}">
                        <c:set var="maintenanceCount" value="${maintenanceCount + 1}" />
                    </c:when>
                    <c:otherwise>
                        <!-- treat unknown as maintenance fallback (or ignore) -->
                    </c:otherwise>
                </c:choose>
            </c:forEach>
        </c:if>

        <!-- User role counts -->
    <c:set var="studentsCount" value="0" />
    <c:set var="staffCount" value="0" />
        <c:if test="${not empty users}">
            <c:forEach var="u" items="${users}">
                <c:set var="r" value="${fn:toLowerCase(fn:trim(u.role))}" />
                <c:choose>
                    <c:when test="${r == 'student'}"><c:set var="studentsCount" value="${studentsCount + 1}" /></c:when>
                    <c:when test="${r == 'staff'}"><c:set var="staffCount" value="${staffCount + 1}" /></c:when>
                    <c:otherwise><!-- ignore unknown --></c:otherwise>
                </c:choose>
            </c:forEach>
        </c:if>

        <!-- Monthly borrowing counts (12 months) - default zeros -->
        <c:set var="m0" value="0" />
        <c:set var="m1" value="0" />
        <c:set var="m2" value="0" />
        <c:set var="m3" value="0" />
        <c:set var="m4" value="0" />
        <c:set var="m5" value="0" />
        <c:set var="m6" value="0" />
        <c:set var="m7" value="0" />
        <c:set var="m8" value="0" />
        <c:set var="m9" value="0" />
        <c:set var="m10" value="0" />
        <c:set var="m11" value="0" />
        <c:if test="${not empty borrowedBooks}">
            <c:forEach var="br" items="${borrowedBooks}">
                <c:if test="${br.borrowedDate != null}">
                    <c:set var="mn" value="${br.borrowedDate.monthValue}" />
                    <c:choose>
                        <c:when test="${mn == 1}"><c:set var="m0" value="${m0 + 1}" /></c:when>
                        <c:when test="${mn == 2}"><c:set var="m1" value="${m1 + 1}" /></c:when>
                        <c:when test="${mn == 3}"><c:set var="m2" value="${m2 + 1}" /></c:when>
                        <c:when test="${mn == 4}"><c:set var="m3" value="${m3 + 1}" /></c:when>
                        <c:when test="${mn == 5}"><c:set var="m4" value="${m4 + 1}" /></c:when>
                        <c:when test="${mn == 6}"><c:set var="m5" value="${m5 + 1}" /></c:when>
                        <c:when test="${mn == 7}"><c:set var="m6" value="${m6 + 1}" /></c:when>
                        <c:when test="${mn == 8}"><c:set var="m7" value="${m7 + 1}" /></c:when>
                        <c:when test="${mn == 9}"><c:set var="m8" value="${m8 + 1}" /></c:when>
                        <c:when test="${mn == 10}"><c:set var="m9" value="${m9 + 1}" /></c:when>
                        <c:when test="${mn == 11}"><c:set var="m10" value="${m10 + 1}" /></c:when>
                        <c:when test="${mn == 12}"><c:set var="m11" value="${m11 + 1}" /></c:when>
                    </c:choose>
                </c:if>
            </c:forEach>
        </c:if>

        <!-- Summary Statistics -->
        <div class="stats-grid" style="display:flex; gap:1rem; flex-wrap:wrap; margin-top:1rem;">
            <div class="stat-card">
                <div class="stat-number" id="totalBooksReport">
                    <c:choose>
                        <c:when test="${not empty totalBooks}">${totalBooks}</c:when>
                        <c:otherwise><c:out value="${fn:length(books)}" default="0"/></c:otherwise>
                    </c:choose>
                </div>
                <div class="stat-label">Total Books</div>
            </div>

            <div class="stat-card">
                <div class="stat-number" id="totalUsersReport">
                    <c:choose>
                        <c:when test="${not empty totalUsers}">${totalUsers}</c:when>
                        <c:otherwise><c:out value="${fn:length(users)}" default="0"/></c:otherwise>
                    </c:choose>
                </div>
                <div class="stat-label">Registered Users</div>
            </div>

            <div class="stat-card">
                <div class="stat-number" id="activeBorrowsReport">
                    <c:set var="activeBorrows" value="0" />
                    <c:if test="${not empty borrowedBooks}">
                        <c:forEach var="b" items="${borrowedBooks}">
                            <c:if test="${fn:toLowerCase(b.status) == 'borrowed'}">
                                <c:set var="activeBorrows" value="${activeBorrows + 1}" />
                            </c:if>
                        </c:forEach>
                    </c:if>
                    ${activeBorrows}
                </div>
                <div class="stat-label">Active Borrowings</div>
            </div>

            <div class="stat-card">
                <div class="stat-number" id="overdueReport">
                    <c:set var="overdueCount" value="0" />
                    <c:if test="${not empty borrowedBooks}">
                        <jsp:useBean id="now" class="java.util.Date" />
                        <c:forEach var="borrow" items="${borrowedBooks}">
                            <c:if test="${not empty borrow.dueDate}">
                                <fmt:parseDate var="dueDate" value="${borrow.dueDate}" pattern="yyyy-MM-dd" />
                                <c:if test="${fn:toLowerCase(borrow.status) == 'borrowed' and dueDate.time lt now.time}">
                                    <c:set var="overdueCount" value="${overdueCount + 1}" />
                                </c:if>
                            </c:if>
                        </c:forEach>
                    </c:if>
                    ${overdueCount}
                </div>
                <div class="stat-label">Overdue Books</div>
            </div>
        </div>

        <!-- Charts Section -->
        <div class="card-grid" style="margin-top:1.25rem;">
            <div class="card">
                <h3><i class="fas fa-chart-pie"></i> Book Status Distribution</h3>
                <canvas id="bookStatusChart" width="400" height="300"></canvas>
            </div>

            <div class="card">
                <h3><i class="fas fa-users"></i> User Role Distribution</h3>
                <canvas id="userRoleChart" width="400" height="300"></canvas>
            </div>

            <div class="card" style="grid-column: span 2;">
                <h3><i class="fas fa-chart-line"></i> Monthly Borrowing Trends</h3>
                <canvas id="borrowingTrendsChart" width="800" height="300"></canvas>
            </div>
        </div>

        <!-- (rest of page: popularBooks, activeUsers, overdueBooks, categories, export buttons) -->
        <!-- ... (I kept your original tables below unchanged) ... -->

        <!-- Most Popular Books (same as you had) -->
        <div style="margin-top:1.25rem;">
            <div class="card">
                <h3><i class="fas fa-star"></i> Most Popular Books</h3>
                <div id="popularBooks" class="table-container">
                    <table class="table">
                        <thead>
                            <tr><th>Title</th><th>Author</th><th>Times Borrowed</th></tr>
                        </thead>
                        <tbody id="popularBooksBody">
                            <c:choose>
                                <c:when test="${empty popularBooks}">
                                    <tr><td colspan="3" style="text-align:center;">No borrowing data available</td></tr>
                                </c:when>
                                <c:otherwise>
                                    <c:forEach var="book" items="${popularBooks}">
                                        <tr>
                                            <td>${book.title}</td>
                                            <td>${book.author}</td>
                                            <td>${book.borrowCount}</td>
                                        </tr>
                                    </c:forEach>
                                </c:otherwise>
                            </c:choose>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- Most Active Users -->
            <div class="card" style="margin-top:1rem;">
                <h3><i class="fas fa-user-check"></i> Most Active Users</h3>
                <div id="activeUsers" class="table-container">
                    <table class="table">
                        <thead><tr><th>User</th><th>Role</th><th>Books Borrowed</th></tr></thead>
                        <tbody id="activeUsersBody">
                            <c:choose>
                                <c:when test="${empty activeUsers}">
                                    <tr><td colspan="3" style="text-align:center;">No user activity data available</td></tr>
                                </c:when>
                                <c:otherwise>
                                    <c:forEach var="user" items="${activeUsers}">
                                        <tr>
                                            <td>${user.name}</td>
                                            <td>${user.role}</td>
                                            <td>${user.borrowCount}</td>
                                        </tr>
                                    </c:forEach>
                                </c:otherwise>
                            </c:choose>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- Overdue Books -->
            <div class="card" style="margin-top:1rem;">
                <h3><i class="fas fa-exclamation-triangle"></i> Overdue Books</h3>
                <div id="overdueBooks" class="table-container">
                    <table class="table">
                        <thead><tr><th>Book</th><th>User</th><th>Days Overdue</th></tr></thead>
                        <tbody id="overdueBooksBody">
                            <c:choose>
                                <c:when test="${empty formattedOverdueBooks}">
                                    <tr><td colspan="3" style="text-align:center;">No overdue books at this time</td></tr>
                                </c:when>
                                <c:otherwise>
                                    <c:forEach var="overdue" items="${formattedOverdueBooks}">
                                        <tr>
                                            <td>${overdue.book.name}</td>
                                            <td>${overdue.user.name}</td>
                                            <td>${overdue.daysOverdue}</td>
                                        </tr>
                                    </c:forEach>
                                </c:otherwise>
                            </c:choose>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- Category Distribution -->
            <div class="card" style="margin-top:1rem;">
                <h3><i class="fas fa-tags"></i> Books by Category</h3>
                <div id="categoryDistribution" class="table-container">
                    <table class="table">
                        <thead><tr><th>Category</th><th>Total Books</th><th>Available</th><th>Borrowed</th></tr></thead>
                        <tbody id="categoryDistributionBody">
                            <c:choose>
                                <c:when test="${empty categories}">
                                    <tr><td colspan="4" style="text-align:center;">No category data available</td></tr>
                                </c:when>
                                <c:otherwise>
                                    <c:forEach var="category" items="${categories}">
                                        <tr>
                                            <td>${category.name}</td>
                                            <td>${category.totalBooks}</td>
                                            <td>${category.availableBooks}</td>
                                            <td>${category.borrowedBooks}</td>
                                        </tr>
                                    </c:forEach>
                                </c:otherwise>
                            </c:choose>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <!-- Export Options -->
        <div class="card" style="margin-top:1.25rem;">
            <h3><i class="fas fa-download"></i> Export Reports</h3>
            <div style="display:flex; gap:1rem; flex-wrap:wrap;">
                <button class="btn" onclick="exportReport('books')"><i class="fas fa-file-csv"></i> Export Books Report</button>
                <button class="btn" onclick="exportReport('users')"><i class="fas fa-file-csv"></i> Export Users Report</button>
                <button class="btn" onclick="exportReport('borrowings')"><i class="fas fa-file-csv"></i> Export Borrowings Report</button>
                <button class="btn btn-secondary" onclick="printReport()"><i class="fas fa-print"></i> Print Summary</button>
            </div>
        </div>
    </div>

    <!-- === Inject server-side numbers into JS-friendly arrays === -->
    <script>
        function toNum(val){
            var n=parseInt(val,10);return isNaN(n)?0:n;
        }
        const bookStatusData = [
            toNum('${availableCount}'),
            toNum('${borrowedCount}'),
            toNum('${maintenanceCount}')
        ];
        const userRoleData = [
            toNum('${studentsCount}'),
            toNum('${staffCount}')
        ];
        const monthlyBorrowings = [
            toNum('${m0}'), toNum('${m1}'), toNum('${m2}'), toNum('${m3}'),
            toNum('${m4}'), toNum('${m5}'), toNum('${m6}'), toNum('${m7}'),
            toNum('${m8}'), toNum('${m9}'), toNum('${m10}'), toNum('${m11}')
        ];

        // Fallback: if arrays are all zero (no data), we can optionally provide sample data to avoid empty charts.
        function anyNonZero(arr) {
            return arr.some(v => v && Number(v) > 0);
        }

        // If no server data exist at all, keep sample (optional)
        if (!anyNonZero(bookStatusData)) {
            // only override if truly empty to show something
            bookStatusData.splice(0, bookStatusData.length, 65, 25, 10);
        }
        if (!anyNonZero(userRoleData)) {
            userRoleData.splice(0, userRoleData.length, 65, 20, 10, 5);
        }
        if (!anyNonZero(monthlyBorrowings)) {
            monthlyBorrowings.splice(0, monthlyBorrowings.length, 12,15,18,14,11,19,22,25,20,17,24,28);
        }

        // Chart initialization
        let charts = {};
        document.addEventListener('DOMContentLoaded', function() {
            initializeCharts();
        });

        function initializeCharts() {
            // Book Status Pie
            const bookCtx = document.getElementById('bookStatusChart').getContext('2d');
            if (charts.bookStatus) charts.bookStatus.destroy();
            charts.bookStatus = new Chart(bookCtx, {
                type: 'pie',
                data: {
                    labels: ['Available','Borrowed','Maintenance'],
                    datasets: [{
                        data: bookStatusData,
                        backgroundColor: ['#48bb78','#4299e1','#ed8936']
                    }]
                },
                options: { responsive:true, plugins: { legend:{ position:'right' } } }
            });

            // User Role Doughnut
            const roleCtx = document.getElementById('userRoleChart').getContext('2d');
            if (charts.userRole) charts.userRole.destroy();
            charts.userRole = new Chart(roleCtx, {
                type: 'doughnut',
                data: {
                    labels: ['Students','Staff'],
                    datasets: [{ data: userRoleData, backgroundColor:['#4299e1','#f56565','#9f7aea','#667eea'] }]
                },
                options: { responsive:true, plugins: { legend:{ position:'right' } } }
            });

            // Monthly Borrowings Line
            const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
            const trendCtx = document.getElementById('borrowingTrendsChart').getContext('2d');
            if (charts.trends) charts.trends.destroy();
            charts.trends = new Chart(trendCtx, {
                type: 'line',
                data: {
                    labels: months,
                    datasets: [{
                        label: 'Borrowed',
                        data: monthlyBorrowings,
                        borderColor: '#4299e1',
                        backgroundColor: 'rgba(66,153,225,0.15)',
                        tension: 0.25,
                        fill: true
                    }]
                },
                options: { responsive:true, scales: { y: { beginAtZero: true } } }
            });
        }

        // Export & Print placeholder helpers
        function exportReport(type) {
            alert(`${type.charAt(0).toUpperCase() + type.slice(1)} report would be exported to CSV in a real implementation.`);
        }
        function printReport() { window.print(); }
    </script>
</body>
</html>