<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*,util.DBConnection,model.User" %>
<%
User user = (User) session.getAttribute("user");
if (user == null || !"SELLER".equals(user.getRole())) {
    response.sendRedirect("login.jsp");
    return;
}
Connection con = DBConnection.getConnection();

PreparedStatement totalOrdersPs = con.prepareStatement("SELECT COUNT(*) FROM orders WHERE seller_id=?");
totalOrdersPs.setInt(1, user.getUserId()); ResultSet totalRs = totalOrdersPs.executeQuery(); totalRs.next();
int totalOrders = totalRs.getInt(1);

PreparedStatement revenuePs = con.prepareStatement(
    "SELECT SUM(total_amount) FROM orders WHERE seller_id=? AND shipment_status='DELIVERED'");
revenuePs.setInt(1, user.getUserId()); ResultSet revenueRs = revenuePs.executeQuery(); revenueRs.next();
double totalRevenue = revenueRs.getDouble(1);

PreparedStatement cancelPs = con.prepareStatement("SELECT COUNT(*) FROM orders WHERE seller_id=? AND status='REJECTED'");
cancelPs.setInt(1, user.getUserId()); ResultSet cancelRs = cancelPs.executeQuery(); cancelRs.next();
int cancelled = cancelRs.getInt(1);
double cancelPercent = totalOrders > 0 ? (cancelled * 100.0) / totalOrders : 0;

PreparedStatement deliveredPs = con.prepareStatement("SELECT COUNT(*) FROM orders WHERE seller_id=? AND shipment_status='DELIVERED'");
deliveredPs.setInt(1, user.getUserId()); ResultSet delRs = deliveredPs.executeQuery(); delRs.next();
int delivered = delRs.getInt(1);

PreparedStatement dailyPs = con.prepareStatement(
    "SELECT DATE(order_date) d, COUNT(*) c FROM orders WHERE seller_id=? GROUP BY DATE(order_date) ORDER BY d DESC LIMIT 10");
dailyPs.setInt(1, user.getUserId()); ResultSet rs = dailyPs.executeQuery();

PreparedStatement monthlyPs = con.prepareStatement(
    "SELECT MONTH(order_date) m, YEAR(order_date) y, COUNT(*) c FROM orders WHERE seller_id=? GROUP BY YEAR(order_date), MONTH(order_date) ORDER BY y DESC, m DESC");
monthlyPs.setInt(1, user.getUserId()); ResultSet rs2 = monthlyPs.executeQuery();

PreparedStatement topPs = con.prepareStatement(
    "SELECT p.name, SUM(oi.quantity) total_sold FROM order_items oi " +
    "JOIN orders o ON oi.order_id=o.order_id JOIN products p ON oi.product_id=p.product_id " +
    "WHERE o.seller_id=? AND o.shipment_status='DELIVERED' GROUP BY p.product_id ORDER BY total_sold DESC LIMIT 5");
topPs.setInt(1, user.getUserId()); ResultSet topRs = topPs.executeQuery();

String cp = request.getRequestURI();
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Sales Analytics — Seller Panel</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&family=DM+Sans:opsz,wght@9..40,400;9..40,500;9..40,600&display=swap" rel="stylesheet">
<link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
<style>/* ====================================================
   LOGISTICS SMS — SELLER PANEL DESIGN SYSTEM
   Theme: Deep Slate + Indigo — Professional SaaS
   ==================================================== */
@import url('https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:ital,wght@0,400;0,500;0,600;0,700;0,800;1,400&family=DM+Sans:opsz,wght@9..40,400;9..40,500;9..40,600&display=swap');

/* ── TOKENS ── */
:root {
  --sidebar-bg:     #0f1923;
  --sidebar-hover:  #1a2636;
  --sidebar-active: #1e3a5f;
  --sidebar-w:      256px;
  --nav-h:          60px;

  --indigo:         #6366f1;
  --indigo-light:   #818cf8;
  --indigo-pale:    #eef2ff;
  --emerald:        #10b981;
  --amber:          #f59e0b;
  --rose:           #f43f5e;
  --sky:            #0ea5e9;

  --bg:             #f4f6fa;
  --surface:        #ffffff;
  --surface-2:      #f8fafc;
  --border:         #e5e9f2;
  --text:           #111827;
  --text-2:         #4b5563;
  --text-3:         #9ca3af;
  --shadow-sm:      0 1px 4px rgba(0,0,0,.06), 0 1px 2px rgba(0,0,0,.04);
  --shadow:         0 4px 20px rgba(0,0,0,.08), 0 2px 6px rgba(0,0,0,.04);
  --shadow-lg:      0 12px 40px rgba(0,0,0,.13), 0 4px 12px rgba(0,0,0,.06);
  --radius:         14px;
  --radius-sm:      8px;
  --ease:           cubic-bezier(.4,0,.2,1);
}

/* ── RESET ── */
*, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
html { scroll-behavior: smooth; }
body {
  font-family: 'DM Sans', sans-serif;
  background: var(--bg);
  color: var(--text);
  -webkit-font-smoothing: antialiased;
  font-size: 14.5px;
  line-height: 1.6;
}
h1,h2,h3,h4,h5,h6 { font-family: 'Plus Jakarta Sans', sans-serif; font-weight: 700; }
a { text-decoration: none; color: inherit; }
::-webkit-scrollbar { width: 5px; }
::-webkit-scrollbar-track { background: transparent; }
::-webkit-scrollbar-thumb { background: #d1d5db; border-radius: 99px; }

/* ── TOP NAV ── */
.s-nav {
  position: fixed; top: 0; left: 0; right: 0;
  height: var(--nav-h); z-index: 900;
  background: var(--sidebar-bg);
  display: flex; align-items: center;
  padding: 0 20px 0 0;
  box-shadow: 0 1px 0 rgba(255,255,255,.06);
}
.s-nav-brand {
  width: var(--sidebar-w); flex-shrink: 0;
  display: flex; align-items: center; gap: 10px;
  padding: 0 20px;
  font-family: 'Plus Jakarta Sans', sans-serif;
  font-weight: 800; font-size: .95rem; color: #fff;
  border-right: 1px solid rgba(255,255,255,.07);
  height: 100%;
}
.s-nav-brand .brand-dot {
  width: 32px; height: 32px; border-radius: 9px;
  background: linear-gradient(135deg, var(--indigo), var(--indigo-light));
  display: flex; align-items: center; justify-content: center;
  font-size: 1rem; flex-shrink: 0;
}
.s-nav-brand .brand-sub {
  font-size: .6rem; font-weight: 600; letter-spacing: 1.2px;
  text-transform: uppercase; color: var(--indigo-light);
  margin-left: 2px;
}
.s-nav-right {
  margin-left: auto; display: flex; align-items: center; gap: 8px;
}
.s-nav-icon {
  width: 36px; height: 36px; border-radius: 9px;
  background: rgba(255,255,255,.07); border: 1px solid rgba(255,255,255,.1);
  color: #cbd5e1; display: flex; align-items: center; justify-content: center;
  font-size: 1rem; cursor: pointer; transition: all .2s var(--ease);
}
.s-nav-icon:hover { background: rgba(255,255,255,.14); color: #fff; }
.s-nav-logout {
  padding: 6px 14px; font-size: .8rem; font-weight: 600;
  font-family: 'DM Sans', sans-serif;
  background: rgba(244,63,94,.14); border: 1px solid rgba(244,63,94,.3);
  color: #fca5a5; border-radius: 8px; cursor: pointer;
  transition: all .2s var(--ease); white-space: nowrap;
}
.s-nav-logout:hover { background: var(--rose); color: #fff; border-color: var(--rose); }
.s-nav-user {
  display: flex; align-items: center; gap: 8px; padding: 0 8px;
  color: #cbd5e1; font-size: .82rem;
}
.s-nav-user .avatar-sm {
  width: 32px; height: 32px; border-radius: 50%;
  background: linear-gradient(135deg, var(--indigo), #8b5cf6);
  display: flex; align-items: center; justify-content: center;
  font-weight: 700; font-size: .8rem; color: #fff;
  font-family: 'Plus Jakarta Sans', sans-serif;
}

/* ── SIDEBAR ── */
.s-sidebar {
  position: fixed; top: var(--nav-h); left: 0; bottom: 0;
  width: var(--sidebar-w);
  background: var(--sidebar-bg);
  overflow-y: auto; padding: 16px 0 24px;
  display: flex; flex-direction: column;
}
.s-sidebar::-webkit-scrollbar { width: 3px; }
.s-sidebar::-webkit-scrollbar-thumb { background: rgba(255,255,255,.1); }
.s-sidebar-section {
  font-size: .65rem; font-weight: 700; letter-spacing: 1.5px;
  text-transform: uppercase; color: #4b5e72;
  padding: 14px 20px 6px;
}
.s-link {
  display: flex; align-items: center; gap: 11px;
  padding: 10px 20px; color: #8a9bb0; font-size: .875rem;
  font-weight: 500; border-left: 3px solid transparent;
  transition: all .18s var(--ease); cursor: pointer;
}
.s-link i { font-size: 1.05rem; flex-shrink: 0; }
.s-link:hover { background: var(--sidebar-hover); color: #cbd5e1; border-left-color: rgba(99,102,241,.4); }
.s-link.active {
  background: var(--sidebar-active);
  color: #fff; border-left-color: var(--indigo);
  font-weight: 600;
}
.s-link .s-badge {
  margin-left: auto; background: var(--rose); color: #fff;
  font-size: .62rem; font-weight: 700; padding: 1px 6px;
  border-radius: 99px; min-width: 18px; text-align: center;
}
.s-sidebar-footer {
  margin-top: auto; padding: 16px 20px;
  border-top: 1px solid rgba(255,255,255,.07);
}
.s-sidebar-footer .foot-name {
  font-size: .82rem; font-weight: 600; color: #cbd5e1;
  font-family: 'Plus Jakarta Sans', sans-serif;
}
.s-sidebar-footer .foot-role {
  font-size: .7rem; color: var(--indigo-light); margin-top: 1px;
}

/* ── MAIN CONTENT ── */
.s-main {
  margin-left: var(--sidebar-w);
  margin-top: var(--nav-h);
  padding: 28px 30px 50px;
  min-height: calc(100vh - var(--nav-h));
  animation: fadeUp .35s var(--ease) both;
}
@keyframes fadeUp {
  from { opacity: 0; transform: translateY(12px); }
  to   { opacity: 1; transform: translateY(0); }
}

/* ── PAGE HEADER ── */
.page-hdr { display: flex; align-items: flex-start; justify-content: space-between; margin-bottom: 24px; gap: 16px; flex-wrap: wrap; }
.page-hdr-left h2 { font-size: 1.45rem; font-weight: 800; letter-spacing: -.3px; }
.page-hdr-left p { font-size: .85rem; color: var(--text-2); margin-top: 3px; }

/* ── STAT CARDS ── */
.stat-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 14px; margin-bottom: 24px; }
.stat-card {
  background: var(--surface); border: 1px solid var(--border);
  border-radius: var(--radius); padding: 18px 20px;
  display: flex; align-items: center; gap: 14px;
  box-shadow: var(--shadow-sm); transition: all .22s var(--ease);
}
.stat-card:hover { box-shadow: var(--shadow); transform: translateY(-2px); }
.stat-icon {
  width: 48px; height: 48px; border-radius: 13px; flex-shrink: 0;
  display: flex; align-items: center; justify-content: center; font-size: 1.3rem;
}
.stat-val {
  font-family: 'Plus Jakarta Sans', sans-serif;
  font-size: 1.65rem; font-weight: 800; line-height: 1; color: var(--text);
}
.stat-lbl { font-size: .75rem; color: var(--text-2); margin-top: 3px; font-weight: 500; }
.si-indigo .stat-icon { background: #eef2ff; color: #4f46e5; }
.si-emerald .stat-icon { background: #d1fae5; color: #059669; }
.si-amber .stat-icon { background: #fef3c7; color: #d97706; }
.si-rose .stat-icon { background: #ffe4e6; color: #e11d48; }
.si-sky .stat-icon { background: #e0f2fe; color: #0284c7; }
.si-violet .stat-icon { background: #ede9fe; color: #7c3aed; }
.si-indigo .stat-val { color: #4f46e5; }
.si-emerald .stat-val { color: #059669; }
.si-amber .stat-val { color: #d97706; }
.si-rose .stat-val { color: #e11d48; }

/* ── CARDS ── */
.s-card {
  background: var(--surface); border: 1px solid var(--border);
  border-radius: var(--radius); box-shadow: var(--shadow-sm);
  overflow: hidden; transition: box-shadow .22s var(--ease);
}
.s-card:hover { box-shadow: var(--shadow); }
.s-card-hdr {
  padding: 16px 20px 14px;
  border-bottom: 1px solid var(--border);
  display: flex; align-items: center; justify-content: space-between;
}
.s-card-hdr h6 { font-size: .9rem; font-weight: 700; margin: 0; display: flex; align-items: center; gap: 7px; }
.s-card-body { padding: 20px; }

/* ── WELCOME BANNER ── */
.welcome-banner {
  background: linear-gradient(125deg, #0f1923 0%, #1e3a5f 50%, #1a3055 100%);
  border-radius: var(--radius); padding: 26px 30px;
  color: #fff; margin-bottom: 24px; position: relative; overflow: hidden;
}
.welcome-banner::after {
  content: '';
  position: absolute; right: -60px; top: -60px;
  width: 240px; height: 240px; border-radius: 50%;
  background: radial-gradient(circle, rgba(99,102,241,.25) 0%, transparent 70%);
}
.welcome-banner::before {
  content: '';
  position: absolute; right: 160px; bottom: -30px;
  width: 120px; height: 120px; border-radius: 50%;
  background: radial-gradient(circle, rgba(16,185,129,.12) 0%, transparent 70%);
}
.wb-title { font-size: 1.4rem; font-weight: 800; font-family: 'Plus Jakarta Sans', sans-serif; margin-bottom: 4px; }
.wb-sub { font-size: .85rem; opacity: .65; }
.wb-alert {
  display: inline-flex; align-items: center; gap: 7px; margin-top: 14px;
  background: rgba(245,158,11,.15); border: 1px solid rgba(245,158,11,.3);
  color: #fcd34d; border-radius: 99px; font-size: .8rem; padding: 5px 14px;
}
.wb-alert a { color: #fff; font-weight: 700; }

/* ── TABLE ── */
.s-table-wrap {
  border-radius: var(--radius); overflow: hidden;
  border: 1px solid var(--border); box-shadow: var(--shadow-sm);
  background: var(--surface);
}
.s-table { width: 100%; border-collapse: collapse; }
.s-table thead th {
  font-size: .68rem; font-weight: 700; text-transform: uppercase;
  letter-spacing: .8px; color: var(--text-3); background: var(--surface-2);
  padding: 11px 20px; border-bottom: 1px solid var(--border);
  white-space: nowrap; text-align: center;
}
.s-table tbody td {
  padding: 14px 20px; font-size: .875rem; vertical-align: middle;
  border-bottom: 1px solid #f1f5f9; color: var(--text);
  text-align: center;
}
.s-table tbody tr:last-child td { border-bottom: none; }
.s-table tbody tr { transition: background .14s; }
.s-table tbody tr:hover { background: #f9faff; }

/* ── BADGES ── */
.b {
  display: inline-flex; align-items: center; gap: 4px;
  font-size: .69rem; font-weight: 700; letter-spacing: .4px;
  padding: 3px 9px; border-radius: 99px; white-space: nowrap;
}
.b-indigo   { background: #eef2ff; color: #4338ca; }
.b-emerald  { background: #d1fae5; color: #065f46; }
.b-amber    { background: #fef3c7; color: #92400e; }
.b-rose     { background: #ffe4e6; color: #9f1239; }
.b-sky      { background: #e0f2fe; color: #075985; }
.b-slate    { background: #f1f5f9; color: #475569; }
.b-teal     { background: #ccfbf1; color: #115e59; }
.b-violet   { background: #ede9fe; color: #5b21b6; }
.b-green    { background: #dcfce7; color: #14532d; }

/* ── BUTTONS ── */
.btn-s {
  display: inline-flex; align-items: center; gap: 6px;
  font-family: 'DM Sans', sans-serif; font-weight: 600;
  font-size: .82rem; padding: 7px 15px; border-radius: var(--radius-sm);
  cursor: pointer; border: none; transition: all .18s var(--ease); white-space: nowrap;
}
.btn-s-indigo { background: var(--indigo); color: #fff; box-shadow: 0 2px 8px rgba(99,102,241,.3); }
.btn-s-indigo:hover { background: #4f46e5; transform: translateY(-1px); box-shadow: 0 4px 14px rgba(99,102,241,.4); }
.btn-s-emerald { background: var(--emerald); color: #fff; box-shadow: 0 2px 8px rgba(16,185,129,.3); }
.btn-s-emerald:hover { background: #059669; transform: translateY(-1px); }
.btn-s-rose { background: var(--rose); color: #fff; box-shadow: 0 2px 8px rgba(244,63,94,.3); }
.btn-s-rose:hover { background: #e11d48; transform: translateY(-1px); }
.btn-s-amber { background: var(--amber); color: #fff; }
.btn-s-amber:hover { background: #d97706; transform: translateY(-1px); }
.btn-s-ghost { background: transparent; color: var(--text-2); border: 1.5px solid var(--border); }
.btn-s-ghost:hover { background: var(--surface-2); border-color: #cbd5e1; color: var(--text); }
.btn-s-sm { padding: 5px 11px; font-size: .76rem; border-radius: 7px; }
.btn-s-xs { padding: 3px 8px; font-size: .72rem; border-radius: 6px; }
.btn-s-icon { width: 32px; height: 32px; padding: 0; justify-content: center; border-radius: 8px; }
.btn-s-full { width: 100%; justify-content: center; }

/* ── FORMS ── */
.s-label {
  font-size: .72rem; font-weight: 700; text-transform: uppercase;
  letter-spacing: .6px; color: var(--text-2); display: block; margin-bottom: 5px;
}
.s-input {
  width: 100%; padding: 9px 12px; font-size: .9rem;
  background: var(--surface-2); border: 1.5px solid var(--border);
  border-radius: var(--radius-sm); color: var(--text);
  font-family: 'DM Sans', sans-serif; transition: all .18s var(--ease); outline: none;
}
.s-input:focus { background: #fff; border-color: var(--indigo); box-shadow: 0 0 0 3px rgba(99,102,241,.12); }
.s-input::placeholder { color: var(--text-3); }
.s-fg { margin-bottom: 16px; position: relative; }
.pw-eye { position: absolute; right: 11px; top: 9px; cursor: pointer; color: var(--text-3); font-size: .95rem; transition: color .15s; }
.pw-eye:hover { color: var(--indigo); }

/* ── ALERTS / TOASTS ── */
.s-toast {
  position: fixed; top: 72px; left: 50%; transform: translateX(-50%);
  z-index: 2000; display: flex; align-items: center; gap: 9px;
  padding: 11px 22px; border-radius: 10px; font-size: .875rem; font-weight: 600;
  font-family: 'DM Sans', sans-serif; box-shadow: var(--shadow-lg);
  animation: toastIn .3s var(--ease);
}
@keyframes toastIn { from { opacity:0; transform: translateX(-50%) translateY(-8px); } to { opacity:1; transform: translateX(-50%) translateY(0); } }
.s-toast-success { background: var(--emerald); color: #fff; }
.s-toast-error   { background: var(--rose); color: #fff; }
.s-toast-info    { background: var(--indigo); color: #fff; }

.s-alert-strip {
  display: flex; align-items: center; gap: 10px;
  padding: 12px 16px; border-radius: 10px; font-size: .875rem; margin-bottom: 18px;
}
.s-alert-warn { background: #fef3c7; border: 1px solid #fde68a; color: #92400e; }
.s-alert-ok   { background: #d1fae5; border: 1px solid #6ee7b7; color: #065f46; }
.s-alert-err  { background: #ffe4e6; border: 1px solid #fecdd3; color: #9f1239; }
.s-alert-strip i { font-size: 1.1rem; flex-shrink: 0; }

/* ── FILTER CHIPS ── */
.chip-row { display: flex; gap: 7px; flex-wrap: wrap; margin-bottom: 18px; }
.chip {
  padding: 5px 14px; border-radius: 99px; font-size: .78rem; font-weight: 600;
  cursor: pointer; border: 1.5px solid var(--border); background: var(--surface);
  color: var(--text-2); transition: all .16s var(--ease); white-space: nowrap;
}
.chip:hover { border-color: var(--indigo); color: var(--indigo); }
.chip.on { background: var(--indigo); color: #fff; border-color: var(--indigo); }
.chip.on-amber { background: var(--amber); color: #fff; border-color: var(--amber); }
.chip.on-emerald { background: var(--emerald); color: #fff; border-color: var(--emerald); }
.chip.on-rose { background: var(--rose); color: #fff; border-color: var(--rose); }

/* ── SEARCH ── */
.s-search { position: relative; max-width: 320px; margin-bottom: 18px; }
.s-search input {
  width: 100%; padding: 9px 12px 9px 36px;
  background: var(--surface); border: 1.5px solid var(--border);
  border-radius: 10px; font-size: .875rem; color: var(--text);
  font-family: 'DM Sans', sans-serif; outline: none; transition: all .18s var(--ease);
}
.s-search input:focus { border-color: var(--indigo); box-shadow: 0 0 0 3px rgba(99,102,241,.1); }
.s-search i { position: absolute; left: 11px; top: 50%; transform: translateY(-50%); color: var(--text-3); }

/* ── QUICK ACTION TILES ── */
.qa-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 12px; }
.qa-tile {
  background: var(--surface); border: 1px solid var(--border);
  border-radius: var(--radius); padding: 18px 14px; text-align: center;
  text-decoration: none; color: var(--text); display: block;
  transition: all .22s var(--ease); box-shadow: var(--shadow-sm);
}
.qa-tile:hover { box-shadow: var(--shadow); transform: translateY(-3px); color: var(--text); }
.qa-icon {
  width: 48px; height: 48px; border-radius: 13px;
  display: flex; align-items: center; justify-content: center;
  font-size: 1.25rem; margin: 0 auto 10px;
}
.qa-lbl { font-size: .8rem; font-weight: 700; font-family: 'Plus Jakarta Sans', sans-serif; }

/* ── LOW STOCK ITEM ── */
.stock-item {
  display: flex; align-items: center; gap: 11px;
  padding: 11px 14px; background: #fff7ed;
  border: 1px solid #fed7aa; border-radius: 10px;
}
.stock-item i { color: #c2410c; font-size: 1.05rem; flex-shrink: 0; }
.stock-name { font-weight: 600; font-size: .875rem; }
.stock-qty  { font-size: .75rem; color: #c2410c; font-weight: 600; }

/* ── MODAL ── */
.s-modal-bg {
  position: fixed; inset: 0; background: rgba(0,0,0,.45);
  backdrop-filter: blur(5px); z-index: 1800;
  display: none; align-items: center; justify-content: center; padding: 20px;
}
.s-modal-bg.open { display: flex; }
.s-modal {
  background: var(--surface); border-radius: 18px; width: 100%;
  max-width: 480px; max-height: 90vh; overflow-y: auto;
  box-shadow: var(--shadow-lg); animation: modalIn .28s var(--ease);
}
.s-modal-lg { max-width: 660px; }
@keyframes modalIn { from { opacity:0; transform: scale(.95) translateY(10px); } to { opacity:1; transform: scale(1) translateY(0); } }
.s-modal-hdr {
  padding: 20px 22px 16px; display: flex; align-items: center; justify-content: space-between;
  border-bottom: 1px solid var(--border);
}
.s-modal-hdr h5 { font-size: .95rem; font-weight: 700; margin: 0; font-family: 'Plus Jakarta Sans', sans-serif; }
.s-modal-x {
  width: 28px; height: 28px; border-radius: 7px; border: none;
  background: var(--surface-2); cursor: pointer; display: flex;
  align-items: center; justify-content: center; font-size: .95rem; color: var(--text-3);
  transition: all .15s;
}
.s-modal-x:hover { background: #fee2e2; color: var(--rose); }
.s-modal-body { padding: 20px 22px; }
.s-modal-foot { padding: 14px 22px; border-top: 1px solid var(--border); display: flex; justify-content: flex-end; gap: 8px; }

/* detail rows */
.d-section { margin-bottom: 16px; }
.d-sec-lbl { font-size: .63rem; font-weight: 700; letter-spacing: 1.2px; text-transform: uppercase; color: var(--text-3); margin-bottom: 8px; }
.d-block { background: var(--surface-2); border-radius: 10px; padding: 12px; }
.d-row { display: flex; justify-content: space-between; align-items: baseline; padding: 5px 0; font-size: .85rem; border-bottom: 1px solid #f1f5f9; }
.d-row:last-child { border-bottom: none; }
.d-lbl { color: var(--text-3); }
.d-val { font-weight: 600; color: var(--text); text-align: right; max-width: 65%; word-break: break-all; }

/* pay panels */
.pay-panel { border-radius: 12px; padding: 16px; text-align: center; }
.pay-panel-ico { width: 46px; height: 46px; border-radius: 50%; display: flex; align-items: center; justify-content: center; margin: 0 auto 10px; font-size: 1.25rem; }
.pp-paid   { background: #d1fae5; border: 1.5px solid #6ee7b7; }
.pp-paid .pay-panel-ico { background: #059669; color: #fff; }
.pp-unpaid { background: #fef3c7; border: 1.5px solid #fde68a; }
.pp-unpaid .pay-panel-ico { background: #d97706; color: #fff; }
.pp-failed { background: #ffe4e6; border: 1.5px solid #fecdd3; }
.pp-failed .pay-panel-ico { background: var(--rose); color: #fff; }

/* ── PROFILE ── */
.p-avatar {
  width: 72px; height: 72px; border-radius: 18px; flex-shrink: 0;
  background: linear-gradient(135deg, var(--indigo), #8b5cf6);
  display: flex; align-items: center; justify-content: center;
  font-size: 1.8rem; font-weight: 800; color: #fff;
  font-family: 'Plus Jakarta Sans', sans-serif;
}
.p-info-row { display: flex; justify-content: space-between; align-items: center; padding: 9px 0; font-size: .875rem; border-bottom: 1px solid var(--border); }
.p-info-row:last-child { border-bottom: none; }
.p-info-lbl { color: var(--text-2); display: flex; align-items: center; gap: 6px; }

/* ── EMPTY STATE ── */
.s-empty { text-align: center; padding: 52px 20px; }
.s-empty i { font-size: 3rem; color: var(--border); display: block; margin-bottom: 12px; }
.s-empty h5 { font-size: .95rem; color: var(--text-2); margin-bottom: 5px; }
.s-empty p { font-size: .82rem; color: var(--text-3); margin-bottom: 18px; }

/* ── CHART CARD ── */
.chart-wrap { padding: 20px; }

/* ── ANALYTICS SUMMARY CARD ── */
.ana-val { font-family: 'Plus Jakarta Sans', sans-serif; font-size: 1.8rem; font-weight: 800; }

/* ── UTILITY ── */
.row-2 { display: grid; grid-template-columns: 1fr 1fr; gap: 20px; }
.row-3 { display: grid; grid-template-columns: 1fr 1fr 1fr; gap: 20px; }
.row-12 { display: grid; grid-template-columns: 1fr 2fr; gap: 20px; align-items: start; }
.row-21 { display: grid; grid-template-columns: 2fr 1fr; gap: 20px; align-items: start; }
.mt-6 { margin-top: 24px; }
.gap-col { display: flex; flex-direction: column; gap: 18px; }
</style>
</head>
<body>

<nav class="s-nav">
  <div class="s-nav-brand">
    <div class="brand-dot"><i class="bi bi-truck-front-fill" style="color:#fff;font-size:.95rem;"></i></div>
    <div><div>Logistics SMS</div><div class="brand-sub">Seller Panel</div></div>
  </div>
  <div class="s-nav-right">
    <div class="s-nav-user">
      <div class="avatar-sm"><%= user.getName().substring(0,1).toUpperCase() %></div>
      <span style="font-weight:600;"><%= user.getName() %></span>
    </div>
    <a href="seller_profile.jsp" class="s-nav-icon"><i class="bi bi-person-circle"></i></a>
    <a href="logout" class="s-nav-logout"><i class="bi bi-box-arrow-right"></i> Logout</a>
  </div>
</nav>

<aside class="s-sidebar">
  <div class="s-sidebar-section">Main Menu</div>
  <a class="s-link" href="seller_dashboard.jsp"><i class="bi bi-speedometer2"></i> Dashboard</a>
  <a class="s-link" href="seller_add_product.jsp"><i class="bi bi-plus-circle"></i> Add Product</a>
  <a class="s-link" href="seller_products.jsp"><i class="bi bi-box-seam"></i> Manage Products</a>
  <div class="s-sidebar-section" style="margin-top:4px;">Operations</div>
  <a class="s-link" href="seller_orders.jsp"><i class="bi bi-clipboard-check"></i> Orders</a>
  <a class="s-link" href="seller_shipment.jsp"><i class="bi bi-truck"></i> Shipment Status</a>
  <a class="s-link active" href="seller_analytics.jsp"><i class="bi bi-graph-up-arrow"></i> Sales Analytics</a>
  <div class="s-sidebar-footer">
    <div class="foot-name"><%= user.getName() %></div>
    <div class="foot-role">Seller Account</div>
  </div>
</aside>

<main class="s-main">
  <div class="page-hdr">
    <div class="page-hdr-left">
      <h2>Sales Analytics</h2>
      <p>Performance insights for your store</p>
    </div>
  </div>

  <!-- Summary stats -->
  <div class="stat-grid" style="grid-template-columns:repeat(4,1fr);">
    <div class="stat-card si-indigo">
      <div class="stat-icon"><i class="bi bi-cart-check-fill"></i></div>
      <div><div class="stat-val"><%= totalOrders %></div><div class="stat-lbl">Total Orders</div></div>
    </div>
    <div class="stat-card si-emerald">
      <div class="stat-icon"><i class="bi bi-currency-rupee"></i></div>
      <div>
        <div class="stat-val" style="font-size:1.35rem;">₹<%= String.format("%.0f", totalRevenue) %></div>
        <div class="stat-lbl">Revenue (Delivered)</div>
      </div>
    </div>
    <div class="stat-card si-amber">
      <div class="stat-icon"><i class="bi bi-check-circle-fill"></i></div>
      <div><div class="stat-val"><%= delivered %></div><div class="stat-lbl">Delivered Orders</div></div>
    </div>
    <div class="stat-card si-rose">
      <div class="stat-icon"><i class="bi bi-x-circle-fill"></i></div>
      <div>
        <div class="stat-val"><%= String.format("%.1f", cancelPercent) %><span style="font-size:1rem;">%</span></div>
        <div class="stat-lbl">Cancellation Rate</div>
      </div>
    </div>
  </div>

  <div class="row-2" style="margin-bottom:20px;">
    <!-- Daily Orders -->
    <div class="s-card">
      <div class="s-card-hdr"><h6><i class="bi bi-calendar3" style="color:var(--indigo);"></i> Daily Orders</h6></div>
      <div style="overflow-x:auto;">
        <table class="s-table">
          <thead><tr><th>Date</th><th>Orders</th></tr></thead>
          <tbody>
<%
boolean hasDailyData = false;
while(rs.next()){
    hasDailyData = true;
%>
            <tr>
              <td><%= rs.getDate("d") %></td>
              <td>
                <div style="display:flex;align-items:center;justify-content:center;gap:8px;">
                  <div style="width:<%= Math.min(rs.getInt("c")*14, 80) %>px;height:6px;background:var(--indigo);border-radius:99px;"></div>
                  <strong><%= rs.getInt("c") %></strong>
                </div>
              </td>
            </tr>
<% } %>
<% if(!hasDailyData){ %>
            <tr><td colspan="2"><div class="s-empty" style="padding:24px;"><i class="bi bi-calendar-x"></i><h5>No data yet</h5></div></td></tr>
<% } %>
          </tbody>
        </table>
      </div>
    </div>

    <!-- Monthly Orders -->
    <div class="s-card">
      <div class="s-card-hdr"><h6><i class="bi bi-calendar2-month" style="color:var(--indigo);"></i> Monthly Orders</h6></div>
      <div style="overflow-x:auto;">
        <table class="s-table">
          <thead><tr><th>Month</th><th>Orders</th></tr></thead>
          <tbody>
<%
String[] months = {"","Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"};
boolean hasMonthlyData = false;
while(rs2.next()){
    hasMonthlyData = true;
    int m = rs2.getInt("m");
    String monthName = (m >= 1 && m <= 12) ? months[m] : String.valueOf(m);
%>
            <tr>
              <td><span class="b b-indigo"><%= monthName %> <%= rs2.getInt("y") %></span></td>
              <td>
                <div style="display:flex;align-items:center;justify-content:center;gap:8px;">
                  <div style="width:<%= Math.min(rs2.getInt("c")*14, 80) %>px;height:6px;background:var(--emerald);border-radius:99px;"></div>
                  <strong><%= rs2.getInt("c") %></strong>
                </div>
              </td>
            </tr>
<% } %>
<% if(!hasMonthlyData){ %>
            <tr><td colspan="2"><div class="s-empty" style="padding:24px;"><i class="bi bi-calendar-x"></i><h5>No data yet</h5></div></td></tr>
<% } %>
          </tbody>
        </table>
      </div>
    </div>
  </div>

  <!-- Top Products -->
  <div class="s-card">
    <div class="s-card-hdr"><h6><i class="bi bi-trophy-fill" style="color:var(--amber);"></i> Top 5 Selling Products</h6></div>
    <div style="overflow-x:auto;">
      <table class="s-table">
        <thead><tr><th>Rank</th><th>Product Name</th><th>Units Sold</th></tr></thead>
        <tbody>
<%
int rank = 1;
boolean hasTop = false;
String[] medals = {"🥇","🥈","🥉","4","5"};
while(topRs.next()){
    hasTop = true;
    int sold = topRs.getInt("total_sold");
    int maxSold = 50; // rough max for bar width
    int barW = Math.min(sold * 5, 180);
%>
          <tr>
            <td><span style="font-size:1.2rem;"><%= rank <= 3 ? medals[rank-1] : String.valueOf(rank) %></span></td>
            <td><strong><%= topRs.getString("name") %></strong></td>
            <td>
              <div style="display:flex;align-items:center;justify-content:center;gap:10px;">
                <div style="width:<%= barW %>px;height:8px;background:linear-gradient(90deg,var(--indigo),var(--indigo-light));border-radius:99px;flex-shrink:0;"></div>
                <strong style="font-family:'Plus Jakarta Sans',sans-serif;font-size:1rem;"><%= sold %></strong>
              </div>
            </td>
          </tr>
<% rank++; } %>
<% if(!hasTop){ %>
          <tr><td colspan="3"><div class="s-empty" style="padding:28px;"><i class="bi bi-trophy"></i><h5>No sales data yet</h5><p>Complete some deliveries to see top products</p></div></td></tr>
<% } %>
        </tbody>
      </table>
    </div>
  </div>

</main>

<% con.close(); %>
</body>
</html>
