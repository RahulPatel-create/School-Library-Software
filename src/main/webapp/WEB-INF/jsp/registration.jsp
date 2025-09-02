<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Register - School Library System</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        .registration-container {
            max-width: 600px;
            margin: 2rem auto;
            padding: 2rem;
            border-radius: 10px;
            box-shadow: 0 0 20px rgba(0, 0, 0, 0.1);
            background-color: #fff;
        }
        
        .registration-title {
            text-align: center;
            margin-bottom: 1.5rem;
            color: #4a6fdc;
        }
        
        .form-row {
            display: flex;
            gap: 1rem;
            margin-bottom: 0;
        }
        
        .form-row .form-group {
            flex: 1;
        }
        
        .success-message {
            background-color: #e8f5e9;
            color: #2e7d32;
            padding: 0.8rem;
            border-radius: 5px;
            margin-bottom: 1rem;
            text-align: center;
            font-size: 0.9rem;
        }
        
        .error-message {
            background-color: #ffebee;
            color: #d32f2f;
            padding: 0.8rem;
            border-radius: 5px;
            margin-bottom: 1rem;
            text-align: center;
            font-size: 0.9rem;
        }
        
        .register-btn {
            width: 100%;
            padding: 0.8rem;
            font-size: 1rem;
            background-color: #4a6fdc;
            margin-top: 1rem;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="hero">
            <h1><i class="fas fa-book"></i> School Library Management</h1>
            <p>Register a new account to access the library system</p>
        </div>

        <div class="registration-container fade-in">
            <h2 class="registration-title"><i class="fas fa-user-plus"></i> User Registration</h2>
            
            <% if(request.getParameter("success") != null) { %>
                <div class="success-message">
                    <i class="fas fa-check-circle"></i> Registration successful! You can now <a href="${pageContext.request.contextPath}/login">login</a>.
                </div>
            <% } %>
            
            <% if(request.getParameter("error") != null) { %>
                <div class="error-message">
                    <i class="fas fa-exclamation-circle"></i> <%= request.getParameter("error") %>
                </div>
            <% } %>
            
            <form id="registrationForm" action="${pageContext.request.contextPath}/register" method="post">
                <div class="form-row">
                    <div class="form-group">
                        <label for="name"><i class="fas fa-user"></i> Full Name</label>
                        <input type="text" id="name" name="name" class="form-control" required 
                               placeholder="Enter your full name">
                    </div>
                    
                    <div class="form-group">
                        <label for="email"><i class="fas fa-envelope"></i> Email Address</label>
                        <input type="email" id="email" name="email" class="form-control" required 
                               placeholder="Enter your email">
                    </div>
                </div>
                
                <div class="form-row">
                    <div class="form-group">
                        <label for="password"><i class="fas fa-lock"></i> Password</label>
                        <input type="password" id="password" name="password" class="form-control" required 
                               placeholder="Enter a secure password">
                    </div>
                    
                    <div class="form-group">
                        <label for="confirmPassword"><i class="fas fa-lock"></i> Confirm Password</label>
                        <input type="password" id="confirmPassword" name="confirmPassword" class="form-control" required 
                               placeholder="Confirm your password">
                    </div>
                </div>
                
                <div class="form-group">
                    <label for="role"><i class="fas fa-user-tag"></i> Role</label>
                    <select id="role" name="role" class="form-control" required onchange="toggleFields()">
                        <option value="">Select your role</option>
                        <option value="STUDENT">Student</option>
                        <option value="STAFF">Staff</option>
                    </select>
                </div>
                
                <div id="studentFields" style="display:none;">
                    <div class="form-group">
                        <label for="course"><i class="fas fa-graduation-cap"></i> Course</label>
                        <input type="text" id="course" name="course" class="form-control" 
                               placeholder="Enter your course (e.g., BSc Computer Science)">
                    </div>
                </div>
                
                <div id="departmentGroup" style="display:none;">
                    <div class="form-group">
                        <label for="department"><i class="fas fa-building"></i> Department</label>
                        <input type="text" id="department" name="department" class="form-control" 
                               placeholder="Enter your department (e.g., Computer Science)">
                    </div>
                </div>
                
                <button type="submit" class="btn register-btn">
                    <i class="fas fa-user-plus"></i> Register
                </button>
                
                <div style="text-align: center; margin-top: 1rem;">
                    Already have an account? <a href="${pageContext.request.contextPath}/login">Login here</a>
                </div>
            </form>
        </div>
    </div>
    
    <footer class="footer">
        <p>&copy; 2025 School Library Management System. All rights reserved.</p>
    </footer>

    <script>
        // Toggle course and department fields based on role selection
        function toggleFields() {
            const role = document.getElementById('role').value;
            const studentFields = document.getElementById('studentFields');
            const departmentGroup = document.getElementById('departmentGroup');
            
            if (role === 'STUDENT') { studentFields.style.display='block'; departmentGroup.style.display='none'; document.getElementById('department').value=''; }
            else if (role === 'STAFF') { studentFields.style.display='none'; departmentGroup.style.display='block'; document.getElementById('course').value=''; }
            else { studentFields.style.display='none'; departmentGroup.style.display='none'; }
        }
        
        // Password validation
        document.getElementById('registrationForm').addEventListener('submit', function(e) {
            const password = document.getElementById('password').value;
            const confirmPassword = document.getElementById('confirmPassword').value;
            
            if (password !== confirmPassword) {
                e.preventDefault();
                alert('Passwords do not match!');
            }
        });
    </script>
</body>
</html>