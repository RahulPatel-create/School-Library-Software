<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
    <title>Static Admin Login</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css" />
    <style>
        .login-box {max-width:400px;margin:60px auto;padding:30px;border:1px solid #ccc;border-radius:6px;background:#fafafa;}
        .login-box h2 {margin-top:0;text-align:center;}
        .error {color:#b30000;margin-bottom:10px;}
        label {display:block;margin-top:12px;font-weight:bold;}
        input[type=text], input[type=password]{width:100%;padding:8px;border:1px solid #bbb;border-radius:4px;}
        button {margin-top:18px;width:100%;padding:10px;background:#2c6fdd;color:#fff;border:none;border-radius:4px;cursor:pointer;font-size:15px;}
        button:hover {background:#1f54a4;}
        .note {font-size:12px;color:#666;margin-top:14px;}
        .back-link {display:block;text-align:center;margin-top:15px;font-size:13px;}
    </style>
</head>
<body>
<div class="login-box">
    <h2>Admin Login</h2>
    <c:if test="${error}"><div class="error">Invalid credentials</div></c:if>
    <form method="post" action="${pageContext.request.contextPath}/admin-login">
        <label for="username">Username</label>
        <input id="username" name="username" type="text" required />
        <label for="password">Password</label>
        <input id="password" name="password" type="password" required />
        <button type="submit">Login</button>
    </form>
    <div class="note">Static admin (not stored in database). Change credentials in AdminLoginController.</div>
    <a class="back-link" href="${pageContext.request.contextPath}/login">Regular User Login</a>
</div>
</body>
</html>
