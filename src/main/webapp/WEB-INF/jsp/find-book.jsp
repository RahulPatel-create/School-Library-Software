<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Find Book - Library System</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        .search-bar { display:flex; flex-wrap:wrap; gap:.5rem; margin:1rem 0; }
        .search-bar input { flex:1 1 220px; }
        .cards-grid { display:grid; grid-template-columns: repeat(auto-fill,minmax(220px,1fr)); gap:1rem; }
        .book-card { background:var(--card-bg,#fff); border:1px solid var(--border,#ddd); padding:0.85rem 0.85rem 1rem; border-radius:8px; position:relative; display:flex; flex-direction:column; box-shadow:var(--elev-low,0 1px 2px rgba(0,0,0,.06)); transition:transform .15s, box-shadow .15s; }
        .book-card:hover { transform:translateY(-3px); box-shadow:0 4px 14px rgba(0,0,0,.12); }
    .cover-wrap { width:100%; aspect-ratio:3/4; background:#f5f5f5; border:1px solid var(--border,#ddd); border-radius:6px; margin:-0.25rem 0 .6rem; overflow:hidden; display:flex; align-items:center; justify-content:center; position:relative; }
    .cover-wrap img { width:100%; height:100%; object-fit:cover; display:block; }
    .cover-fallback { font-size:2.2rem; font-weight:600; color:#666; letter-spacing:1px; }
        .book-title { font-size:1rem; font-weight:600; line-height:1.2; margin:0 0 .35rem; }
        .book-author { font-size:.8rem; color:var(--text-dim,#555); margin-bottom:.5rem; }
        .badges { margin-bottom:.6rem; }
        .book-actions { margin-top:auto; display:flex; gap:.5rem; }
        .borrow-btn { flex:1; background:var(--accent,#2563eb); color:#fff; border:none; padding:.5rem .6rem; border-radius:4px; cursor:pointer; font-size:.8rem; font-weight:600; letter-spacing:.5px; display:inline-flex; align-items:center; gap:.35rem; justify-content:center; }
        .borrow-btn[disabled] { opacity:.55; cursor:not-allowed; background:var(--border,#888); }
        .sort-select { min-width:140px; }
        .status-msg { font-size:.75rem; margin-top:.35rem; }
        .hidden { display:none !important; }
    </style>
</head>
<body>
<%@ include file="fragments/nav.jspf" %>
<div class="container">
    <div class="hero">
        <h1><i class="fas fa-search"></i> Find a Book</h1>
        <p>Browse available books and view their details.</p>
    </div>
    <div class="card" id="booksCard">
        <p style="margin-top:0;font-size:.85rem; color:#555;">Showing <strong id="countAvail">${fn:length(books)}</strong> available book(s).</p>
        <div class="search-bar">
            <input type="text" id="bookFilter" class="search-input" placeholder="Search by title or author..." oninput="applyFiltersAndSort()" />
            <select id="sortSelect" class="sort-select" onchange="applyFiltersAndSort()">
                <option value="titleAsc">Title A-Z</option>
                <option value="titleDesc">Title Z-A</option>
                <option value="authorAsc">Author A-Z</option>
                <option value="authorDesc">Author Z-A</option>
            </select>
            <button class="search-btn" onclick="applyFiltersAndSort()"><i class="fas fa-sort"></i></button>
        </div>
        <div id="cards" class="cards-grid">
            <c:forEach var="b" items="${books}">
                <div class="book-card" data-title="${fn:toLowerCase(b.name)}" data-author="${fn:toLowerCase(b.author)}" data-book-id="${b.id}">
                    <div class="cover-wrap">
                        <c:choose>
                            <c:when test="${not empty b.coverUrl}">
                                <img src="${b.coverUrl}" alt="${fn:escapeXml(b.name)} cover" loading="lazy" />
                            </c:when>
                            <c:otherwise>
                                <div class="cover-fallback" aria-label="No cover available">${fn:substring(b.name,0,1)}</div>
                            </c:otherwise>
                        </c:choose>
                    </div>
                    <div class="book-title" title="${b.name}">${b.name}</div>
                    <div class="book-author"><i class="fas fa-user-pen"></i> <c:out value="${b.author}" default="Unknown"/></div>
                    <div class="badges">
                        <c:choose>
                            <c:when test="${b.status eq 'available'}"><span class="badge badge-available">Available</span></c:when>
                            <c:otherwise><span class="badge badge-borrowed">Borrowed</span></c:otherwise>
                        </c:choose>
                    </div>
                    <div class="book-actions">
                        <button class="borrow-btn" <c:if test="${b.status ne 'available'}">disabled</c:if> onclick="borrowSelf(this)" aria-label="Borrow ${b.name}"><i class="fas fa-book-medical"></i> Borrow</button>
                    </div>
                    <div class="status-msg hidden"></div>
                </div>
            </c:forEach>
            <c:if test="${empty books}">
                <div style="grid-column:1 / -1; text-align:center;">No available books.</div>
            </c:if>
        </div>
    </div>
    <div style="margin-top:2rem;">
        <a href="${pageContext.request.contextPath}/borrowed-books" class="btn"><i class="fas fa-exchange-alt"></i> My Borrowed Books</a>
    </div>
</div>
<script>
const CTX = '${pageContext.request.contextPath}';
function borrowSelf(btn){
    const card = btn.closest('.book-card');
    const bookId = card?.getAttribute('data-book-id');
    const msg = card.querySelector('.status-msg');
    if(!bookId){
        msg.textContent='Missing book id.'; msg.classList.remove('hidden'); msg.style.color='var(--danger,#b91c1c)';
        return;
    }
    let raw = prompt('How many days would you like to borrow this book? (1-60)', '14');
    if(raw===null) return; // cancelled
    raw = raw.trim();
    raw = raw.replace(/[^0-9]/g,''); // strip non-digits (handles accidental :1 input)
    let days = parseInt(raw,10);
    if(isNaN(days)){ msg.textContent='Invalid number of days.'; msg.classList.remove('hidden'); msg.style.color='var(--danger,#b91c1c)'; return; }
    if(days<1) days=1; if(days>60) days=60;
    btn.disabled = true; const originalHtml = btn.innerHTML; btn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Borrowing';
    const url = CTX + '/api/self/borrow?bookId=' + encodeURIComponent(bookId) + '&borrowDays=' + days;
    fetch(url, {method:'POST', headers:{'X-Requested-With':'XMLHttpRequest'}})
        .then(r=>{ if(r.status===201) return r.json(); if(r.status===409) throw new Error('Already borrowed'); if(r.status===404) throw new Error('Book not found'); if(r.status===401) throw new Error('Login required'); throw new Error('Error '+r.status); })
        .then(data=>{
                card.querySelector('.badge-available')?.classList.remove('badge-available');
                const badges = card.querySelector('.badges');
                badges.innerHTML = '<span class="badge badge-borrowed">Borrowed</span>';
                btn.innerHTML = '<i class="fas fa-check"></i> Borrowed';
                msg.textContent = 'Due: '+ (data.dueDate || '');
                msg.classList.remove('hidden');
                msg.style.color='var(--text-dim,#555)';
        })
        .catch(err=>{
                btn.disabled = false; btn.innerHTML = originalHtml;
                msg.textContent = err.message;
                msg.classList.remove('hidden');
                msg.style.color = 'var(--danger,#b91c1c)';
        });
}

function applyFiltersAndSort(){
    const term = document.getElementById('bookFilter').value.toLowerCase();
    const sortVal = document.getElementById('sortSelect').value;
    const cards = Array.from(document.querySelectorAll('#cards .book-card'));
    let visible=0;
    cards.forEach(c=>{
        const title = c.getAttribute('data-title');
        const author = c.getAttribute('data-author');
        const show = (!term || title.includes(term) || author.includes(term));
        c.style.display = show? '' : 'none';
        if(show) visible++;
    });
    // sort only visible ones
    const container = document.getElementById('cards');
    const sorter = (a,b)=>{
        const ta=a.getAttribute('data-title');
        const tb=b.getAttribute('data-title');
        const aa=a.getAttribute('data-author')||'';
        const ab=b.getAttribute('data-author')||'';
        switch(sortVal){
            case 'titleDesc': return tb.localeCompare(ta);
            case 'authorAsc': return aa.localeCompare(ab);
            case 'authorDesc': return ab.localeCompare(aa);
            case 'titleAsc': default: return ta.localeCompare(tb);
        }
    };
    const visibleCards = cards.filter(c=>c.style.display!=='none').sort(sorter);
    visibleCards.forEach(c=>container.appendChild(c));
    document.getElementById('countAvail').innerText = visible;
}
// initial sort to normalize
applyFiltersAndSort();
</script>
</body>
</html>