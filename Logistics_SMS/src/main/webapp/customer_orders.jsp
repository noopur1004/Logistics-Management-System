<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, util.DBConnection, model.User, java.util.*" %>
<%
User user = (User) session.getAttribute("user");
if (user == null || !"CUSTOMER".equals(user.getRole())) {
    response.sendRedirect("login.jsp");
    return;
}
String cp = request.getRequestURI();
String successMsg = (String) session.getAttribute("success");
session.removeAttribute("success");

// Fetch all orders into lists first, so modals can be rendered outside the table
Connection con = DBConnection.getConnection();
PreparedStatement ps = con.prepareStatement(
    "SELECT o.order_id, o.total_amount, o.status, o.tracking_id, o.shipment_status, " +
    "p.payment_status, p.transaction_id, p.payment_method, p.payment_date " +
    "FROM orders o LEFT JOIN payments p ON o.order_id = p.order_id " +
    "WHERE o.customer_id = ? ORDER BY o.order_id DESC");
ps.setInt(1, user.getUserId());
ResultSet rs = ps.executeQuery();

// Store all data
List<Integer> orderIds     = new ArrayList<>();
List<Double>  amounts      = new ArrayList<>();
List<String>  statuses     = new ArrayList<>();
List<String>  shipStatuses = new ArrayList<>();
List<String>  payStatuses  = new ArrayList<>();
List<String>  txnIds       = new ArrayList<>();
List<String>  payMethods   = new ArrayList<>();
List<String>  payDates     = new ArrayList<>();
List<String>  trackingIds  = new ArrayList<>();

while(rs.next()){
    orderIds.add(rs.getInt("order_id"));
    amounts.add(rs.getDouble("total_amount"));
    String st = rs.getString("status"); statuses.add(st==null?"PLACED":st);
    String ss = rs.getString("shipment_status"); shipStatuses.add(ss==null?"PLACED":ss);
    payStatuses.add(rs.getString("payment_status"));
    txnIds.add(rs.getString("transaction_id"));
    payMethods.add(rs.getString("payment_method"));
    payDates.add(rs.getString("payment_date"));
    trackingIds.add(rs.getString("tracking_id"));
}
rs.close(); ps.close();
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>My Orders — Logistics SMS</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link href="https://fonts.googleapis.com/css2?family=Sora:wght@400;500;600;700;800&family=Nunito:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
<style>
:root{--green:#15803d;--green-dark:#14532d;--green-mid:#16a34a;--green-light:#dcfce7;--green-pale:#f0fdf4;--amber:#d97706;--amber-light:#fef3c7;--rose:#dc2626;--rose-light:#fee2e2;--sky:#0284c7;--sky-light:#e0f2fe;--teal:#0d9488;--teal-light:#ccfbf1;--navy:#1a3c34;--bg:#f7f5f0;--surface:#ffffff;--surface-2:#fafaf8;--border:#e8e4dc;--text:#1c1917;--text-2:#57534e;--text-3:#a8a29e;--sidebar-w:260px;--nav-h:62px;--radius:16px;--radius-sm:10px;--shadow-sm:0 1px 3px rgba(0,0,0,.06),0 1px 2px rgba(0,0,0,.04);--shadow:0 4px 16px rgba(0,0,0,.08);--shadow-lg:0 12px 40px rgba(0,0,0,.12);--ease:cubic-bezier(.4,0,.2,1);}
*,*::before,*::after{box-sizing:border-box;margin:0;padding:0;}
body{font-family:'Nunito',sans-serif;background:var(--bg);color:var(--text);-webkit-font-smoothing:antialiased;font-size:15px;line-height:1.6;}
h1,h2,h3,h4,h5,h6{font-family:'Sora',sans-serif;font-weight:700;}
a{text-decoration:none;color:inherit;}
::-webkit-scrollbar{width:5px;}::-webkit-scrollbar-thumb{background:#d4cfc8;border-radius:99px;}
/* NAV */
.c-nav{position:fixed;top:0;left:0;right:0;height:var(--nav-h);z-index:900;background:var(--navy);display:flex;align-items:center;padding:0 24px 0 0;box-shadow:0 2px 12px rgba(0,0,0,.15);}
.c-nav-brand{width:var(--sidebar-w);flex-shrink:0;display:flex;align-items:center;gap:11px;padding:0 22px;height:100%;border-right:1px solid rgba(255,255,255,.1);}
.brand-mark{width:34px;height:34px;border-radius:10px;background:linear-gradient(135deg,#22c55e,#15803d);display:flex;align-items:center;justify-content:center;font-size:1rem;flex-shrink:0;box-shadow:0 2px 8px rgba(34,197,94,.35);}
.brand-text{font-family:'Sora',sans-serif;font-weight:800;font-size:.9rem;color:#fff;line-height:1.2;}
.brand-sub{font-size:.6rem;font-weight:500;color:rgba(255,255,255,.5);letter-spacing:.8px;text-transform:uppercase;}
.c-nav-right{margin-left:auto;display:flex;align-items:center;gap:8px;}
.c-nav-icon{width:36px;height:36px;border-radius:9px;background:rgba(255,255,255,.08);border:1px solid rgba(255,255,255,.12);color:rgba(255,255,255,.7);display:flex;align-items:center;justify-content:center;font-size:1rem;transition:all .18s;}
.c-nav-icon:hover{background:rgba(255,255,255,.16);color:#fff;}
.c-nav-user{display:flex;align-items:center;gap:9px;padding:0 8px;color:rgba(255,255,255,.8);font-size:.85rem;font-weight:600;}
.c-avatar{width:34px;height:34px;border-radius:50%;background:linear-gradient(135deg,#22c55e,#0d9488);display:flex;align-items:center;justify-content:center;font-weight:700;font-size:.85rem;color:#fff;font-family:'Sora',sans-serif;flex-shrink:0;}
.c-nav-logout{padding:6px 14px;font-size:.8rem;font-weight:700;background:rgba(220,38,38,.15);border:1px solid rgba(220,38,38,.3);color:#fca5a5;border-radius:8px;transition:all .18s;white-space:nowrap;cursor:pointer;}
.c-nav-logout:hover{background:var(--rose);color:#fff;border-color:var(--rose);}
/* SIDEBAR */
.c-sidebar{position:fixed;top:var(--nav-h);left:0;bottom:0;width:var(--sidebar-w);background:var(--surface);border-right:1px solid var(--border);padding:20px 0 28px;display:flex;flex-direction:column;overflow-y:auto;}
.c-sidebar-section{font-size:.65rem;font-weight:700;letter-spacing:1.6px;text-transform:uppercase;color:var(--text-3);padding:16px 22px 7px;}
.c-link{display:flex;align-items:center;gap:12px;padding:10px 22px;color:var(--text-2);font-size:.88rem;font-weight:600;border-left:3px solid transparent;transition:all .17s var(--ease);margin:1px 0;}
.c-link i{font-size:1.05rem;flex-shrink:0;}
.c-link:hover{background:var(--green-pale);color:var(--green);border-left-color:rgba(21,128,61,.3);}
.c-link.active{background:var(--green-pale);color:var(--green);border-left-color:var(--green-mid);font-weight:700;}
.c-sidebar-footer{margin-top:auto;padding:18px 22px;border-top:1px solid var(--border);}
.c-foot-avatar{width:40px;height:40px;border-radius:12px;background:linear-gradient(135deg,var(--green-mid),#0d9488);display:flex;align-items:center;justify-content:center;font-weight:700;font-size:.9rem;color:#fff;font-family:'Sora',sans-serif;flex-shrink:0;}
.c-foot-name{font-size:.85rem;font-weight:700;color:var(--text);font-family:'Sora',sans-serif;}
.c-foot-role{font-size:.7rem;color:var(--green-mid);font-weight:600;margin-top:1px;}
/* MAIN */
.c-main{margin-left:var(--sidebar-w);margin-top:var(--nav-h);padding:30px 32px 56px;min-height:calc(100vh - var(--nav-h));animation:fadeSlide .38s var(--ease) both;}
@keyframes fadeSlide{from{opacity:0;transform:translateY(14px);}to{opacity:1;transform:translateY(0);}}
.page-hdr{display:flex;align-items:flex-start;justify-content:space-between;margin-bottom:24px;gap:16px;flex-wrap:wrap;}
.page-hdr h2{font-size:1.5rem;font-weight:800;letter-spacing:-.3px;}
.page-hdr p{font-size:.86rem;color:var(--text-2);margin-top:3px;}
/* ORDER CARDS GRID */
.orders-grid{display:grid;grid-template-columns:repeat(2,1fr);gap:18px;}
.ord-card{background:var(--surface);border:1.5px solid var(--border);border-radius:var(--radius);box-shadow:var(--shadow-sm);overflow:hidden;transition:all .22s var(--ease);}
.ord-card:hover{box-shadow:var(--shadow);transform:translateY(-2px);}
.ord-card-hdr{padding:15px 18px;display:flex;align-items:center;justify-content:space-between;border-bottom:1px solid var(--border);}
.ord-id{font-family:'Sora',sans-serif;font-size:1rem;font-weight:800;color:var(--navy);}
.ord-amt{font-size:.82rem;color:var(--text-2);margin-top:2px;}
.ord-card-body{padding:14px 18px;display:grid;grid-template-columns:1fr 1fr;gap:12px;}
.ord-info-group{}
.ord-info-lbl{font-size:.68rem;font-weight:700;text-transform:uppercase;letter-spacing:.7px;color:var(--text-3);margin-bottom:4px;}
.ord-card-foot{padding:12px 18px;background:var(--surface-2);border-top:1px solid var(--border);display:flex;align-items:center;justify-content:space-between;gap:8px;}
/* BADGES */
.b{display:inline-flex;align-items:center;gap:4px;font-size:.7rem;font-weight:700;letter-spacing:.3px;padding:3px 10px;border-radius:99px;white-space:nowrap;}
.b-green{background:var(--green-light);color:var(--green-dark);}
.b-amber{background:var(--amber-light);color:#78350f;}
.b-rose{background:var(--rose-light);color:#991b1b;}
.b-sky{background:var(--sky-light);color:#075985;}
.b-slate{background:#f5f5f4;color:#57534e;}
.b-teal{background:var(--teal-light);color:#134e4a;}
/* BUTTONS */
.btn-c{display:inline-flex;align-items:center;gap:6px;font-family:'Nunito',sans-serif;font-weight:700;font-size:.83rem;padding:7px 16px;border-radius:var(--radius-sm);cursor:pointer;border:none;transition:all .18s var(--ease);white-space:nowrap;}
.btn-c-green{background:var(--green-mid);color:#fff;}
.btn-c-green:hover{background:var(--green);transform:translateY(-1px);}
.btn-c-amber{background:var(--amber);color:#fff;}
.btn-c-amber:hover{background:#b45309;transform:translateY(-1px);}
.btn-c-rose{background:var(--rose);color:#fff;}
.btn-c-rose:hover{background:#b91c1c;transform:translateY(-1px);}
.btn-c-ghost{background:transparent;color:var(--text-2);border:1.5px solid var(--border);}
.btn-c-ghost:hover{background:var(--surface-2);border-color:#c7c3bb;}
.btn-c-sm{padding:5px 12px;font-size:.78rem;border-radius:8px;}
/* MODAL */
.c-modal-bg{position:fixed;inset:0;background:rgba(0,0,0,.42);backdrop-filter:blur(6px);z-index:1800;display:none;align-items:center;justify-content:center;padding:20px;}
.c-modal-bg.open{display:flex;}
.c-modal{background:var(--surface);border-radius:18px;width:100%;max-width:680px;max-height:90vh;overflow-y:auto;box-shadow:var(--shadow-lg);animation:modalIn .28s var(--ease);}
@keyframes modalIn{from{opacity:0;transform:scale(.95) translateY(10px);}to{opacity:1;transform:scale(1) translateY(0);}}
.c-modal-hdr{padding:20px 24px 16px;display:flex;align-items:center;justify-content:space-between;border-bottom:1px solid var(--border);}
.c-modal-hdr h5{font-size:.95rem;font-weight:700;margin:0;font-family:'Sora',sans-serif;}
.c-modal-x{width:30px;height:30px;border-radius:8px;border:none;background:var(--surface-2);cursor:pointer;display:flex;align-items:center;justify-content:center;font-size:.95rem;color:var(--text-3);transition:all .15s;}
.c-modal-x:hover{background:var(--rose-light);color:var(--rose);}
.c-modal-body{padding:22px 24px;}
.c-modal-foot{padding:14px 24px;border-top:1px solid var(--border);display:flex;justify-content:flex-end;gap:8px;}
.d-sec-lbl{font-size:.65rem;font-weight:700;letter-spacing:1.2px;text-transform:uppercase;color:var(--text-3);margin-bottom:8px;margin-top:16px;}
.d-sec-lbl:first-child{margin-top:0;}
.d-block{background:var(--surface-2);border-radius:10px;padding:12px;}
.d-row{display:flex;justify-content:space-between;align-items:baseline;padding:6px 0;font-size:.86rem;border-bottom:1px solid #ede9e1;}
.d-row:last-child{border-bottom:none;}
.d-lbl{color:var(--text-3);font-weight:600;}
.d-val{font-weight:700;color:var(--text);text-align:right;max-width:60%;word-break:break-all;}
.modal-2col{display:grid;grid-template-columns:1fr 1fr;gap:18px;}
/* PAY PANELS */
.pay-panel{border-radius:12px;padding:16px;text-align:center;}
.pay-panel-ico{width:48px;height:48px;border-radius:50%;display:flex;align-items:center;justify-content:center;margin:0 auto 10px;font-size:1.3rem;}
.pp-paid{background:var(--green-light);border:1.5px solid #86efac;}
.pp-paid .pay-panel-ico{background:var(--green-mid);color:#fff;}
.pp-unpaid{background:var(--amber-light);border:1.5px solid #fcd34d;}
.pp-unpaid .pay-panel-ico{background:var(--amber);color:#fff;}
.pp-failed{background:var(--rose-light);border:1.5px solid #fca5a5;}
.pp-failed .pay-panel-ico{background:var(--rose);color:#fff;}
/* TOAST */
.c-toast{position:fixed;top:74px;left:50%;transform:translateX(-50%);z-index:2000;display:flex;align-items:center;gap:9px;padding:12px 24px;border-radius:12px;font-size:.88rem;font-weight:700;box-shadow:var(--shadow-lg);animation:toastIn .3s var(--ease);}
@keyframes toastIn{from{opacity:0;transform:translateX(-50%) translateY(-10px);}to{opacity:1;transform:translateX(-50%) translateY(0);}}
.c-toast-success{background:var(--green-mid);color:#fff;}
/* EMPTY */
.s-empty{text-align:center;padding:64px 20px;}
.s-empty i{font-size:3.5rem;color:var(--border);display:block;margin-bottom:14px;}
.s-empty h5{font-size:1rem;color:var(--text-2);margin-bottom:6px;}
.s-empty p{font-size:.86rem;color:var(--text-3);margin-bottom:18px;}
</style>
<script>
function openM(id){document.getElementById(id).classList.add('open');document.body.style.overflow='hidden';}
function closeM(id){document.getElementById(id).classList.remove('open');document.body.style.overflow='';}
document.addEventListener('DOMContentLoaded',function(){
  document.querySelectorAll('.c-modal-bg').forEach(function(m){
    m.addEventListener('click',function(e){if(e.target===m)closeM(m.id);});
  });
});
</script>
</head>
<body>

<% if(successMsg != null){ %>
<div class="c-toast c-toast-success" id="toastMsg"><i class="bi bi-check-circle-fill"></i> <%= successMsg %></div>
<script>setTimeout(function(){var t=document.getElementById("toastMsg");if(t)t.style.display="none";},2500);</script>
<% } %>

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
    <a href="cart.jsp" class="c-nav-icon"><i class="bi bi-cart3"></i></a>
    <a href="profile.jsp" class="c-nav-icon"><i class="bi bi-person-circle"></i></a>
    <a href="logout" class="c-nav-logout"><i class="bi bi-box-arrow-right"></i> Logout</a>
  </div>
</nav>

<aside class="c-sidebar">
  <div class="c-sidebar-section">Navigation</div>
  <a class="c-link <%= cp.contains("customer_dashboard") ? "active" : "" %>" href="customer_dashboard.jsp"><i class="bi bi-speedometer2"></i> Dashboard</a>
  <a class="c-link <%= cp.contains("customer_products") ? "active" : "" %>" href="customer_products.jsp"><i class="bi bi-shop"></i> Browse Products</a>
  <a class="c-link <%= cp.contains("cart") ? "active" : "" %>" href="cart.jsp"><i class="bi bi-cart-check"></i> My Cart</a>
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

<main class="c-main">
  <div class="page-hdr">
    <div>
      <h2><i class="bi bi-box-seam" style="color:var(--green-mid);margin-right:9px;"></i>My Orders</h2>
      <p>Track and manage all your orders in one place</p>
    </div>
  </div>

  <% if(orderIds.isEmpty()){ %>
  <div class="s-empty">
    <i class="bi bi-bag-x"></i>
    <h5>No orders yet</h5>
    <p>Browse our products and place your first order!</p>
    <a href="customer_products.jsp" class="btn-c btn-c-green"><i class="bi bi-shop"></i> Start Shopping</a>
  </div>
  <% } else { %>

  <div class="orders-grid">
  <%
  for(int idx = 0; idx < orderIds.size(); idx++){
    int orderId    = orderIds.get(idx);
    double totalAmt = amounts.get(idx);
    String status   = statuses.get(idx);
    String shipment = shipStatuses.get(idx);
    String payStatus = payStatuses.get(idx);
    String txnId     = txnIds.get(idx);
    String payMethod = payMethods.get(idx);
    String payDate   = payDates.get(idx);
    String trackId   = trackingIds.get(idx);
    boolean isPaid  = "SUCCESS".equals(payStatus);
    boolean isFailed = "FAILED".equals(payStatus);

    String sBadgeClass = "b-slate";
    if("CONFIRMED".equals(shipment))  sBadgeClass = "b-sky";
    else if("SHIPPED".equals(shipment))    sBadgeClass = "b-amber";
    else if("IN TRANSIT".equals(shipment)) sBadgeClass = "b-amber";
    else if("DELIVERED".equals(shipment))  sBadgeClass = "b-green";
  %>
  <div class="ord-card">
    <div class="ord-card-hdr">
      <div>
        <div class="ord-id">Order #<%= orderId %></div>
        <div class="ord-amt">&#8377; <%= String.format("%.2f", totalAmt) %></div>
      </div>
      <% if(isPaid){ %><span class="b b-teal"><i class="bi bi-check-circle-fill"></i> Paid</span>
      <% } else if(isFailed){ %><span class="b b-rose"><i class="bi bi-x-circle-fill"></i> Failed</span>
      <% } else { %><span class="b b-amber"><i class="bi bi-hourglass"></i> Unpaid</span>
      <% } %>
    </div>
    <div class="ord-card-body">
      <div class="ord-info-group">
        <div class="ord-info-lbl">Order Status</div>
        <% if("REJECTED".equals(status)){ %><span class="b b-rose"><%= status %></span>
        <% } else if("ACCEPTED".equals(status)||"APPROVED".equals(status)){ %><span class="b b-green"><%= status %></span>
        <% } else { %><span class="b b-amber"><i class="bi bi-hourglass-split"></i> <%= status %></span>
        <% } %>
      </div>
      <div class="ord-info-group">
        <div class="ord-info-lbl">Shipment</div>
        <span class="b <%= sBadgeClass %>"><%= shipment %></span>
      </div>
      <div class="ord-info-group" style="grid-column:1/-1;">
        <div class="ord-info-lbl">Tracking ID</div>
        <span style="font-weight:700;font-size:.87rem;">
          <% if(trackId==null||trackId.isEmpty()){ %><span style="color:var(--text-3);">Not assigned yet</span>
          <% } else { %><a href="track_order.jsp?trackingId=<%= trackId %>" style="color:var(--green-mid);"><i class="bi bi-geo-alt"></i> <%= trackId %></a>
          <% } %>
        </span>
      </div>
    </div>
    <div class="ord-card-foot">
      <button class="btn-c btn-c-ghost btn-c-sm" onclick="openM('modal_<%= orderId %>')">
        <i class="bi bi-eye"></i> View Details
      </button>
      <% if(!isPaid){ %>
      <a href="<%= request.getContextPath() %>/InitPaymentServlet?orderId=<%= orderId %>" class="btn-c btn-c-amber btn-c-sm">
        <i class="bi bi-credit-card"></i> Pay Now
      </a>
      <% } else { %>
      <span style="font-size:.8rem;font-weight:700;color:var(--green-mid);display:flex;align-items:center;gap:5px;"><i class="bi bi-shield-check"></i> Paid</span>
      <% } %>
    </div>
  </div>
  <% } %>
  </div>
  <% } %>
</main>

<!-- MODALS rendered outside table/grid — no invalid nesting -->
<%
for(int idx = 0; idx < orderIds.size(); idx++){
    int orderId     = orderIds.get(idx);
    double totalAmt = amounts.get(idx);
    String status   = statuses.get(idx);
    String payStatus = payStatuses.get(idx);
    String txnId     = txnIds.get(idx);
    String payMethod = payMethods.get(idx);
    String payDate   = payDates.get(idx);
    boolean isPaid  = "SUCCESS".equals(payStatus);
    boolean isFailed = "FAILED".equals(payStatus);
%>
<div class="c-modal-bg" id="modal_<%= orderId %>">
<div class="c-modal">
  <div class="c-modal-hdr">
    <h5><i class="bi bi-receipt" style="color:var(--green-mid);margin-right:6px;"></i>Order #<%= orderId %> &mdash; Details</h5>
    <button class="c-modal-x" onclick="closeM('modal_<%= orderId %>')"><i class="bi bi-x-lg"></i></button>
  </div>
  <div class="c-modal-body">
    <%
    PreparedStatement dPs = con.prepareStatement(
        "SELECT p.name, oi.quantity, oi.price, " +
        "o.status, o.tracking_id, o.shipment_status, " +
        "u.name AS seller_name, u.email AS seller_email " +
        "FROM order_items oi " +
        "JOIN products p ON oi.product_id = p.product_id " +
        "JOIN orders o ON oi.order_id = o.order_id " +
        "JOIN users u ON o.seller_id = u.user_id " +
        "WHERE oi.order_id=?");
    dPs.setInt(1, orderId);
    ResultSet dRs = dPs.executeQuery();
    %>
    <div class="modal-2col">
      <div>
      <% while(dRs.next()){ %>
        <div class="d-sec-lbl"><i class="bi bi-box"></i> Product</div>
        <div class="d-block" style="margin-bottom:10px;">
          <div class="d-row"><span class="d-lbl">Name</span><span class="d-val"><%= dRs.getString("name") %></span></div>
          <div class="d-row"><span class="d-lbl">Quantity</span><span class="d-val"><%= dRs.getInt("quantity") %></span></div>
          <div class="d-row"><span class="d-lbl">Price</span><span class="d-val">&#8377; <%= dRs.getDouble("price") %></span></div>
        </div>
        <div class="d-sec-lbl"><i class="bi bi-truck"></i> Shipping</div>
        <div class="d-block" style="margin-bottom:10px;">
          <% String ds=dRs.getString("status"); if(ds==null)ds="PLACED"; %>
          <div class="d-row"><span class="d-lbl">Order Status</span><span class="d-val"><span class="b <%= "REJECTED".equals(ds)?"b-rose":"ACCEPTED".equals(ds)||"APPROVED".equals(ds)?"b-green":"b-amber" %>"><%= ds %></span></span></div>
          <div class="d-row"><span class="d-lbl">Shipment</span><span class="d-val"><span class="b b-slate"><%= dRs.getString("shipment_status") %></span></span></div>
          <div class="d-row"><span class="d-lbl">Tracking ID</span><span class="d-val"><%= (dRs.getString("tracking_id")==null||dRs.getString("tracking_id").isEmpty())?"Not Assigned":dRs.getString("tracking_id") %></span></div>
        </div>
        <div class="d-sec-lbl"><i class="bi bi-person-badge"></i> Seller</div>
        <div class="d-block">
          <div class="d-row"><span class="d-lbl">Name</span><span class="d-val"><%= dRs.getString("seller_name") %></span></div>
          <div class="d-row"><span class="d-lbl">Email</span><span class="d-val" style="color:var(--green-mid);"><%= dRs.getString("seller_email") %></span></div>
        </div>
      <% } dRs.close(); dPs.close(); %>
      </div>
      <div>
        <div class="d-sec-lbl"><i class="bi bi-credit-card"></i> Payment</div>
        <% if(isPaid){ %>
        <div class="pay-panel pp-paid">
          <div class="pay-panel-ico"><i class="bi bi-check-lg"></i></div>
          <div style="font-weight:700;color:var(--green-dark);margin-bottom:12px;">Payment Successful</div>
          <div class="d-row"><span class="d-lbl">Amount</span><span class="d-val" style="color:var(--green-mid);">&#8377; <%= String.format("%.2f",totalAmt) %></span></div>
          <div class="d-row"><span class="d-lbl">Method</span><span class="d-val"><%= payMethod!=null?payMethod:"—" %></span></div>
          <div class="d-row"><span class="d-lbl">Txn ID</span><span class="d-val" style="font-size:.72rem;"><%= txnId!=null?txnId:"—" %></span></div>
          <div class="d-row"><span class="d-lbl">Date</span><span class="d-val" style="font-size:.75rem;"><%= payDate!=null?payDate.substring(0,16):"—" %></span></div>
        </div>
        <% } else if(isFailed){ %>
        <div class="pay-panel pp-failed">
          <div class="pay-panel-ico"><i class="bi bi-x-lg"></i></div>
          <div style="font-weight:700;color:#991b1b;margin-bottom:8px;">Payment Failed</div>
          <div style="font-size:.82rem;color:var(--text-2);margin-bottom:14px;">Please retry your payment</div>
          <a href="<%= request.getContextPath() %>/InitPaymentServlet?orderId=<%= orderId %>" class="btn-c btn-c-rose" style="width:100%;justify-content:center;"><i class="bi bi-credit-card"></i> Retry Payment</a>
        </div>
        <% } else { %>
        <div class="pay-panel pp-unpaid">
          <div class="pay-panel-ico"><i class="bi bi-clock"></i></div>
          <div style="font-weight:700;color:#78350f;margin-bottom:8px;">Payment Pending</div>
          <div style="font-size:.82rem;color:var(--text-2);margin-bottom:8px;">Order placed but not paid yet</div>
          <div class="d-row" style="margin-bottom:14px;"><span class="d-lbl">Amount Due</span><span class="d-val" style="color:var(--rose);font-size:1rem;">&#8377; <%= String.format("%.2f",totalAmt) %></span></div>
          <a href="<%= request.getContextPath() %>/InitPaymentServlet?orderId=<%= orderId %>" class="btn-c btn-c-amber" style="width:100%;justify-content:center;font-weight:700;"><i class="bi bi-credit-card"></i> Pay &#8377; <%= String.format("%.2f",totalAmt) %></a>
        </div>
        <% } %>
      </div>
    </div>
  </div>
  <div class="c-modal-foot">
    <button class="btn-c btn-c-ghost" onclick="closeM('modal_<%= orderId %>')">Close</button>
  </div>
</div>
</div>
<% } %>
<% con.close(); %>
</body>
</html>
