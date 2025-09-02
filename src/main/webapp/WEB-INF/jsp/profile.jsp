<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>My Profile - Library System</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css" />
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" />
  <style>
    .profile-wrapper {max-width:760px; margin:1.5rem auto; background:#fff; padding:1.5rem 2rem; border-radius:.75rem; box-shadow:0 2px 8px rgba(0,0,0,.06);}    
    .profile-header {display:flex; align-items:center; gap:1rem; margin-bottom:1rem;}
    .avatar {width:70px; height:70px; border-radius:50%; background:linear-gradient(135deg,#667eea,#764ba2); display:flex; align-items:center; justify-content:center; font-size:1.6rem; color:#fff; font-weight:600;}
    .field-grid {display:grid; grid-template-columns:repeat(auto-fit,minmax(220px,1fr)); gap:1rem;}
    .field {background:#f8f9fa; border:1px solid #e3e6ec; padding:.75rem .9rem; border-radius:.5rem; position:relative;}
    .field label {display:block; font-size:.72rem; font-weight:600; text-transform:uppercase; letter-spacing:.6px; color:#555; margin-bottom:.25rem;}
    .field span {font-size:.9rem; color:#222; word-break:break-word;}
    .edit-card {margin-top:2rem; background:#fff; border:1px solid #e3e6ec; padding:1rem 1.25rem; border-radius:.65rem;}
    .edit-card h3 {margin:.2rem 0 1rem 0; font-size:1rem;}
    form .form-row {display:flex; flex-wrap:wrap; gap:1rem;}
    form .form-group {flex:1 1 220px; display:flex; flex-direction:column;}
    form label {font-size:.75rem; font-weight:600; text-transform:uppercase; letter-spacing:.5px; margin-bottom:.35rem; color:#444;}
    form input {padding:.55rem .65rem; border:1px solid #cbd2d9; border-radius:.4rem; font-size:.85rem;}
    form input:focus {outline:none; border-color:#667eea; box-shadow:0 0 0 2px rgba(102,126,234,.25);}    
    .actions {margin-top:1rem; display:flex; gap:.75rem;}
    .alert {padding:.6rem .75rem; border-radius:.4rem; font-size:.75rem; margin-bottom:1rem;}
    .alert-success {background:#e6f4ea; border:1px solid #b9e1c3; color:#1b6e39;}
    .alert-error {background:#fdecea; border:1px solid #f5c2c7; color:#b02a37;}
  </style>
</head>
<body>
  <%@ include file="fragments/nav.jspf" %>
  <div class="profile-wrapper fade-in">
    <div class="profile-header">
      <div class="avatar">${empty sessionScope.userName ? '?' : fn:substring(sessionScope.userName,0,1)}</div>
      <div>
        <h1 style="margin:0;font-size:1.35rem;">My Profile</h1>
        <div style="font-size:.8rem; color:#666;">Manage your personal information.</div>
      </div>
    </div>

    <c:if test="${not empty success}"><div class="alert alert-success"><i class="fas fa-check-circle"></i> ${success}</div></c:if>
    <c:if test="${not empty error}"><div class="alert alert-error"><i class="fas fa-exclamation-triangle"></i> ${error}</div></c:if>

    <div class="field-grid">
      <div class="field"><label>Name</label><span id="pfName"></span></div>
      <div class="field"><label>Email</label><span id="pfEmail"></span></div>
      <div class="field"><label>Role</label><span id="pfRole"></span></div>
      <div class="field"><label>Department</label><span id="pfDepartment"></span></div>
      <div class="field"><label>Course</label><span id="pfCourse"></span></div>
    </div>

    <div class="edit-card">
      <h3><i class="fas fa-edit"></i> Edit Profile</h3>
      <form id="profileForm">
        <div class="form-row">
          <div class="form-group">
            <label for="name">Name</label>
            <input type="text" id="name" required />
          </div>
          <div class="form-group">
            <label for="department">Department</label>
            <input type="text" id="department" />
          </div>
          <div class="form-group">
            <label for="course">Course</label>
            <input type="text" id="course" />
          </div>
        </div>
        <div class="actions">
          <button type="submit" class="btn"><i class="fas fa-save"></i> Save Changes</button>
          <button type="button" class="btn btn-secondary" onclick="loadProfile()"><i class="fas fa-undo"></i> Reset</button>
        </div>
      </form>
    </div>
  </div>

  <script>
    const ctx = '${pageContext.request.contextPath}';

    async function loadProfile(){
      try {
        const res = await fetch(ctx + '/api/profile');
        if(!res.ok){ throw new Error('Failed to load profile'); }
        const data = await res.json();
        document.getElementById('pfName').textContent = data.name || '-';
        document.getElementById('pfEmail').textContent = data.email || '-';
        document.getElementById('pfRole').textContent = data.role || '-';
        document.getElementById('pfDepartment').textContent = data.department || '-';
        document.getElementById('pfCourse').textContent = data.course || '-';
        document.getElementById('name').value = data.name || '';
        document.getElementById('department').value = data.department || '';
        document.getElementById('course').value = data.course || '';
      } catch(e){
        console.error(e);
        alert('Could not load profile');
      }
    }

    document.getElementById('profileForm').addEventListener('submit', async function(e){
      e.preventDefault();
      const payload = {
        name: document.getElementById('name').value.trim(),
        department: document.getElementById('department').value.trim(),
        course: document.getElementById('course').value.trim()
      };
      try {
        const res = await fetch(ctx + '/api/profile', {
          method:'PUT',
          headers:{'Content-Type':'application/json'},
          body: JSON.stringify(payload)
        });
        if(res.ok){
          const updated = await res.json();
          document.getElementById('pfName').textContent = updated.name;
          document.getElementById('pfDepartment').textContent = updated.department || '-';
          document.getElementById('pfCourse').textContent = updated.course || '-';
          alert('Profile updated');
        } else if(res.status === 403){
          alert('Not allowed to modify this profile');
        } else {
          alert('Update failed');
        }
      } catch(err){
        console.error(err);
        alert('Error updating profile');
      }
    });

    document.addEventListener('DOMContentLoaded', loadProfile);
  </script>
</body>
</html>
