/**
 * Fix for SchoolLibrarySoftware borrowed-books.jsp
 * Handles Return, Edit, Delete, Filter, Search, and Modal
 */

window.addEventListener('load', function () {
    console.log('DOM fully loaded - initializing button handlers');

    // ====== BUTTON HANDLERS ======

    // Return
    document.querySelectorAll('.btn-return').forEach(button => {
        button.addEventListener('click', function (e) {
            e.preventDefault();
            const id = this.getAttribute('data-id');
            console.log('Return button clicked for ID:', id);
            returnBook(id);
        });
    });

    // Edit
    document.querySelectorAll('.btn-edit').forEach(button => {
        button.addEventListener('click', function (e) {
            e.preventDefault();
            const id = this.getAttribute('data-id');
            console.log('Edit button clicked for ID:', id);
            editBorrowedRecord(id);
        });
    });

    // Delete
    document.querySelectorAll('.btn-delete').forEach(button => {
        button.addEventListener('click', function (e) {
            e.preventDefault();
            const id = this.getAttribute('data-id');
            console.log('Delete button clicked for ID:', id);
            deleteBorrowedRecord(id);
        });
    });

    // Filter buttons
    const filterAllBtn = document.querySelector('.card[onclick="filterByStatus(\'all\')"]');
    if (filterAllBtn) {
        filterAllBtn.removeAttribute('onclick');
        filterAllBtn.addEventListener('click', function() {
            filterByStatus('all');
        });
    }
    
    const filterBorrowedBtn = document.querySelector('.card[onclick="filterByStatus(\'BORROWED\')"]');
    if (filterBorrowedBtn) {
        filterBorrowedBtn.removeAttribute('onclick');
        filterBorrowedBtn.addEventListener('click', function() {
            filterByStatus('BORROWED');
        });
    }
    
    const filterOverdueBtn = document.querySelector('.card[onclick="filterByStatus(\'OVERDUE\')"]');
    if (filterOverdueBtn) {
        filterOverdueBtn.removeAttribute('onclick');
        filterOverdueBtn.addEventListener('click', function() {
            filterByStatus('OVERDUE');
        });
    }
    
    const filterReturnedBtn = document.querySelector('.card[onclick="filterByStatus(\'RETURNED\')"]');
    if (filterReturnedBtn) {
        filterReturnedBtn.removeAttribute('onclick');
        filterReturnedBtn.addEventListener('click', function() {
            filterByStatus('RETURNED');
        });
    }
    
    // View overdue button
    const viewOverdueBtn = document.querySelector('.btn-secondary[onclick="filterByStatus(\'OVERDUE\')"]');
    if (viewOverdueBtn) {
        viewOverdueBtn.removeAttribute('onclick');
        viewOverdueBtn.addEventListener('click', function() {
            filterByStatus('OVERDUE');
        });
    }

    // ====== MODAL + FORM ======
    const returnForm = document.getElementById('returnBookForm');
    if (returnForm) {
        returnForm.addEventListener('submit', handleReturnBook);
    }

    const cancelReturnBtn = document.getElementById('cancelReturnBtn');
    if (cancelReturnBtn) {
        cancelReturnBtn.addEventListener('click', closeReturnModal);
    }

    const returnModal = document.getElementById('returnBookModal');
    if (returnModal) {
        returnModal.addEventListener('click', function (e) {
            if (e.target === this) closeReturnModal();
        });
    }

    const returnDateInput = document.getElementById('returnDate');
    if (returnDateInput) {
        const today = new Date();
        returnDateInput.value = today.toISOString().split('T')[0];
    }

    // ====== SEARCH ======
    const searchInput = document.getElementById('searchBorrowedBooks');
    if (searchInput) {
        searchInput.addEventListener('input', searchBorrowedBooks);
    }
    const searchBtn = document.querySelector('.search-btn');
    if (searchBtn) {
        searchBtn.addEventListener('click', searchBorrowedBooks);
    }

    console.log('All button handlers initialized');
});

// ====== FUNCTIONS ======

// Return a book (open modal or send API call)
function returnBook(id) {
    console.log("Returning book with ID:", id);

    // Find the book details from the table
    const rows = document.querySelectorAll('#borrowedBooksTableBody tr');
    let bookTitle = '';
    let userName = '';
    let borrowDate = '';
    let dueDate = '';
    
    rows.forEach(row => {
        const idCell = row.querySelector('td:first-child');
        if (idCell && idCell.textContent.trim() == id) {
            bookTitle = row.querySelector('td:nth-child(3)').textContent.trim();
            userName = row.querySelector('td:nth-child(2)').textContent.trim();
            borrowDate = row.querySelector('td:nth-child(4)').textContent.trim();
            dueDate = row.querySelector('td:nth-child(5)').textContent.trim();
        }
    });

    // If modal exists, open it & populate fields
    const modal = document.getElementById('returnBookModal');
    const bookIdInput = document.getElementById('returnRecordId');
    
    if (modal && bookIdInput) {
        // Populate the modal
        bookIdInput.value = id;
        document.getElementById('returnBookName').textContent = bookTitle;
        document.getElementById('returnBorrowedBy').textContent = userName;
        document.getElementById('returnBorrowDate').textContent = borrowDate;
        document.getElementById('returnDueDate').textContent = dueDate;
        
        // Show the modal
        modal.style.display = 'block';
    } else {
        // If no modal, fallback: call API directly
        const contextPath = document.querySelector('meta[name="contextPath"]')?.content || '';
        const staffMode = (typeof isStaffView === 'boolean') ? isStaffView : (String(isStaffView).toLowerCase()==='true');
        const staffEndpoint = `${contextPath}/api/borrowed-books/return/${id}`;
        const selfEndpoint = `${contextPath}/api/self/return/${id}`;
        const tryReturn = (url, attemptedStaff) => {
            fetch(url, {
                method: 'PUT',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ returnDate: new Date().toISOString().split('T')[0] })
            }).then(async res => {
                if (res.status === 403 && attemptedStaff) {
                    // Fallback: likely student; try self endpoint
                    console.log('Staff endpoint forbidden, retrying self return endpoint');
                    return tryReturn(selfEndpoint, false);
                }
                if (!res.ok) {
                    let text = await res.text();
                    throw new Error(`Return failed (${res.status}) ${text.substring(0,120)}`);
                }
                // Try parse JSON; if fails just proceed
                let data=null; try { data = await res.json(); } catch(e) {}
                showNotification('Book returned successfully','success');
                if(data){
                    // Update row inline if possible
                    updateReturnedBookInTable(data, id);
                } else {
                    location.reload();
                }
            }).catch(err => {
                console.error('Return error', err);
                showNotification(err.message || 'Return failed','error');
            });
        };
        // Prefer staff endpoint only if staffMode true
        tryReturn(staffMode ? staffEndpoint : selfEndpoint, staffMode);
    }
}

// Edit borrowed record
function editBorrowedRecord(id){
    console.log('Editing borrowed record',id);
    const modal=document.getElementById('editBorrowedRecordModal');
    const editForm=document.getElementById('editBorrowedRecordForm');
    if(!modal||!editForm){return;}
    document.getElementById('editRecordId').value=id;
    const booksSelect=document.getElementById('editBookSelect');
    const usersSelect=document.getElementById('editUserSelect');
    // Load record
    fetch(`${contextPath}/api/borrowed-books/${id}`)
      .then(r=>r.json())
      .then(data=>{
          // populate if API for lists not implemented (kept fallback) values set to existing ids
          if(booksSelect && booksSelect.options.length===0 && data.bookId){
              const opt=document.createElement('option'); opt.text=data.bookName||('Book #'+data.bookId); opt.value=data.bookId; booksSelect.appendChild(opt);
          }
          if(usersSelect && usersSelect.options.length===0 && data.userId){
              const opt=document.createElement('option'); opt.text=data.userName||('User #'+data.userId); opt.value=data.userId; usersSelect.appendChild(opt);
          }
          if(booksSelect && data.bookId) booksSelect.value=data.bookId;
          if(usersSelect && data.userId) usersSelect.value=data.userId;
          document.getElementById('editBorrowDate').value=data.borrowedDate||'';
          document.getElementById('editDueDate').value=data.dueDate||'';
          document.getElementById('editReturnDate').value=data.returnDate||'';
          document.getElementById('editStatus').value=data.status||'BORROWED';
          modal.style.display='block';
      });
    if(!editForm.dataset.bound){
      editForm.addEventListener('submit',function(ev){
        ev.preventDefault();
        const payload={
          borrowedDate: document.getElementById('editBorrowDate').value || null,
          dueDate: document.getElementById('editDueDate').value || null,
          returnDate: document.getElementById('editReturnDate').value || null,
          status: document.getElementById('editStatus').value
        };
        if(booksSelect && booksSelect.value) payload.bookId=parseInt(booksSelect.value,10);
        if(usersSelect && usersSelect.value) payload.userId=parseInt(usersSelect.value,10);
        fetch(`${contextPath}/api/borrowed-books/${id}`,{
          method:'PUT',
          headers:{'Content-Type':'application/json'},
          body: JSON.stringify(payload)
        }).then(r=>{ if(!r.ok) throw new Error('Update failed'); return r.json(); })
          .then(updated=>{ showNotification('Record updated','success'); location.reload(); })
          .catch(err=>{ console.error(err); showNotification('Update failed','error'); });
      });
      editForm.dataset.bound='true';
    }
}

// Close edit modal
function closeEditBorrowedRecordModal() {
    const modal = document.getElementById('editBorrowedRecordModal');
    if (modal) modal.style.display = 'none';
}

// Delete borrowed record
function deleteBorrowedRecord(id) {
    console.log("Deleting borrowed record:", id);
    if (!confirm("Are you sure you want to delete this record?")) return;

    const contextPath = document.querySelector('meta[name="contextPath"]')?.content || '';
    fetch(`${contextPath}/api/borrowed-books/${id}`, { 
        method: 'DELETE',
        headers: {
            'Content-Type': 'application/json'
        }
    })
    .then(res => {
        if (res.ok) {
            alert("Record deleted successfully");
            location.reload();
        } else {
            alert("Failed to delete record");
        }
    })
    .catch(err => console.error(err));
}

// Handle return modal form submit
function handleReturnBook(e) {
    e.preventDefault();
    
    const borrowedBookId = document.getElementById('returnRecordId').value;
    const returnDate = document.getElementById('returnDate').value;
    
    try {
        // Show loading indicator
        const submitBtn = e.target.querySelector('button[type="submit"]');
        const originalText = submitBtn.innerHTML;
        submitBtn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Processing...';
        submitBtn.disabled = true;
        
        const contextPath = document.querySelector('meta[name="contextPath"]')?.content || '';
        const staffMode = (typeof isStaffView === 'boolean') ? isStaffView : (String(isStaffView).toLowerCase()==='true');
        const staffEndpoint = `${contextPath}/api/borrowed-books/return/${encodeURIComponent(borrowedBookId)}`;
        const selfEndpoint = `${contextPath}/api/self/return/${encodeURIComponent(borrowedBookId)}`;
        const attempt = (url, attemptedStaff) => {
            fetch(url, {
                method: 'PUT',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ returnDate })
            })
            .then(async res => {
                if(res.status === 403 && attemptedStaff){
                    // fallback for students if staff endpoint blocked
                    return attempt(selfEndpoint, false);
                }
                if(!res.ok){
                    const txt = await res.text();
                    throw new Error(`Return failed (${res.status}) ${txt.substring(0,120)}`);
                }
                let data = null; try { data = await res.json(); } catch(ignore) {}
                if(data){
                    updateReturnedBookInTable(data, borrowedBookId);
                } else {
                    location.reload();
                }
                showNotification('Book returned successfully!', 'success');
                closeReturnModal();
            })
            .catch(err => {
                console.error('Error returning book:', err);
                showNotification('Error: ' + err.message, 'error');
            })
            .finally(()=>{
                submitBtn.innerHTML = originalText;
                submitBtn.disabled = false;
            });
        };
        attempt(staffMode ? staffEndpoint : selfEndpoint, staffMode);
    } catch (error) {
        console.error('Error in handleReturnBook:', error);
        showNotification('Error processing return.', 'error');
        closeReturnModal();
    }
}

// Close modal
function closeReturnModal() {
    const modal = document.getElementById('returnBookModal');
    if (modal) modal.style.display = 'none';
}

// Search
function searchBorrowedBooks() {
    const inputEl = document.getElementById('searchBorrowedBooks');
    if(!inputEl){return;}
    const term = inputEl.value.toLowerCase();
    const rows = document.querySelectorAll('#borrowedBooksTableBody tr');
    rows.forEach(row => {
        row.style.display = row.textContent.toLowerCase().includes(term) ? '' : 'none';
    });
}

// Filter by status
function filterByStatus(status) {
    const rows = document.querySelectorAll('#borrowedBooksTableBody tr');
    
    rows.forEach(row => {
        if (status === 'all') {
            row.style.display = '';
        } else if (status === 'OVERDUE') {
            if (row.classList.contains('overdue-row')) {
                row.style.display = '';
            } else {
                row.style.display = 'none';
            }
        } else {
            const statusCell = row.querySelector('td:nth-child(7)');
            if (statusCell && statusCell.textContent.includes(status)) {
                row.style.display = '';
            } else {
                row.style.display = 'none';
            }
        }
    });
}

// Update the UI after a successful return
function updateReturnedBookInTable(returnedBook, borrowedBookId) {
    const rows = document.querySelectorAll('#borrowedBooksTableBody tr');
    
    rows.forEach(row => {
        const idCell = row.querySelector('td:first-child');
        if (idCell && idCell.textContent.trim() == borrowedBookId) {
            // Update return date
            const returnDateCell = row.querySelector('td:nth-child(6)');
            returnDateCell.textContent = formatDate(returnedBook.returnDate);
            
            // Update status
            const statusCell = row.querySelector('td:nth-child(7)');
            statusCell.innerHTML = '<span class="badge badge-returned">RETURNED</span>';
            
            // Update actions
            const actionsCell = row.querySelector('td:last-child');
            actionsCell.innerHTML = `
                <span style="color: #28a745; margin-right: 5px;"><i class="fas fa-check"></i> Returned</span>
                <button class="btn btn-edit" data-id="${borrowedBookId}" style="padding: 5px 10px; margin-right: 5px;">
                    <i class="fas fa-edit"></i>
                </button>
                <button class="btn btn-delete" data-id="${borrowedBookId}" style="padding: 5px 10px;">
                    <i class="fas fa-trash"></i>
                </button>
            `;
            
            // Remove overdue class if present
            row.classList.remove('overdue-row');
            
            // Update counts
            updateStatusCounts();
        }
    });
}

// Update the status counts
function updateStatusCounts() {
    // Update "Currently Borrowed" count
    let borrowedCount = 0;
    // Update "Returned" count
    let returnedCount = 0;
    // Update "Overdue" count
    let overdueCount = 0;
    
    const rows = document.querySelectorAll('#borrowedBooksTableBody tr');
    rows.forEach(row => {
        const statusCell = row.querySelector('td:nth-child(7)');
        if (statusCell) {
            const status = statusCell.textContent.trim();
            if (status.includes('BORROWED')) borrowedCount++;
            if (status.includes('RETURNED')) returnedCount++;
            if (status.includes('OVERDUE')) overdueCount++;
        }
    });
    
    document.getElementById('borrowedCount').textContent = borrowedCount;
    document.getElementById('returnedCount').textContent = returnedCount;
    document.getElementById('overdueCount').textContent = overdueCount;
    document.getElementById('allRecordsCount').textContent = rows.length;
}

// Format date
function formatDate(dateString) {
    if (!dateString) return '-';
    const date = new Date(dateString);
    return date.toLocaleDateString('en-US', {
        year: 'numeric',
        month: '2-digit',
        day: '2-digit'
    });
}

// Show notification
function showNotification(message, type = 'info') {
    const notification = document.createElement('div');
    notification.className = `notification ${type}`;
    notification.innerHTML = `<div class="notification-content">
        <i class="fas ${type == 'success' ? 'fa-check-circle' : 'fa-exclamation-circle'}"></i>
        <span>${message}</span>
    </div>`;
    
    document.body.appendChild(notification);
    
    // Show notification with animation
    setTimeout(() => notification.classList.add('show'), 10);
    
    // Auto-hide after 5 seconds
    setTimeout(() => {
        notification.classList.remove('show');
        setTimeout(() => notification.remove(), 300);
    }, 5000);
}