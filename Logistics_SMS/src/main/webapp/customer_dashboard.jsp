<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="model.User, java.sql.*, util.DBConnection" %>
<%
User user = (User) session.getAttribute("user");
if (user == null || !"CUSTOMER".equals(user.getRole())) {
    response.sendRedirect("login.jsp");
    return;
}

Connection con = DBConnection.getConnection();

PreparedStatement prodPs = con.prepareStatement("SELECT COUNT(*) FROM products");
ResultSet prodRs = prodPs.executeQuery(); prodRs.next();
int totalProducts = prodRs.getInt(1);

PreparedStatement ordPs = con.prepareStatement("SELECT COUNT(*) FROM orders WHERE customer_id=?");
ordPs.setInt(1, user.getUserId()); ResultSet ordRs = ordPs.executeQuery(); ordRs.next();
int totalOrders = ordRs.getInt(1);

PreparedStatement cartPs = con.prepareStatement("SELECT COUNT(*) FROM cart WHERE customer_id=?");
cartPs.setInt(1, user.getUserId()); ResultSet cartRs = cartPs.executeQuery(); cartRs.next();
int cartCount = cartRs.getInt(1);

PreparedStatement payPs = con.prepareStatement(
    "SELECT COUNT(*) FROM orders o WHERE o.customer_id=? " +
    "AND NOT EXISTS (SELECT 1 FROM payments p WHERE p.order_id=o.order_id AND p.payment_status='SUCCESS')");
payPs.setInt(1, user.getUserId()); ResultSet payRs = payPs.executeQuery(); payRs.next();
int pendingPayments = payRs.getInt(1);

PreparedStatement recentPs = con.prepareStatement(
    "SELECT o.order_id, o.total_amount, o.status, o.shipment_status, " +
    "COALESCE(p.payment_status, 'UNPAID') AS pay_status " +
    "FROM orders o LEFT JOIN payments p ON o.order_id = p.order_id " +
    "WHERE o.customer_id=? ORDER BY o.order_id DESC LIMIT 3");
recentPs.setInt(1, user.getUserId());
ResultSet recentRs = recentPs.executeQuery();

String cp = request.getRequestURI();
con.close();
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Dashboard — My Account</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link href="https://fonts.googleapis.com/css2?family=Sora:wght@400;500;600;700;800&family=Nunito:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
<style>
/* ═══════════════════════════════════════════
   LOGISTICS SMS — CUSTOMER PANEL
   Theme: Forest Green + Warm Ivory
   ═══════════════════════════════════════════ */
:root {
  --green:       #15803d;
  --green-dark:  #14532d;
  --green-mid:   #16a34a;
  --green-light: #dcfce7;
  --green-pale:  #f0fdf4;
  --amber:       #d97706;
  --amber-light: #fef3c7;
  --rose:        #dc2626;
  --rose-light:  #fee2e2;
  --sky:         #0284c7;
  --sky-light:   #e0f2fe;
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
  --shadow:      0 4px 16px rgba(0,0,0,.08);
  --shadow-lg:   0 12px 40px rgba(0,0,0,.12);
  --ease:        cubic-bezier(.4,0,.2,1);
}
*, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
html { scroll-behavior: smooth; }
body { font-family: 'Nunito', sans-serif; background: var(--bg); color: var(--text); -webkit-font-smoothing: antialiased; font-size: 15px; line-height: 1.6; }
h1,h2,h3,h4,h5,h6 { font-family: 'Sora', sans-serif; font-weight: 700; }
a { text-decoration: none; color: inherit; }
::-webkit-scrollbar { width: 5px; }
::-webkit-scrollbar-thumb { background: #d4cfc8; border-radius: 99px; }

/* ── NAVBAR ── */
.c-nav {
  position: fixed; top: 0; left: 0; right: 0;
  height: var(--nav-h); z-index: 900;
  background: var(--navy);
  display: flex; align-items: center;
  padding: 0 24px 0 0;
  box-shadow: 0 2px 12px rgba(0,0,0,.15);
}
.c-nav-brand {
  width: var(--sidebar-w); flex-shrink: 0;
  display: flex; align-items: center; gap: 11px;
  padding: 0 22px; height: 100%;
  border-right: 1px solid rgba(255,255,255,.1);
}
.brand-mark {
  width: 34px; height: 34px; border-radius: 10px;
  background: linear-gradient(135deg, #22c55e, #15803d);
  display: flex; align-items: center; justify-content: center;
  font-size: 1rem; flex-shrink: 0;
  box-shadow: 0 2px 8px rgba(34,197,94,.35);
}
.brand-text { font-family: 'Sora', sans-serif; font-weight: 800; font-size: .9rem; color: #fff; line-height: 1.2; }
.brand-sub { font-size: .6rem; font-weight: 500; color: rgba(255,255,255,.5); letter-spacing: .8px; text-transform: uppercase; }
.c-nav-right { margin-left: auto; display: flex; align-items: center; gap: 8px; }
.c-nav-icon {
  width: 36px; height: 36px; border-radius: 9px;
  background: rgba(255,255,255,.08); border: 1px solid rgba(255,255,255,.12);
  color: rgba(255,255,255,.7); display: flex; align-items: center; justify-content: center;
  font-size: 1rem; position: relative; transition: all .18s var(--ease);
}
.c-nav-icon:hover { background: rgba(255,255,255,.16); color: #fff; }
.c-nav-badge {
  position: absolute; top: -4px; right: -4px;
  width: 16px; height: 16px; border-radius: 50%;
  background: #f59e0b; color: #fff; font-size: .6rem;
  font-weight: 700; display: flex; align-items: center; justify-content: center;
  font-family: 'Sora', sans-serif; border: 2px solid var(--navy);
}
.c-nav-user { display: flex; align-items: center; gap: 9px; padding: 0 8px; color: rgba(255,255,255,.8); font-size: .85rem; font-weight: 600; }
.c-avatar {
  width: 34px; height: 34px; border-radius: 50%;
  background: linear-gradient(135deg, #22c55e, #0d9488);
  display: flex; align-items: center; justify-content: center;
  font-weight: 700; font-size: .85rem; color: #fff;
  font-family: 'Sora', sans-serif; flex-shrink: 0;
}
.c-nav-logout {
  padding: 6px 14px; font-size: .8rem; font-weight: 700;
  font-family: 'Nunito', sans-serif;
  background: rgba(220,38,38,.15); border: 1px solid rgba(220,38,38,.3);
  color: #fca5a5; border-radius: 8px; transition: all .18s;
  white-space: nowrap; cursor: pointer;
}
.c-nav-logout:hover { background: var(--rose); color: #fff; border-color: var(--rose); }

/* ── SIDEBAR ── */
.c-sidebar {
  position: fixed; top: var(--nav-h); left: 0; bottom: 0;
  width: var(--sidebar-w); background: var(--surface);
  border-right: 1px solid var(--border);
  padding: 20px 0 28px;
  display: flex; flex-direction: column;
  overflow-y: auto;
}
.c-sidebar-section {
  font-size: .65rem; font-weight: 700; letter-spacing: 1.6px;
  text-transform: uppercase; color: var(--text-3);
  padding: 16px 22px 7px;
}
.c-link {
  display: flex; align-items: center; gap: 12px;
  padding: 10px 22px; color: var(--text-2); font-size: .88rem;
  font-weight: 600; border-left: 3px solid transparent;
  transition: all .17s var(--ease); margin: 1px 0;
}
.c-link i { font-size: 1.05rem; flex-shrink: 0; }
.c-link:hover { background: var(--green-pale); color: var(--green); border-left-color: rgba(21,128,61,.3); }
.c-link.active { background: var(--green-pale); color: var(--green); border-left-color: var(--green-mid); font-weight: 700; }
.c-link .c-badge {
  margin-left: auto; background: #f59e0b; color: #fff;
  font-size: .62rem; font-weight: 700; padding: 1px 7px;
  border-radius: 99px; min-width: 18px; text-align: center;
}
.c-sidebar-footer {
  margin-top: auto; padding: 18px 22px;
  border-top: 1px solid var(--border);
}
.c-foot-avatar {
  width: 40px; height: 40px; border-radius: 12px;
  background: linear-gradient(135deg, var(--green-mid), #0d9488);
  display: flex; align-items: center; justify-content: center;
  font-weight: 700; font-size: .9rem; color: #fff;
  font-family: 'Sora', sans-serif; flex-shrink: 0;
}
.c-foot-name { font-size: .85rem; font-weight: 700; color: var(--text); font-family: 'Sora', sans-serif; }
.c-foot-role { font-size: .7rem; color: var(--green-mid); font-weight: 600; margin-top: 1px; }

/* ── MAIN ── */
.c-main {
  margin-left: var(--sidebar-w);
  margin-top: var(--nav-h);
  padding: 30px 32px 56px;
  min-height: calc(100vh - var(--nav-h));
  animation: fadeSlide .38s var(--ease) both;
}
@keyframes fadeSlide {
  from { opacity: 0; transform: translateY(14px); }
  to   { opacity: 1; transform: translateY(0); }
}

/* ── PAGE HEADER ── */
.c-page-hdr { display: flex; align-items: flex-start; justify-content: space-between; margin-bottom: 26px; gap: 16px; flex-wrap: wrap; }
.c-page-hdr h2 { font-size: 1.5rem; font-weight: 800; letter-spacing: -.3px; }
.c-page-hdr p { font-size: .86rem; color: var(--text-2); margin-top: 3px; }

/* ── WELCOME BANNER ── */
.c-banner {
  background: var(--navy);
  background-image: radial-gradient(ellipse at 80% 50%, rgba(34,197,94,.18) 0%, transparent 55%),
                    radial-gradient(ellipse at 20% 80%, rgba(13,148,136,.12) 0%, transparent 50%);
  border-radius: var(--radius); padding: 28px 32px;
  color: #fff; margin-bottom: 26px; position: relative; overflow: hidden;
}
.c-banner::after {
  content: '\F4B2';
  font-family: "bootstrap-icons";
  font-size: 140px; position: absolute; right: 24px; bottom: -20px;
  opacity: .04; color: #fff; pointer-events: none;
}
.c-banner-title { font-family: 'Sora', sans-serif; font-size: 1.45rem; font-weight: 800; margin-bottom: 5px; }
.c-banner-sub { font-size: .88rem; opacity: .65; }
.c-banner-alert {
  display: inline-flex; align-items: center; gap: 8px; margin-top: 14px;
  background: rgba(245,158,11,.18); border: 1px solid rgba(245,158,11,.35);
  color: #fde68a; border-radius: 99px; font-size: .82rem;
  font-weight: 600; padding: 5px 16px;
}
.c-banner-alert a { color: #fff; font-weight: 700; }

/* ── STAT CARDS ── */
.stat-row { display: grid; grid-template-columns: repeat(4, 1fr); gap: 14px; margin-bottom: 24px; }
.stat-card {
  background: var(--surface); border: 1px solid var(--border);
  border-radius: var(--radius); padding: 20px 18px;
  display: flex; align-items: center; gap: 14px;
  box-shadow: var(--shadow-sm); transition: all .22s var(--ease);
}
.stat-card:hover { box-shadow: var(--shadow); transform: translateY(-3px); }
.stat-icon {
  width: 50px; height: 50px; border-radius: 13px; flex-shrink: 0;
  display: flex; align-items: center; justify-content: center; font-size: 1.3rem;
}
.stat-val { font-family: 'Sora', sans-serif; font-size: 1.7rem; font-weight: 800; line-height: 1; }
.stat-lbl { font-size: .76rem; color: var(--text-2); margin-top: 3px; font-weight: 600; }
.si-green .stat-icon  { background: var(--green-light); color: var(--green); }
.si-green .stat-val   { color: var(--green); }
.si-amber .stat-icon  { background: var(--amber-light); color: var(--amber); }
.si-amber .stat-val   { color: var(--amber); }
.si-rose  .stat-icon  { background: var(--rose-light); color: var(--rose); }
.si-rose  .stat-val   { color: var(--rose); }
.si-sky   .stat-icon  { background: var(--sky-light); color: var(--sky); }
.si-sky   .stat-val   { color: var(--sky); }

/* ── CARDS ── */
.c-card {
  background: var(--surface); border: 1px solid var(--border);
  border-radius: var(--radius); box-shadow: var(--shadow-sm);
  overflow: hidden; transition: box-shadow .22s var(--ease);
}
.c-card:hover { box-shadow: var(--shadow); }
.c-card-hdr {
  padding: 16px 20px 14px; border-bottom: 1px solid var(--border);
  display: flex; align-items: center; justify-content: space-between;
}
.c-card-hdr h6 { font-size: .9rem; font-weight: 700; margin: 0; display: flex; align-items: center; gap: 8px; font-family: 'Sora', sans-serif; }
.c-card-body { padding: 20px; }

/* ── QUICK ACTIONS ── */
.qa-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 12px; }
.qa-tile {
  display: flex; flex-direction: column; align-items: center;
  gap: 9px; padding: 18px 12px; border-radius: var(--radius-sm);
  background: var(--surface-2); border: 1.5px solid var(--border);
  transition: all .2s var(--ease); cursor: pointer;
  text-decoration: none; color: var(--text);
}
.qa-tile:hover { border-color: var(--green-mid); background: var(--green-pale); color: var(--green); transform: translateY(-2px); box-shadow: var(--shadow-sm); }
.qa-icon {
  width: 46px; height: 46px; border-radius: 12px;
  display: flex; align-items: center; justify-content: center; font-size: 1.2rem;
}
.qa-lbl { font-size: .8rem; font-weight: 700; font-family: 'Sora', sans-serif; text-align: center; }

/* ── TABLE ── */
.c-table { width: 100%; border-collapse: collapse; }
.c-table thead th {
  font-size: .7rem; font-weight: 700; text-transform: uppercase; letter-spacing: .8px;
  color: var(--text-3); background: var(--surface-2);
  padding: 11px 16px; border-bottom: 1px solid var(--border); white-space: nowrap;
}
.c-table tbody td { padding: 13px 16px; font-size: .875rem; vertical-align: middle; border-bottom: 1px solid #f5f2ec; }
.c-table tbody tr:last-child td { border-bottom: none; }
.c-table tbody tr { transition: background .13s; }
.c-table tbody tr:hover { background: var(--green-pale); }

/* ── BADGES ── */
.b {
  display: inline-flex; align-items: center; gap: 4px;
  font-size: .7rem; font-weight: 700; letter-spacing: .3px;
  padding: 3px 10px; border-radius: 99px; white-space: nowrap;
}
.b-green  { background: var(--green-light); color: var(--green-dark); }
.b-amber  { background: var(--amber-light); color: #78350f; }
.b-rose   { background: var(--rose-light); color: #991b1b; }
.b-sky    { background: var(--sky-light); color: #075985; }
.b-slate  { background: #f5f5f4; color: #57534e; }
.b-teal   { background: #ccfbf1; color: #134e4a; }

/* ── BUTTONS ── */
.btn-c {
  display: inline-flex; align-items: center; gap: 6px;
  font-family: 'Nunito', sans-serif; font-weight: 700;
  font-size: .83rem; padding: 7px 16px; border-radius: var(--radius-sm);
  cursor: pointer; border: none; transition: all .18s var(--ease); white-space: nowrap;
}
.btn-c-green { background: var(--green-mid); color: #fff; box-shadow: 0 2px 8px rgba(22,163,74,.3); }
.btn-c-green:hover { background: var(--green); transform: translateY(-1px); }
.btn-c-amber { background: var(--amber); color: #fff; }
.btn-c-amber:hover { background: #b45309; transform: translateY(-1px); }
.btn-c-ghost { background: transparent; color: var(--text-2); border: 1.5px solid var(--border); }
.btn-c-ghost:hover { background: var(--surface-2); border-color: #c7c3bb; color: var(--text); }
.btn-c-sm { padding: 5px 12px; font-size: .78rem; border-radius: 8px; }

/* ── PROFILE ── */
.profile-hero {
  background: linear-gradient(135deg, var(--navy) 0%, #1f5c4a 100%);
  border-radius: 12px; padding: 20px; color: #fff;
  display: flex; align-items: center; gap: 16px; margin-bottom: 20px;
}
.profile-av {
  width: 60px; height: 60px; border-radius: 16px; flex-shrink: 0;
  background: rgba(255,255,255,.15); backdrop-filter: blur(4px);
  display: flex; align-items: center; justify-content: center;
  font-size: 1.6rem; font-weight: 800; color: #fff;
  font-family: 'Sora', sans-serif; border: 2px solid rgba(255,255,255,.25);
}
.profile-name { font-family: 'Sora', sans-serif; font-size: 1rem; font-weight: 700; }
.profile-email { font-size: .78rem; opacity: .65; margin-top: 2px; }
.profile-badge {
  display: inline-flex; align-items: center; gap: 4px; margin-top: 6px;
  background: rgba(34,197,94,.2); border: 1px solid rgba(34,197,94,.35);
  color: #86efac; border-radius: 99px; font-size: .65rem;
  font-weight: 700; padding: 2px 9px; letter-spacing: .4px;
}
.info-row { display: flex; justify-content: space-between; align-items: center; padding: 10px 0; font-size: .87rem; border-bottom: 1px solid var(--border); }
.info-row:last-child { border-bottom: none; }
.info-lbl { color: var(--text-2); display: flex; align-items: center; gap: 7px; font-weight: 600; }
.info-val { font-weight: 700; color: var(--text); }

/* ── LAYOUT ── */
.row-2 { display: grid; grid-template-columns: 1fr 1fr; gap: 20px; }
.row-21 { display: grid; grid-template-columns: 2fr 1fr; gap: 20px; align-items: start; }
.mt-6 { margin-top: 24px; }
</style>
</head>
<body>

<!-- NAV -->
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
    <a href="cart.jsp" class="c-nav-icon" title="Cart">
      <i class="bi bi-cart3"></i>
      <% if(cartCount > 0){ %><span class="c-nav-badge"><%= cartCount %></span><% } %>
    </a>
    <a href="profile.jsp" class="c-nav-icon" title="Profile"><i class="bi bi-person-circle"></i></a>
    <a href="logout" class="c-nav-logout"><i class="bi bi-box-arrow-right"></i> Logout</a>
  </div>
</nav>

<!-- SIDEBAR -->
<aside class="c-sidebar">
  <div class="c-sidebar-section">Navigation</div>
  <a class="c-link <%= cp.contains("customer_dashboard") ? "active" : "" %>" href="customer_dashboard.jsp"><i class="bi bi-speedometer2"></i> Dashboard</a>
  <a class="c-link <%= cp.contains("customer_products") ? "active" : "" %>" href="customer_products.jsp"><i class="bi bi-shop"></i> Browse Products</a>
  <a class="c-link <%= cp.contains("cart") ? "active" : "" %>" href="cart.jsp">
    <i class="bi bi-cart-check"></i> My Cart
    <% if(cartCount > 0){ %><span class="c-badge"><%= cartCount %></span><% } %>
  </a>
  <div class="c-sidebar-section">Orders</div>
  <a class="c-link <%= cp.contains("customer_orders") ? "active" : "" %>" href="customer_orders.jsp"><i class="bi bi-box-seam"></i> My Orders</a>
  <a class="c-link <%= cp.contains("track_order") ? "active" : "" %>" href="track_order.jsp"><i class="bi bi-geo-alt"></i> Track Shipment</a>
  <a class="c-link <%= cp.contains("profile") ? "active" : "" %>" href="profile.jsp"><i class="bi bi-person-badge"></i> My Profile</a>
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

  <!-- Welcome Banner -->
  <div class="c-banner">
    <div class="c-banner-title">Welcome back, <%= user.getName().split(" ")[0] %> 👋</div>
    <div class="c-banner-sub">Here's a snapshot of your account activity today.</div>
    <% if(pendingPayments > 0){ %>
    <div class="c-banner-alert">
      <i class="bi bi-exclamation-circle-fill"></i>
      <span><strong><%= pendingPayments %></strong> order<%= pendingPayments > 1 ? "s" : "" %> awaiting payment —
        <a href="customer_orders.jsp">Pay now →</a></span>
    </div>
    <% } %>
  </div>

  <!-- Stats -->
  <div class="stat-row">
    <div class="stat-card si-sky">
      <div class="stat-icon"><i class="bi bi-shop"></i></div>
      <div><div class="stat-val"><%= totalProducts %></div><div class="stat-lbl">Products Available</div></div>
    </div>
    <div class="stat-card si-green">
      <div class="stat-icon"><i class="bi bi-bag-check"></i></div>
      <div><div class="stat-val"><%= totalOrders %></div><div class="stat-lbl">Total Orders</div></div>
    </div>
    <div class="stat-card si-amber">
      <div class="stat-icon"><i class="bi bi-cart3"></i></div>
      <div><div class="stat-val"><%= cartCount %></div><div class="stat-lbl">Items in Cart</div></div>
    </div>
    <div class="stat-card si-rose">
      <div class="stat-icon"><i class="bi bi-clock-history"></i></div>
      <div><div class="stat-val"><%= pendingPayments %></div><div class="stat-lbl">Pending Payments</div></div>
    </div>
  </div>

  <div class="row-21">
    <!-- Left -->
    <div style="display:flex;flex-direction:column;gap:20px;">

      <!-- Quick Actions -->
      <div class="c-card">
        <div class="c-card-hdr">
          <h6><i class="bi bi-lightning-charge-fill" style="color:var(--amber);"></i> Quick Actions</h6>
        </div>
        <div class="c-card-body">
          <div class="qa-grid">
            <a href="customer_products.jsp" class="qa-tile">
              <div class="qa-icon" style="background:#f0fdf4;color:var(--green-mid);"><i class="bi bi-shop"></i></div>
              <div class="qa-lbl">Browse Products</div>
            </a>
            <a href="cart.jsp" class="qa-tile">
              <div class="qa-icon" style="background:#fef9c3;color:#a16207;"><i class="bi bi-cart-plus"></i></div>
              <div class="qa-lbl">View Cart</div>
            </a>
            <a href="customer_orders.jsp" class="qa-tile">
              <div class="qa-icon" style="background:#e0f2fe;color:var(--sky);"><i class="bi bi-box-seam"></i></div>
              <div class="qa-lbl">My Orders</div>
            </a>
            <a href="track_order.jsp" class="qa-tile">
              <div class="qa-icon" style="background:#fce7f3;color:#be185d;"><i class="bi bi-geo-alt"></i></div>
              <div class="qa-lbl">Track Shipment</div>
            </a>
          </div>
        </div>
      </div>

      <!-- Recent Orders -->
      <div class="c-card">
        <div class="c-card-hdr">
          <h6><i class="bi bi-clock-history" style="color:var(--sky);"></i> Recent Orders</h6>
          <a href="customer_orders.jsp" class="btn-c btn-c-ghost btn-c-sm">View All →</a>
        </div>
        <table class="c-table">
          <thead>
            <tr>
              <th>Order ID</th>
              <th>Amount</th>
              <th>Status</th>
              <th>Payment</th>
            </tr>
          </thead>
          <tbody>
          <%
          boolean hasRecent = false;
          while(recentRs.next()) {
            hasRecent = true;
            String payStatus = recentRs.getString("pay_status");
            String orderStatus = recentRs.getString("status");
            if(orderStatus == null) orderStatus = "PLACED";
          %>
          <tr>
            <td><span style="font-family:'Sora',sans-serif;font-weight:700;">#<%= recentRs.getInt("order_id") %></span></td>
            <td><strong>&#8377; <%= String.format("%.2f", recentRs.getDouble("total_amount")) %></strong></td>
            <td>
              <% if("REJECTED".equals(orderStatus)){ %><span class="b b-rose"><%= orderStatus %></span>
              <% } else if("ACCEPTED".equals(orderStatus)||"APPROVED".equals(orderStatus)){ %><span class="b b-green"><%= orderStatus %></span>
              <% } else { %><span class="b b-amber"><%= orderStatus %></span>
              <% } %>
            </td>
            <td>
              <% if("SUCCESS".equals(payStatus)){ %><span class="b b-green"><i class="bi bi-check-circle-fill"></i> Paid</span>
              <% } else { %><span class="b b-rose"><i class="bi bi-clock"></i> Unpaid</span>
              <% } %>
            </td>
          </tr>
          <% } %>
          <% if(!hasRecent){ %>
          <tr>
            <td colspan="4" style="text-align:center;padding:32px;color:var(--text-3);font-size:.88rem;">
              No orders yet. <a href="customer_products.jsp" style="color:var(--green-mid);font-weight:700;">Start shopping →</a>
            </td>
          </tr>
          <% } %>
          </tbody>
        </table>
      </div>
    </div>

    <!-- Right: Profile -->
    <div class="c-card">
      <div class="c-card-hdr">
        <h6><i class="bi bi-person-circle" style="color:var(--green-mid);"></i> My Profile</h6>
        <a href="profile.jsp" class="btn-c btn-c-ghost btn-c-sm">Edit</a>
      </div>
      <div class="c-card-body">
        <div class="profile-hero">
          <div class="profile-av"><%= user.getName().substring(0,1).toUpperCase() %></div>
          <div>
            <div class="profile-name"><%= user.getName() %></div>
            <div class="profile-email"><%= user.getEmail() %></div>
            <div class="profile-badge"><i class="bi bi-shield-check"></i> CUSTOMER</div>
          </div>
        </div>
        <div>
          <div class="info-row">
            <span class="info-lbl"><i class="bi bi-telephone"></i> Phone</span>
            <span class="info-val"><%= user.getPhone()!=null&&!user.getPhone().isEmpty()?user.getPhone():"—" %></span>
          </div>
          <div class="info-row">
            <span class="info-lbl"><i class="bi bi-geo-alt"></i> City</span>
            <span class="info-val"><%= user.getCity()!=null&&!user.getCity().isEmpty()?user.getCity():"—" %></span>
          </div>
          <div class="info-row">
            <span class="info-lbl"><i class="bi bi-map"></i> State</span>
            <span class="info-val"><%= user.getState()!=null&&!user.getState().isEmpty()?user.getState():"—" %></span>
          </div>
          <div class="info-row">
            <span class="info-lbl"><i class="bi bi-mailbox"></i> Pincode</span>
            <span class="info-val"><%= user.getPincode()!=null&&!user.getPincode().isEmpty()?user.getPincode():"—" %></span>
          </div>
        </div>
        <a href="profile.jsp" class="btn-c btn-c-green" style="width:100%;justify-content:center;margin-top:18px;">
          <i class="bi bi-pencil-square"></i> Update Profile
        </a>
      </div>
    </div>
  </div>

</main>
</body>
</html>
