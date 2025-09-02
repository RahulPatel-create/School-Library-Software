<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <title>User Management - Library System</title>

    <!-- your main CSS -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css"/>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css"/>

    <style>
        /* Minimal helper styles (optional, keep your style.css if present) */
        .badge { padding: .25rem .5rem; border-radius: .25rem; font-size: .85rem; display:inline-block;}
        .badge-student { background:#198754; color:#fff; }
    .badge-staff { background:#ffc107; color:#212529; }
        .badge-unknown { background:#6c757d; color:#fff; }
        .text-center { text-align:center; }
        .table { width:100%; border-collapse:collapse; }
        .table th, .table td { padding:.6rem; border:1px solid #e9ecef; vertical-align: middle; }
        .table thead { background:#f8f9fa; }
        .card { background:#fff; padding:1rem; border-radius:.5rem; box-shadow:0 1px 3px rgba(0,0,0,.05); }
        .card-grid { display:grid; gap:1rem; }
        @media(min-width:700px){ .card-grid{ grid-template-columns:repeat(4,1fr);} }
        .btn { cursor:pointer; }
        .btn[disabled] { opacity:.6; cursor:not-allowed; }
    </style>
</head>
<body>
    <!-- Navigation -->
    <%@ include file="fragments/nav.jspf" %>

    <div class="container" style="padding:2rem;">
        <div class="hero" style="margin-bottom:1rem;">
            <h1><i class="fas fa-users"></i> User Management</h1>
            <p>Manage students and staff</p>
        </div>

        <!-- Filter by Role -->
        <div class="card-grid" style="grid-template-columns: repeat(auto-fit, minmax(150px, 1fr)); margin: 2rem 0;">
            <div class="card text-center" style="cursor:pointer;" onclick="filterByRole('all')">
                <div class="card-icon" style="font-size:2rem;"><i class="fas fa-users"></i></div>
                <h4>All Users</h4><span id="allUsersCount">0</span>
            </div>
            <div class="card text-center" style="cursor:pointer;" onclick="filterByRole('student')">
                <div class="card-icon" style="font-size:2rem;"><i class="fas fa-user-graduate"></i></div>
                <h4>Students</h4><span id="studentsCount">0</span>
            </div>
            <div class="card text-center" style="cursor:pointer;" onclick="filterByRole('staff')">
                <div class="card-icon" style="font-size:2rem;"><i class="fas fa-user-tie"></i></div>
                <h4>Staff</h4><span id="staffCount">0</span>
            </div>
        </div>

        <!-- Search and Add User -->
        <div class="search-container" style="display:flex; gap:.5rem; margin-bottom:1rem;">
            <input type="text" id="searchUsers" class="search-input" placeholder="Search users by name, email, or department..." style="flex:1; padding:.5rem;">
            <button class="search-btn" onclick="filterUsers(document.getElementById('searchUsers').value)"><i class="fas fa-search"></i></button>
        </div>

        <div style="display:flex; justify-content:space-between; align-items:center; margin: 1rem 0;">
            <h2>All Users</h2>
            <a href="${pageContext.request.contextPath}/add-user" class="btn"><i class="fas fa-user-plus"></i> Add New User</a>
        </div>

        <!-- Users Table -->
        <div class="table-container">
            <table class="table" id="usersTable" aria-describedby="users-table">
                <thead>
                    <tr>
                        <th>ID</th><th>Name</th><th>Email</th><th>Role</th><th>Department</th><th>Course</th><th>Status</th><th>Actions</th>
                    </tr>
                </thead>
                <tbody id="usersTableBody">
                    <!-- rows inserted by JS -->
                </tbody>
            </table>
        </div>
    </div>

    <!-- Edit User Modal -->
    <div id="editUserModal" style="display:none; position:fixed; inset:0; background:rgba(0,0,0,0.6); z-index:2000; align-items:center; justify-content:center;">
        <div class="form-container card" style="max-width:540px; width:90%; margin:auto;">
            <h3><i class="fas fa-user-edit"></i> Edit User</h3>
            <form id="editUserForm">
                <input type="hidden" id="editUserId">
                <div class="form-group" style="margin-bottom:.5rem;">
                    <label for="editName">Full Name</label>
                    <input type="text" id="editName" class="form-control" required style="width:100%; padding:.5rem;">
                </div>
                <div class="form-group" style="margin-bottom:.5rem;">
                    <label for="editEmail">Email Address</label>
                    <input type="email" id="editEmail" class="form-control" required style="width:100%; padding:.5rem;">
                </div>
                <div class="form-group" style="margin-bottom:.5rem;">
                    <label for="editRole">Role</label>
                    <select id="editRole" class="form-control" required onchange="toggleEditCourseField()" style="width:100%; padding:.5rem;">
                        <option value="STUDENT">Student</option>
                        <option value="STAFF">Staff</option>
                    </select>
                </div>
                <div class="form-group" id="editDepartmentGroup" style="margin-bottom:.5rem;">
                    <label for="editDepartment">Department</label>
                    <input type="text" id="editDepartment" class="form-control" style="width:100%; padding:.5rem;">
                    <small>(Optional, for staff only)</small>
                </div>
                <div class="form-group" id="editCourseGroup" style="margin-bottom:.5rem;">
                    <label for="editCourse">Course</label>
                    <input type="text" id="editCourse" class="form-control" style="width:100%; padding:.5rem;">
                    <small>(Optional, for students only)</small>
                </div>
                <div style="display:flex; gap:1rem; justify-content:center; margin-top:.5rem;">
                    <button type="submit" class="btn" style="padding:.5rem 1rem;">Update User</button>
                    <button type="button" class="btn btn-secondary" onclick="closeEditModal()" style="padding:.5rem 1rem;">Cancel</button>
                </div>
            </form>
        </div>
    </div>

    <script>
    (function () {
        // --- State & config ---
        let allUsers = [];

        // Build endpoint using server-side contextPath (evaluated before sending HTML)
        const apiEndpoint = '${pageContext.request.contextPath}/api/users';

        // DOM getters
        const usersTableBody = () => document.getElementById('usersTableBody');
        const allUsersCountEl = () => document.getElementById('allUsersCount');
        const studentsCountEl = () => document.getElementById('studentsCount');
    const staffCountEl = () => document.getElementById('staffCount');

        // --- Helpers ---
        function safeLower(s) { return (s || '').toString().toLowerCase(); }

        function roleBadgeHtml(role) {
            const r = safeLower(role);
            if (r === 'student') return '<span class="badge badge-student">Student</span>';
            if (r === 'staff') return '<span class="badge badge-staff">Staff</span>';
            return '<span class="badge badge-unknown">' + escapeHtml(role || 'Unknown') + '</span>';
        }

        // Minimal escape for values inserted into HTML
        function escapeHtml(value) {
            return String(value)
                .replace(/&/g, '&amp;')
                .replace(/</g, '&lt;')
                .replace(/>/g, '&gt;')
                .replace(/"/g, '&quot;')
                .replace(/'/g, '&#39;');
        }

        // --- Render table ---
        function displayUsers(users) {
            const tbody = usersTableBody();
            tbody.innerHTML = '';
            if (!users || users.length === 0) {
                tbody.innerHTML = '<tr><td colspan="8" class="text-center">No users found</td></tr>';
                return;
            }

            users.forEach(user => {
                const idPresent = user.id !== undefined && user.id !== null;
                const idText = idPresent ? escapeHtml(user.id) : '-';
                const department = escapeHtml(user.department || '-');
                const course = escapeHtml(user.course || '-');

                const tr = document.createElement('tr');

                // Build actions safely: don't output bad JS when id missing
                let actionsHtml = '-';
                if (idPresent) {
                    // pass numeric id to global wrappers
                    actionsHtml =
                        '<button class="btn" style="padding:5px 10px; margin-right:5px;" onclick="editUserSafe(' + encodeURIComponent(user.id) + ')">' +
                            '<i class="fas fa-edit"></i>' +
                        '</button>' +
                        '<button class="btn btn-secondary" style="padding:5px 10px;" onclick="deleteUserSafe(' + encodeURIComponent(user.id) + ')">' +
                            '<i class="fas fa-trash"></i>' +
                        '</button>';
                }

                const statusHtml = user.blocked ? '<span class="badge badge-unknown" style="background:#dc3545;">Blocked</span>' : '<span class="badge" style="background:#198754; color:#fff;">Active</span>';
                const toggleBtn = idPresent && user.role !== 'ADMIN' ? (
                    '<button class="btn" style="padding:5px 10px; margin-right:5px;" onclick="toggleBlockSafe(' + encodeURIComponent(user.id) + ',' + (!user.blocked) + ')">' +
                        (user.blocked ? '<i class="fas fa-unlock"></i>' : '<i class="fas fa-ban"></i>') +
                    '</button>'
                ) : '';
                tr.innerHTML = 
                    '<td>' + idText + '</td>' +
                    '<td>' + escapeHtml(user.name || '-') + '</td>' +
                    '<td>' + escapeHtml(user.email || '-') + '</td>' +
                    '<td>' + roleBadgeHtml(user.role) + '</td>' +
                    '<td>' + department + '</td>' +
                    '<td>' + course + '</td>' +
                    '<td>' + statusHtml + '</td>' +
                    '<td>' + toggleBtn + actionsHtml + '</td>';

                tbody.appendChild(tr);
            });
        }

        function updateCounts() {
            allUsersCountEl().textContent = allUsers.length;
            studentsCountEl().textContent = allUsers.filter(u => safeLower(u.role) === 'student').length;
            staffCountEl().textContent = allUsers.filter(u => safeLower(u.role) === 'staff').length;
        }

        // --- Filtering ---
        window.filterByRole = function(role) {
            if (role === 'all') { displayUsers(allUsers); return; }
            const filtered = allUsers.filter(u => safeLower(u.role) === role);
            displayUsers(filtered);
        };

        window.filterUsers = function(searchTerm) {
            const term = (searchTerm || '').toLowerCase().trim();
            if (!term) { displayUsers(allUsers); return; }
            const filtered = allUsers.filter(u =>
                (u.name || '').toLowerCase().includes(term) ||
                (u.email || '').toLowerCase().includes(term) ||
                (u.department || '').toLowerCase().includes(term) ||
                (u.course || '').toLowerCase().includes(term) ||
                String(u.id || '').includes(term)
            );
            displayUsers(filtered);
        };

        // --- Modal & edit logic ---
        function showEditModal() {
            const modal = document.getElementById('editUserModal');
            if (modal) modal.style.display = 'flex';
        }
        function closeEditModal() {
            const modal = document.getElementById('editUserModal');
            if (modal) modal.style.display = 'none';
            const form = document.getElementById('editUserForm');
            if (form) form.reset();
        }
        window.closeEditModal = closeEditModal;

        function toggleEditCourseField() {
            const roleSelect = document.getElementById('editRole');
            if (!roleSelect) return;
            const roleVal = (roleSelect.value || '').toUpperCase();
            const departmentGroup = document.getElementById('editDepartmentGroup');
            const courseGroup = document.getElementById('editCourseGroup');
            if (roleVal === 'STUDENT') {
                if (departmentGroup) departmentGroup.style.display = 'none';
                if (courseGroup) courseGroup.style.display = 'block';
            } else {
                if (departmentGroup) departmentGroup.style.display = 'block';
                if (courseGroup) courseGroup.style.display = 'none';
            }
        }
        window.toggleEditCourseField = toggleEditCourseField;

        // global safe wrappers for inline onclicks
        window.editUserSafe = function(userId) {
            const id = Number(decodeURIComponent(userId));
            if (!Number.isNaN(id)) editUser(id);
        };
        window.deleteUserSafe = function(userId) {
            const id = Number(decodeURIComponent(userId));
            if (!Number.isNaN(id)) deleteUser(id);
        };
        window.toggleBlockSafe = function(userId, block) {
            const id = Number(decodeURIComponent(userId));
            if (!Number.isNaN(id)) toggleBlock(id, block);
        }

        function editUser(userId) {
            const user = allUsers.find(u => Number(u.id) === Number(userId));
            if (!user) return;
            document.getElementById('editUserId').value = user.id;
            document.getElementById('editName').value = user.name || '';
            document.getElementById('editEmail').value = user.email || '';

            const roleSelect = document.getElementById('editRole');
            if (roleSelect) {
                const available = Array.from(roleSelect.options).some(opt => opt.value.toUpperCase() === (user.role || '').toUpperCase());
                if (available) {
                    for (const opt of roleSelect.options) {
                        if (opt.value.toUpperCase() === (user.role || '').toUpperCase()) {
                            roleSelect.value = opt.value;
                            break;
                        }
                    }
                } else {
                    roleSelect.value = user.role || 'STUDENT';
                }
            }

            document.getElementById('editDepartment').value = user.department || '';
            document.getElementById('editCourse').value = user.course || '';
            toggleEditCourseField();
            showEditModal();
        }

        // --- Update (PUT) ---
        async function handleEditFormSubmit(e) {
            e.preventDefault();
            const id = document.getElementById('editUserId').value;
            const payload = {
                id: id,
                name: document.getElementById('editName').value,
                email: document.getElementById('editEmail').value,
                role: document.getElementById('editRole').value,
                department: document.getElementById('editDepartment').value,
                course: document.getElementById('editCourse').value
            };

            try {
                const res = await fetch(apiEndpoint + '/' + encodeURIComponent(id), {
                    method: 'PUT',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify(payload)
                });
                if (res.ok) {
                    await loadUsers();
                    closeEditModal();
                    alert('User updated successfully!');
                } else {
                    const text = await res.text();
                    console.error('Update failed', res.status, text);
                    alert('Error updating user');
                }
            } catch (err) {
                console.warn('Backend not reachable, applying local update for demo', err);
                const idx = allUsers.findIndex(u => String(u.id) === String(id));
                if (idx >= 0) {
                    allUsers[idx] = { ...allUsers[idx], ...payload };
                    displayUsers(allUsers);
                    updateCounts();
                }
                closeEditModal();
                alert('User would be updated when backend is connected');
            }
        }

        // --- Block / Unblock ---
        async function toggleBlock(userId, shouldBlock) {
            const endpoint = apiEndpoint + '/' + encodeURIComponent(userId) + (shouldBlock ? '/block' : '/unblock');
            try {
                const res = await fetch(endpoint, { method: 'POST' });
                if (res.ok) {
                    await loadUsers();
                    alert('User ' + (shouldBlock ? 'blocked' : 'unblocked') + ' successfully!');
                } else if (res.status === 403) {
                    alert('Not authorized to perform this action');
                } else {
                    const text = await res.text();
                    console.error('Toggle block failed', res.status, text);
                    alert('Error updating user status');
                }
            } catch (err) {
                console.warn('Backend not reachable for block toggle', err);
            }
        }

        // --- Delete (DELETE) ---
        async function deleteUser(userId) {
            if (!confirm('Are you sure you want to delete this user?')) return;
            try {
                const res = await fetch(apiEndpoint + '/' + encodeURIComponent(userId), { method: 'DELETE' });
                if (res.ok) {
                    await loadUsers();
                    alert('User deleted successfully!');
                } else {
                    const text = await res.text();
                    console.error('Delete failed', res.status, text);
                    alert('Error deleting user');
                }
            } catch (err) {
                console.warn('Backend not reachable, applying local delete for demo', err);
                allUsers = allUsers.filter(u => Number(u.id) !== Number(userId));
                displayUsers(allUsers);
                updateCounts();
                alert('User would be deleted when backend is connected');
            }
        }

        // --- Load users from backend (or fallback sample data) ---
        async function loadUsers() {
            try {
                const res = await fetch(apiEndpoint);
                if (res.ok) {
                    let data = await res.json();
                    if (!Array.isArray(data)) data = [data];
                    allUsers = data.map(u => ({
                        id: u.id,
                        name: u.name,
                        email: u.email,
                        role: u.role,
                        department: u.department,
                        course: u.course,
                        blocked: !!u.blocked
                    }));
                    displayUsers(allUsers);
                    updateCounts();
                    return;
                }
            } catch (err) {
                console.warn('Failed to fetch /api/users:', err);
            }

            // fallback sample data (demo mode)
            allUsers = [
                {id:1, name:"John Smith", email:"john.smith@school.edu", role:"STUDENT", department:"Computer Science", course:"BSc CS"},
                {id:2, name:"Jane Doe", email:"jane.doe@school.edu", role:"STAFF", department:"Mathematics", course:""},
                {id:3, name:"Bob Johnson", email:"bob.johnson@school.edu", role:"STAFF", department:"Library", course:""},
                {id:4, name:"Alice Brown", email:"alice.brown@school.edu", role:"STUDENT", department:"Physics", course:"BSc Physics"}
            ];
            displayUsers(allUsers);
            updateCounts();
        }

        // expose a couple of helpers used by inline markup
        window.loadUsers = loadUsers;
        window.deleteUser = deleteUser;

        // Initialize
        document.addEventListener('DOMContentLoaded', function() {
            const editForm = document.getElementById('editUserForm');
            if (editForm) editForm.addEventListener('submit', handleEditFormSubmit);

            const editModal = document.getElementById('editUserModal');
            if (editModal) {
                editModal.addEventListener('click', function(e) {
                    if (e.target === this) closeEditModal();
                });
            }

            const roleSelect = document.getElementById('editRole');
            if (roleSelect) roleSelect.addEventListener('change', toggleEditCourseField);

            loadUsers();
        });
    })();
    </script>
</body>
</html>
