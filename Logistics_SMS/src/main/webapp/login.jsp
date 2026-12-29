<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Login — Logistics SMS</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&family=DM+Sans:opsz,wght@9..40,400;9..40,500;9..40,600&display=swap" rel="stylesheet">
<link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
<style>
:root{--indigo:#6366f1;--indigo-light:#818cf8;--rose:#f43f5e;--emerald:#10b981;--bg:#0f1923;--surface:#1a2636;--border:rgba(255,255,255,.1);--text:#f1f5f9;--text-2:#94a3b8;--text-3:#64748b;--shadow:0 8px 40px rgba(0,0,0,.45);--radius:16px;--ease:cubic-bezier(.4,0,.2,1);}
*,*::before,*::after{box-sizing:border-box;margin:0;padding:0;}
html,body{height:100%;}
body{font-family:'DM Sans',sans-serif;background:var(--bg);color:var(--text);-webkit-font-smoothing:antialiased;display:flex;align-items:center;justify-content:center;min-height:100vh;position:relative;overflow:hidden;}
body::before{content:'';position:fixed;top:-120px;right:-120px;width:480px;height:480px;border-radius:50%;background:radial-gradient(circle,rgba(99,102,241,.18) 0%,transparent 70%);pointer-events:none;}
body::after{content:'';position:fixed;bottom:-100px;left:-100px;width:360px;height:360px;border-radius:50%;background:radial-gradient(circle,rgba(16,185,129,.1) 0%,transparent 70%);pointer-events:none;}
h1,h2,h3,h4,h5,h6{font-family:'Plus Jakarta Sans',sans-serif;font-weight:700;}
.auth-wrap{width:100%;max-width:420px;padding:20px;position:relative;z-index:1;animation:fadeUp .4s var(--ease) both;}
@keyframes fadeUp{from{opacity:0;transform:translateY(18px);}to{opacity:1;transform:translateY(0);}}
.auth-brand{display:flex;align-items:center;gap:11px;justify-content:center;margin-bottom:32px;font-family:'Plus Jakarta Sans',sans-serif;font-weight:800;font-size:1.1rem;color:#fff;}
.brand-dot{width:38px;height:38px;border-radius:11px;background:linear-gradient(135deg,var(--indigo),var(--indigo-light));display:flex;align-items:center;justify-content:center;font-size:1.1rem;flex-shrink:0;box-shadow:0 4px 16px rgba(99,102,241,.4);}
.brand-sub{font-size:.62rem;font-weight:600;letter-spacing:1.2px;text-transform:uppercase;color:var(--indigo-light);}
.auth-card{background:var(--surface);border:1px solid var(--border);border-radius:var(--radius);padding:32px 30px;box-shadow:var(--shadow);}
.auth-card h2{font-size:1.35rem;font-weight:800;color:#fff;margin-bottom:4px;}
.auth-sub{font-size:.85rem;color:var(--text-2);margin-bottom:26px;}
.s-label{font-size:.7rem;font-weight:700;text-transform:uppercase;letter-spacing:.7px;color:var(--text-2);display:block;margin-bottom:6px;}
.s-input{width:100%;padding:10px 13px;font-size:.9rem;background:rgba(255,255,255,.06);border:1.5px solid rgba(255,255,255,.1);border-radius:10px;color:var(--text);font-family:'DM Sans',sans-serif;transition:all .18s var(--ease);outline:none;}
.s-input:focus{background:rgba(255,255,255,.1);border-color:var(--indigo);box-shadow:0 0 0 3px rgba(99,102,241,.18);}
.s-input::placeholder{color:var(--text-3);}
.s-input option{background:#1a2636;color:#f1f5f9;}
.s-fg{margin-bottom:18px;position:relative;}
.pw-wrap{position:relative;}
.pw-eye{position:absolute;right:12px;top:50%;transform:translateY(-50%);cursor:pointer;color:var(--text-3);font-size:.95rem;transition:color .15s;background:none;border:none;padding:0;}
.pw-eye:hover{color:var(--indigo-light);}
.s-input-pw{padding-right:40px;}
.check-row{display:flex;align-items:center;gap:9px;margin-bottom:22px;}
.check-row input[type=checkbox]{width:16px;height:16px;accent-color:var(--indigo);cursor:pointer;}
.check-row label{font-size:.82rem;color:var(--text-2);cursor:pointer;}
.btn-auth{width:100%;padding:11px;font-size:.92rem;font-weight:700;font-family:'Plus Jakarta Sans',sans-serif;background:linear-gradient(135deg,var(--indigo),var(--indigo-light));color:#fff;border:none;border-radius:10px;cursor:pointer;transition:all .2s var(--ease);box-shadow:0 4px 18px rgba(99,102,241,.35);display:flex;align-items:center;justify-content:center;gap:8px;}
.btn-auth:hover{transform:translateY(-2px);box-shadow:0 6px 24px rgba(99,102,241,.5);}
.auth-divider{display:flex;align-items:center;gap:12px;margin:22px 0;color:var(--text-3);font-size:.78rem;}
.auth-divider::before,.auth-divider::after{content:'';flex:1;height:1px;background:var(--border);}
.auth-footer{text-align:center;font-size:.85rem;color:var(--text-2);}
.auth-footer a{color:var(--indigo-light);font-weight:600;text-decoration:none;transition:color .15s;}
.auth-footer a:hover{color:#fff;}
.s-alert{display:flex;align-items:center;gap:9px;padding:11px 14px;border-radius:10px;font-size:.85rem;font-weight:500;margin-bottom:18px;}
.s-alert-error{background:rgba(244,63,94,.12);border:1px solid rgba(244,63,94,.3);color:#fca5a5;}
.s-alert-success{background:rgba(16,185,129,.12);border:1px solid rgba(16,185,129,.3);color:#6ee7b7;}
</style>
</head>
<body>
<div class="auth-wrap">
  <div class="auth-brand">
    <div class="brand-dot"><i class="bi bi-truck-front-fill" style="color:#fff;font-size:.95rem;"></i></div>
    <div>
      <div>Logistics</div>
      <div class="brand-sub">Management System</div>
    </div>
  </div>
  <div class="auth-card">
    <h2>Welcome back</h2>
    <p class="auth-sub">Login to your account to continue</p>
    <%
      String error = (String) request.getAttribute("error");
      if (error != null) {
    %>
    <div class="s-alert s-alert-error"><i class="bi bi-exclamation-circle-fill"></i> Invalid credentials. Please try again.</div>
    <% } %>
    <% if ("true".equals(request.getParameter("registered"))) { %>
    <div class="s-alert s-alert-success"><i class="bi bi-check-circle-fill"></i> Registration successful! Please sign in.</div>
    <% } %>
    <% if ("true".equals(request.getParameter("error"))) { %>
    <div class="s-alert s-alert-error"><i class="bi bi-x-circle-fill"></i> Registration failed. Email may already exist.</div>
    <% } %>
    <form action="login" method="post">
      <div class="s-fg">
        <label class="s-label">Email address</label>
        <input type="email" name="email" class="s-input" placeholder="you@example.com" required>
      </div>
      <div class="s-fg">
        <label class="s-label">Password</label>
        <div class="pw-wrap">
          <input type="password" id="loginPassword" name="password" class="s-input s-input-pw" placeholder="Enter your password" required>
          <button type="button" class="pw-eye" onclick="toggleLoginPw()"><i class="bi bi-eye-slash" id="loginPwIcon"></i></button>
        </div>
      </div>
      <div class="s-fg">
        <label class="s-label">Login as</label>
        <select name="role" class="s-input" required>
          <option value="CUSTOMER">Customer</option>
          <option value="SELLER">Seller</option>
        </select>
      </div>
      <div class="check-row">
        <input type="checkbox" name="remember" id="remember">
        <label for="remember">Remember me</label>
      </div>
      <button type="submit" class="btn-auth"><i class="bi bi-box-arrow-in-right"></i> Login</button>
    </form>
    <div class="auth-divider">or</div>
    <div class="auth-footer">Don't have an account? <a href="register.jsp">Create one &rarr;</a></div>
  </div>
</div>
<script>
function toggleLoginPw(){var f=document.getElementById('loginPassword'),i=document.getElementById('loginPwIcon');if(f.type==='password'){f.type='text';i.className='bi bi-eye';}else{f.type='password';i.className='bi bi-eye-slash';}}
</script>
</body>
</html>
