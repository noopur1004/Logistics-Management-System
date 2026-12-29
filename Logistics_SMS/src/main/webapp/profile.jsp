<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="model.User" %>
<%
// Prevent browser caching so updated data always shows fresh
response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
response.setHeader("Pragma", "no-cache");
response.setDateHeader("Expires", 0);

User user = (User) session.getAttribute("user");
if (user == null || !"CUSTOMER".equals(user.getRole())) {
    response.sendRedirect("login.jsp");
    return;
}
String cp = request.getRequestURI();
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>My Profile — Logistics SMS</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link href="https://fonts.googleapis.com/css2?family=Sora:wght@400;500;600;700;800&family=Nunito:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
<style>
:root {
  --green:       #15803d;
  --green-dark:  #14532d;
  --green-mid:   #16a34a;
  --green-light: #dcfce7;
  --green-pale:  #f0fdf4;
  --amber:       #d97706;
  --rose:        #dc2626;
  --rose-light:  #fee2e2;
  --navy:        #1a3c34;
  --bg:          #f7f5f0;
  --surface:     #ffffff;
  --surface-2:   #fafaf8;
  --border:      #e8e4dc;
  --text:        #1c1917;
  --text-2:      #57534e;
  --text-3:      #a8a29e;
  --sidebar-w:   260px;
  --nav-h:       62px;
  --radius:      16px;
  --radius-sm:   10px;
  --shadow-sm:   0 1px 3px rgba(0,0,0,.06), 0 1px 2px rgba(0,0,0,.04);
  --shadow-lg:   0 12px 40px rgba(0,0,0,.14);
  --ease:        cubic-bezier(.4,0,.2,1);
}
*, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
body { font-family: 'Nunito', sans-serif; background: var(--bg); color: var(--text); -webkit-font-smoothing: antialiased; font-size: 15px; line-height: 1.6; }
h1,h2,h3,h4,h5,h6 { font-family: 'Sora', sans-serif; font-weight: 700; }
a { text-decoration: none; color: inherit; }
::-webkit-scrollbar { width: 5px; }
::-webkit-scrollbar-thumb { background: #d4cfc8; border-radius: 99px; }

/* NAV */
.c-nav { position: fixed; top: 0; left: 0; right: 0; height: var(--nav-h); z-index: 900; background: var(--navy); display: flex; align-items: center; padding: 0 24px 0 0; box-shadow: 0 2px 12px rgba(0,0,0,.15); }
.c-nav-brand { width: var(--sidebar-w); flex-shrink: 0; display: flex; align-items: center; gap: 11px; padding: 0 22px; height: 100%; border-right: 1px solid rgba(255,255,255,.1); }
.brand-mark { width: 34px; height: 34px; border-radius: 10px; background: linear-gradient(135deg, #22c55e, #15803d); display: flex; align-items: center; justify-content: center; font-size: 1rem; flex-shrink: 0; box-shadow: 0 2px 8px rgba(34,197,94,.35); }
.brand-text { font-family: 'Sora', sans-serif; font-weight: 800; font-size: .9rem; color: #fff; line-height: 1.2; }
.brand-sub  { font-size: .6rem; font-weight: 500; color: rgba(255,255,255,.5); letter-spacing: .8px; text-transform: uppercase; }
.c-nav-right { margin-left: auto; display: flex; align-items: center; gap: 8px; }
.c-nav-icon { width: 36px; height: 36px; border-radius: 9px; background: rgba(255,255,255,.08); border: 1px solid rgba(255,255,255,.12); color: rgba(255,255,255,.7); display: flex; align-items: center; justify-content: center; font-size: 1rem; transition: all .18s var(--ease); }
.c-nav-icon:hover { background: rgba(255,255,255,.16); color: #fff; }
.c-nav-user { display: flex; align-items: center; gap: 9px; padding: 0 8px; color: rgba(255,255,255,.8); font-size: .85rem; font-weight: 600; }
.c-avatar { width: 34px; height: 34px; border-radius: 50%; background: linear-gradient(135deg, #22c55e, #0d9488); display: flex; align-items: center; justify-content: center; font-weight: 700; font-size: .85rem; color: #fff; font-family: 'Sora', sans-serif; flex-shrink: 0; }
.c-nav-logout { padding: 6px 14px; font-size: .8rem; font-weight: 700; background: rgba(220,38,38,.15); border: 1px solid rgba(220,38,38,.3); color: #fca5a5; border-radius: 8px; transition: all .18s; white-space: nowrap; cursor: pointer; }
.c-nav-logout:hover { background: var(--rose); color: #fff; border-color: var(--rose); }

/* SIDEBAR */
.c-sidebar { position: fixed; top: var(--nav-h); left: 0; bottom: 0; width: var(--sidebar-w); background: var(--surface); border-right: 1px solid var(--border); padding: 20px 0 28px; display: flex; flex-direction: column; overflow-y: auto; }
.c-sidebar-section { font-size: .65rem; font-weight: 700; letter-spacing: 1.6px; text-transform: uppercase; color: var(--text-3); padding: 16px 22px 7px; }
.c-link { display: flex; align-items: center; gap: 12px; padding: 10px 22px; color: var(--text-2); font-size: .88rem; font-weight: 600; border-left: 3px solid transparent; transition: all .17s var(--ease); margin: 1px 0; }
.c-link i { font-size: 1.05rem; flex-shrink: 0; }
.c-link:hover  { background: var(--green-pale); color: var(--green); border-left-color: rgba(21,128,61,.3); }
.c-link.active { background: var(--green-pale); color: var(--green); border-left-color: var(--green-mid); font-weight: 700; }
.c-sidebar-footer { margin-top: auto; padding: 18px 22px; border-top: 1px solid var(--border); }
.c-foot-avatar { width: 40px; height: 40px; border-radius: 12px; background: linear-gradient(135deg, var(--green-mid), #0d9488); display: flex; align-items: center; justify-content: center; font-weight: 700; font-size: .9rem; color: #fff; font-family: 'Sora', sans-serif; flex-shrink: 0; }
.c-foot-name { font-size: .85rem; font-weight: 700; color: var(--text); font-family: 'Sora', sans-serif; }
.c-foot-role { font-size: .7rem; color: var(--green-mid); font-weight: 600; margin-top: 1px; }

/* MAIN */
.c-main { margin-left: var(--sidebar-w); margin-top: var(--nav-h); padding: 30px 32px 56px; min-height: calc(100vh - var(--nav-h)); animation: fadeSlide .38s var(--ease) both; }
@keyframes fadeSlide { from { opacity: 0; transform: translateY(14px); } to { opacity: 1; transform: translateY(0); } }

/* PAGE HEADER */
.page-hdr { display: flex; align-items: flex-start; justify-content: space-between; margin-bottom: 26px; gap: 16px; flex-wrap: wrap; }
.page-hdr h2 { font-size: 1.5rem; font-weight: 800; letter-spacing: -.3px; }
.page-hdr p  { font-size: .86rem; color: var(--text-2); margin-top: 3px; }

/* CARD */
.c-card { background: var(--surface); border: 1.5px solid var(--border); border-radius: var(--radius); box-shadow: var(--shadow-sm); overflow: hidden; }
.c-card-hdr { padding: 16px 22px 14px; border-bottom: 1px solid var(--border); display: flex; align-items: center; justify-content: space-between; }
.c-card-hdr h6 { font-size: .92rem; font-weight: 700; margin: 0; display: flex; align-items: center; gap: 8px; font-family: 'Sora', sans-serif; }
.c-card-body { padding: 26px; }

/* PROFILE HERO */
.profile-hero { display: flex; align-items: center; gap: 20px; margin-bottom: 28px; padding: 22px 24px; background: var(--navy); background-image: radial-gradient(ellipse at 85% 40%, rgba(34,197,94,.2) 0%, transparent 55%), radial-gradient(ellipse at 15% 80%, rgba(13,148,136,.12) 0%, transparent 50%); border-radius: 13px; color: #fff; position: relative; overflow: hidden; }
.profile-hero::after { content: '\F4B2'; font-family: "bootstrap-icons"; font-size: 110px; position: absolute; right: 18px; bottom: -16px; opacity: .05; color: #fff; pointer-events: none; }
.profile-av-lg { width: 72px; height: 72px; border-radius: 18px; flex-shrink: 0; background: rgba(255,255,255,.14); border: 2px solid rgba(255,255,255,.25); display: flex; align-items: center; justify-content: center; font-size: 2rem; font-weight: 800; color: #fff; font-family: 'Sora', sans-serif; }
.hero-name  { font-family: 'Sora', sans-serif; font-size: 1.15rem; font-weight: 800; }
.hero-email { font-size: .82rem; opacity: .65; margin-top: 3px; }
.hero-badge { display: inline-flex; align-items: center; gap: 5px; margin-top: 8px; background: rgba(34,197,94,.18); border: 1px solid rgba(34,197,94,.3); color: #86efac; border-radius: 99px; font-size: .68rem; font-weight: 700; padding: 3px 10px; letter-spacing: .4px; }

/* INFO GRID */
.info-grid { display: grid; grid-template-columns: 1fr 1fr; }
.info-row { display: flex; justify-content: space-between; align-items: center; padding: 12px 0; font-size: .88rem; border-bottom: 1px solid var(--border); }
.info-row:nth-child(odd)  { padding-right: 28px; border-right: 1px solid var(--border); }
.info-row:nth-child(even) { padding-left: 28px; }
.info-row:nth-last-child(-n+2) { border-bottom: none; }
.info-row.full { grid-column: 1 / -1; padding-left: 0; padding-right: 0; border-right: none; border-bottom: none; }
.info-lbl { color: var(--text-2); display: flex; align-items: center; gap: 7px; font-size: .83rem; font-weight: 600; }
.info-lbl i { color: var(--green-mid); font-size: .95rem; }
.info-val { font-weight: 700; font-size: .88rem; color: var(--text); }

/* BADGE */
.b-verified { display: inline-flex; align-items: center; gap: 4px; font-size: .7rem; font-weight: 700; letter-spacing: .3px; padding: 3px 10px; border-radius: 99px; background: var(--green-light); color: var(--green-dark); }

/* BUTTONS */
.btn-c { display: inline-flex; align-items: center; gap: 6px; font-family: 'Nunito', sans-serif; font-weight: 700; font-size: .84rem; padding: 8px 18px; border-radius: var(--radius-sm); cursor: pointer; border: none; transition: all .18s var(--ease); white-space: nowrap; }
.btn-c-green { background: var(--green-mid); color: #fff; box-shadow: 0 2px 8px rgba(22,163,74,.3); }
.btn-c-green:hover { background: var(--green); transform: translateY(-1px); box-shadow: 0 4px 14px rgba(22,163,74,.4); }
.btn-c-ghost { background: transparent; color: var(--text-2); border: 1.5px solid var(--border); }
.btn-c-ghost:hover { background: var(--surface-2); border-color: #c7c3bb; color: var(--text); }

/* MODAL */
.c-modal-bg { position: fixed; inset: 0; background: rgba(0,0,0,.42); backdrop-filter: blur(6px); z-index: 1800; display: none; align-items: center; justify-content: center; padding: 20px; }
.c-modal-bg.open { display: flex; }
.c-modal { background: var(--surface); border-radius: 20px; width: 100%; max-width: 560px; max-height: 92vh; overflow-y: auto; box-shadow: var(--shadow-lg); animation: modalIn .28s var(--ease); }
@keyframes modalIn { from { opacity: 0; transform: scale(.95) translateY(10px); } to { opacity: 1; transform: scale(1) translateY(0); } }
.c-modal-hdr { padding: 22px 24px 18px; display: flex; align-items: center; justify-content: space-between; border-bottom: 1px solid var(--border); }
.c-modal-hdr h5 { font-size: .97rem; font-weight: 700; margin: 0; font-family: 'Sora', sans-serif; display: flex; align-items: center; gap: 8px; }
.c-modal-x { width: 30px; height: 30px; border-radius: 8px; border: none; background: var(--surface-2); cursor: pointer; display: flex; align-items: center; justify-content: center; font-size: .95rem; color: var(--text-3); transition: all .15s; }
.c-modal-x:hover { background: var(--rose-light); color: var(--rose); }
.c-modal-body { padding: 24px; }
.c-modal-foot { padding: 16px 24px; border-top: 1px solid var(--border); display: flex; justify-content: flex-end; gap: 9px; }

/* FORM */
.c-label { font-size: .7rem; font-weight: 700; text-transform: uppercase; letter-spacing: .7px; color: var(--text-2); display: block; margin-bottom: 6px; }
.c-input { width: 100%; padding: 10px 13px; font-size: .9rem; background: var(--surface-2); border: 1.5px solid var(--border); border-radius: var(--radius-sm); color: var(--text); font-family: 'Nunito', sans-serif; transition: all .18s var(--ease); outline: none; }
.c-input:focus { background: #fff; border-color: var(--green-mid); box-shadow: 0 0 0 3px rgba(22,163,74,.12); }
.c-input:read-only { opacity: .55; cursor: not-allowed; background: #f5f3ef; }
.c-input::placeholder { color: var(--text-3); }
.c-fg { margin-bottom: 16px; }
.form-2col { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; }
.modal-section { font-size: .68rem; font-weight: 700; text-transform: uppercase; letter-spacing: 1px; color: var(--text-3); margin: 20px 0 14px; padding-bottom: 8px; border-bottom: 1px solid var(--border); display: flex; align-items: center; gap: 6px; }
.modal-section:first-child { margin-top: 0; }

/* Remove number input spinners */
input[type=number]::-webkit-inner-spin-button,
input[type=number]::-webkit-outer-spin-button { -webkit-appearance: none; margin: 0; }
input[type=number] { -moz-appearance: textfield; }
</style>
</head>
<body>

<!-- NAVBAR -->
<nav class="c-nav">
  <div class="c-nav-brand">
    <div class="brand-mark"><i class="bi bi-truck-front-fill" style="color:#fff;font-size:.95rem;"></i></div>
    <div class="brand-text">Logistics SMS<div class="brand-sub">Customer Panel</div></div>
  </div>
  <div class="c-nav-right">
    <div class="c-nav-user">
      <div class="c-avatar"><%= user.getName().substring(0,1).toUpperCase() %></div>
      <span><%= user.getName().split(" ")[0] %></span>
    </div>
    <a href="cart.jsp"    class="c-nav-icon" title="Cart"><i class="bi bi-cart3"></i></a>
    <a href="profile.jsp" class="c-nav-icon" title="Profile"><i class="bi bi-person-circle"></i></a>
    <a href="logout"      class="c-nav-logout"><i class="bi bi-box-arrow-right"></i> Logout</a>
  </div>
</nav>

<!-- SIDEBAR -->
<aside class="c-sidebar">
  <div class="c-sidebar-section">Navigation</div>
  <a class="c-link <%= cp.contains("customer_dashboard") ? "active" : "" %>" href="customer_dashboard.jsp"><i class="bi bi-speedometer2"></i> Dashboard</a>
  <a class="c-link <%= cp.contains("customer_products") ? "active" : "" %>" href="customer_products.jsp"><i class="bi bi-shop"></i> Browse Products</a>
  <a class="c-link <%= cp.contains("cart") ? "active" : "" %>"              href="cart.jsp"><i class="bi bi-cart-check"></i> My Cart</a>
  <div class="c-sidebar-section">Orders</div>
  <a class="c-link <%= cp.contains("customer_orders") ? "active" : "" %>"   href="customer_orders.jsp"><i class="bi bi-box-seam"></i> My Orders</a>
  <a class="c-link <%= cp.contains("track_order") ? "active" : "" %>"       href="track_order.jsp"><i class="bi bi-geo-alt"></i> Track Shipment</a>
  <a class="c-link <%= cp.contains("profile") ? "active" : "" %>"           href="profile.jsp"><i class="bi bi-person-badge"></i> My Profile</a>
  <div class="c-sidebar-footer">
    <div style="display:flex;align-items:center;gap:11px;">
      <div class="c-foot-avatar"><%= user.getName().substring(0,1).toUpperCase() %></div>
      <div>
        <div class="c-foot-name"><%= user.getName() %></div>
        <div class="c-foot-role">Customer Account</div>
      </div>
    </div>
  </div>
</aside>

<!-- MAIN -->
<main class="c-main">

  <div class="page-hdr">
    <div>
      <h2><i class="bi bi-person-circle" style="color:var(--green-mid);margin-right:9px;"></i>My Profile</h2>
      <p>View and manage your account information</p>
    </div>
    <button class="btn-c btn-c-green" onclick="document.getElementById('editModal').classList.add('open')">
      <i class="bi bi-pencil-square"></i> Edit Profile
    </button>
  </div>

  <div class="c-card">
    <div class="c-card-hdr">
      <h6><i class="bi bi-person-badge" style="color:var(--green-mid);"></i> Account Details</h6>
      <span class="b-verified"><i class="bi bi-shield-check"></i> CUSTOMER</span>
    </div>
    <div class="c-card-body">

      <!-- Hero -->
      <div class="profile-hero">
        <div class="profile-av-lg"><%= user.getName().substring(0,1).toUpperCase() %></div>
        <div>
          <div class="hero-name"><%= user.getName() %></div>
          <div class="hero-email"><%= user.getEmail() %></div>
          <div class="hero-badge"><i class="bi bi-shield-check"></i> Verified Account</div>
        </div>
      </div>

      <!-- Info Grid -->
      <div class="info-grid">
        <div class="info-row">
          <span class="info-lbl"><i class="bi bi-person"></i> Full Name</span>
          <span class="info-val"><%= user.getName() %></span>
        </div>
        <div class="info-row">
          <span class="info-lbl"><i class="bi bi-envelope"></i> Email</span>
          <span class="info-val" style="color:var(--green-mid);"><%= user.getEmail() %></span>
        </div>
        <div class="info-row">
          <span class="info-lbl"><i class="bi bi-telephone"></i> Phone</span>
          <span class="info-val"><%= user.getPhone()!=null && !user.getPhone().isEmpty() ? user.getPhone() : "—" %></span>
        </div>
        <div class="info-row">
          <span class="info-lbl"><i class="bi bi-mailbox"></i> Pincode</span>
          <span class="info-val"><%= user.getPincode()!=null && !user.getPincode().isEmpty() ? user.getPincode() : "—" %></span>
        </div>
        <div class="info-row">
          <span class="info-lbl"><i class="bi bi-geo-alt"></i> City</span>
          <span class="info-val"><%= user.getCity()!=null && !user.getCity().isEmpty() ? user.getCity() : "—" %></span>
        </div>
        <div class="info-row">
          <span class="info-lbl"><i class="bi bi-map"></i> State</span>
          <span class="info-val"><%= user.getState()!=null && !user.getState().isEmpty() ? user.getState() : "—" %></span>
        </div>
      </div>

      <!-- Address Box -->
      <div style="margin-top:18px; padding:16px 20px; background:var(--surface-2); border:1.5px solid var(--border); border-radius:var(--radius-sm);">
        <div style="display:flex; align-items:flex-start; gap:10px;">
          <i class="bi bi-house-door" style="color:var(--green-mid); font-size:1rem; margin-top:2px;"></i>
          <div>
            <div style="font-size:.7rem; font-weight:700; text-transform:uppercase; letter-spacing:.7px; color:var(--text-3); margin-bottom:5px;">Address</div>
            <div style="font-weight:700; font-size:.9rem; color:var(--text); line-height:1.6;">
              <%= user.getAddress()!=null && !user.getAddress().isEmpty() ? user.getAddress() : "—" %>
            </div>
          </div>
        </div>
      </div>

      <div style="margin-top:24px;display:flex;justify-content:flex-end;">
        <button class="btn-c btn-c-green" onclick="document.getElementById('editModal').classList.add('open')">
          <i class="bi bi-pencil-square"></i> Update Profile
        </button>
      </div>

    </div>
  </div>

</main>

<!-- EDIT MODAL -->
<div class="c-modal-bg" id="editModal" onclick="if(event.target===this)this.classList.remove('open')">
  <div class="c-modal">
    <div class="c-modal-hdr">
      <h5><i class="bi bi-pencil-square" style="color:var(--green-mid);"></i> Edit Profile</h5>
      <button class="c-modal-x" onclick="document.getElementById('editModal').classList.remove('open')">
        <i class="bi bi-x-lg"></i>
      </button>
    </div>
    <div class="c-modal-body">
      <form id="editProfileForm" action="<%= request.getContextPath() %>/updateCustomerProfile" method="post">

        <div class="modal-section"><i class="bi bi-person"></i> Basic Info</div>
        <div class="form-2col">
          <div class="c-fg">
            <label class="c-label">Full Name</label>
            <input type="text" class="c-input" name="name" value="<%= user.getName() %>" required>
          </div>
          <div class="c-fg">
            <label class="c-label">Email <span style="font-size:.62rem;color:var(--text-3);text-transform:none;letter-spacing:0;">(read-only)</span></label>
            <input type="email" class="c-input" value="<%= user.getEmail() %>" readonly>
          </div>
        </div>

        <div class="modal-section"><i class="bi bi-telephone"></i> Contact</div>
        <div class="form-2col">
          <div class="c-fg">
            <label class="c-label">Phone</label>
            <input type="tel" class="c-input" name="phone" placeholder="10-digit number"
                   maxlength="10" pattern="[0-9]{10}"
                   oninput="this.value=this.value.replace(/[^0-9]/g,'').slice(0,10)"
                   value="<%= user.getPhone()!=null ? user.getPhone() : "" %>">
          </div>
          <div class="c-fg">
            <label class="c-label">PIN Code</label>
            <input type="tel" class="c-input" name="pincode" placeholder="6-digit PIN"
                   maxlength="6" pattern="[0-9]{6}"
                   oninput="this.value=this.value.replace(/[^0-9]/g,'').slice(0,6)"
                   value="<%= user.getPincode()!=null ? user.getPincode() : "" %>">
          </div>
        </div>

        <div class="modal-section"><i class="bi bi-geo-alt"></i> Address</div>
        <div class="c-fg">
          <label class="c-label">Street Address</label>
          <textarea class="c-input" name="address" rows="2"
                    placeholder="House / Flat no., Street, Area"><%= user.getAddress()!=null ? user.getAddress() : "" %></textarea>
        </div>
        <div class="form-2col">
          <div class="c-fg">
            <label class="c-label">State</label>
            <select class="c-input" name="state">
              <option value="">-- Select State --</option>
              <option value="Maharashtra"   <%= "Maharashtra".equals(user.getState())   ? "selected" : "" %>>Maharashtra</option>
              <option value="Karnataka"     <%= "Karnataka".equals(user.getState())     ? "selected" : "" %>>Karnataka</option>
              <option value="Tamil Nadu"    <%= "Tamil Nadu".equals(user.getState())    ? "selected" : "" %>>Tamil Nadu</option>
              <option value="Delhi"         <%= "Delhi".equals(user.getState())         ? "selected" : "" %>>Delhi</option>
              <option value="Gujarat"       <%= "Gujarat".equals(user.getState())       ? "selected" : "" %>>Gujarat</option>
              <option value="Rajasthan"     <%= "Rajasthan".equals(user.getState())     ? "selected" : "" %>>Rajasthan</option>
              <option value="Uttar Pradesh" <%= "Uttar Pradesh".equals(user.getState()) ? "selected" : "" %>>Uttar Pradesh</option>
              <option value="West Bengal"   <%= "West Bengal".equals(user.getState())   ? "selected" : "" %>>West Bengal</option>
              <option value="Punjab"        <%= "Punjab".equals(user.getState())        ? "selected" : "" %>>Punjab</option>
              <option value="Haryana"       <%= "Haryana".equals(user.getState())       ? "selected" : "" %>>Haryana</option>
            </select>
          </div>
          <div class="c-fg">
            <label class="c-label">City</label>
            <select class="c-input" name="city">
              <option value="">-- Select City --</option>
              <option value="Mumbai"    <%= "Mumbai".equals(user.getCity())    ? "selected" : "" %>>Mumbai</option>
              <option value="Pune"      <%= "Pune".equals(user.getCity())      ? "selected" : "" %>>Pune</option>
              <option value="Bangalore" <%= "Bangalore".equals(user.getCity()) ? "selected" : "" %>>Bangalore</option>
              <option value="Delhi"     <%= "Delhi".equals(user.getCity())     ? "selected" : "" %>>Delhi</option>
              <option value="Chennai"   <%= "Chennai".equals(user.getCity())   ? "selected" : "" %>>Chennai</option>
              <option value="Ahmedabad" <%= "Ahmedabad".equals(user.getCity()) ? "selected" : "" %>>Ahmedabad</option>
            </select>
          </div>
        </div>

      </form>
    </div>
    <div class="c-modal-foot">
      <button class="btn-c btn-c-ghost" onclick="document.getElementById('editModal').classList.remove('open')">Cancel</button>
      <button type="submit" form="editProfileForm" class="btn-c btn-c-green">
        <i class="bi bi-check-lg"></i> Save Changes
      </button>
    </div>
  </div>
</div>

</body>
</html>
