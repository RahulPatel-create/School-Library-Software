<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Add New User - Library System</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
</head>
<body>
    <!-- Navigation -->
    <%@ include file="fragments/nav.jspf" %>

    <div class="container">
        <div class="hero">
            <h1><i class="fas fa-user-plus"></i> Add New User</h1>
            <p>Register a new student or staff member</p>
        </div>

        <div class="form-container fade-in">
            <form id="addUserForm">
                <div class="form-group">
                    <label for="name"><i class="fas fa-user"></i> Full Name</label>
                    <input type="text" id="name" name="name" class="form-control" required 
                           placeholder="Enter full name">
                </div>

                <div class="form-group">
                    <label for="email"><i class="fas fa-envelope"></i> Email Address</label>
                    <input type="email" id="email" name="email" class="form-control" required 
                           placeholder="user@school.edu">
                </div>

                <div class="form-group">
                    <label for="role"><i class="fas fa-user-tag"></i> Role</label>
                    <select id="role" name="role" class="form-control" required onchange="toggleFieldVisibility()">
                        <option value="">Select a role</option>
                        <option value="STUDENT">Student</option>
                        <option value="STAFF">Staff</option>
                    </select>
                </div>

                <div class="form-group">
                    <label for="department"><i class="fas fa-building"></i> Department</label>
                    <input type="text" id="department" name="department" class="form-control" 
                           placeholder="Enter department">
                </div>

                <div class="form-group" id="courseGroup">
                    <label for="course"><i class="fas fa-graduation-cap"></i> Course</label>
                    <input type="text" id="course" name="course" class="form-control" 
                           placeholder="Enter course/program (for students)">
                    <small style="color: #666;">Optional field for students</small>
                </div>
                
                <div class="form-group">
                    <label for="password"><i class="fas fa-lock"></i> Password</label>
                    <input type="password" id="password" name="password" class="form-control" required 
                           placeholder="Enter password">
                </div>

                <div class="form-group">
                    <label for="confirmPassword"><i class="fas fa-lock"></i> Confirm Password</label>
                    <input type="password" id="confirmPassword" name="confirmPassword" class="form-control" required 
                           placeholder="Confirm password">
                </div>

                <div style="display: flex; gap: 1rem; justify-content: center; margin-top: 2rem;">
                    <button type="submit" class="btn">
                        <i class="fas fa-user-plus"></i> Add User
                    </button>
                    <a href="${pageContext.request.contextPath}/users" class="btn btn-secondary">
                        <i class="fas fa-arrow-left"></i> Back to Users
                    </a>
                </div>
            </form>
        </div>
    </div>

    <script>
        document.addEventListener('DOMContentLoaded', function() {
            // Initially hide both optional fields until role is selected
            toggleFieldVisibility();
        });

        function toggleFieldVisibility() {
            const role = document.getElementById('role').value;
            const departmentGroup = document.getElementById('departmentGroup');
            const courseGroup = document.getElementById('courseGroup');
            if (role === 'STUDENT') { departmentGroup.style.display='none'; courseGroup.style.display='block'; }
            else if (role === 'STAFF') { departmentGroup.style.display='block'; courseGroup.style.display='none'; }
            else { departmentGroup.style.display='none'; courseGroup.style.display='none'; }
        }

        document.getElementById('addUserForm').addEventListener('submit', async function(e) {
            e.preventDefault();
            
            // Password validation
            const password = document.getElementById('password').value;
            const confirmPassword = document.getElementById('confirmPassword').value;
            
            if (password !== confirmPassword) {
                alert('Passwords do not match. Please try again.');
                return;
            }
            
            const formData = new FormData(this);
            const userData = {
                name: formData.get('name'),
                email: formData.get('email'),
                role: formData.get('role'),
                department: formData.get('department'), // Always include department
                course: formData.get('role') === 'STUDENT' ? formData.get('course') : null,
                password: formData.get('password')
            };

            try {
                const response = await fetch('/api/users', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json',
                    },
                    body: JSON.stringify(userData)
                });

                if (response.ok) {
                    alert('User added successfully!');
                    this.reset();
                    window.location.href = '${pageContext.request.contextPath}/users';
                } else {
                    const error = await response.text();
                    alert('Error adding user: ' + error);
                }
            } catch (error) {
                alert('User would be added when backend is connected. Form data: ' + JSON.stringify(userData, null, 2));
                console.log('User data:', userData);
            }
        });

        // Email validation for school domain
        document.getElementById('email').addEventListener('blur', function() {
            const email = this.value;
            if (email && !email.includes('@school.edu') && !email.includes('@edu')) {
                if (confirm('Email doesn\'t appear to be a school email address. Continue anyway?')) {
                    return;
                }
                this.focus();
            }
        });

        // Phone number formatting
        document.getElementById('phone').addEventListener('input', function(e) {
            let value = e.target.value.replace(/\D/g, '');
            if (value.length >= 6) {
                value = value.replace(/(\d{3})(\d{3})(\d{4})/, '($1) $2-$3');
            } else if (value.length >= 3) {
                value = value.replace(/(\d{3})(\d{0,3})/, '($1) $2');
            }
            e.target.value = value;
        });
    </script>
</body>
</html>