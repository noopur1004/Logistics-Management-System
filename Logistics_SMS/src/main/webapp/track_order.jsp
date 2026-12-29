<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, util.DBConnection, model.User" %>
<%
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
<title>Track Shipment — Logistics SMS</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link href="https://fonts.googleapis.com/css2?family=Sora:wght@400;500;600;700;800&family=Nunito:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
<style>
:root{--green:#15803d;--green-dark:#14532d;--green-mid:#16a34a;--green-light:#dcfce7;--green-pale:#f0fdf4;--amber:#d97706;--amber-light:#fef3c7;--rose:#dc2626;--rose-light:#fee2e2;--sky:#0284c7;--sky-light:#e0f2fe;--navy:#1a3c34;--bg:#f7f5f0;--surface:#ffffff;--surface-2:#fafaf8;--border:#e8e4dc;--text:#1c1917;--text-2:#57534e;--text-3:#a8a29e;--sidebar-w:260px;--nav-h:62px;--radius:16px;--radius-sm:10px;--shadow-sm:0 1px 3px rgba(0,0,0,.06),0 1px 2px rgba(0,0,0,.04);--shadow:0 4px 16px rgba(0,0,0,.08);--shadow-lg:0 12px 40px rgba(0,0,0,.12);--ease:cubic-bezier(.4,0,.2,1);}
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
.page-hdr{margin-bottom:26px;}
.page-hdr h2{font-size:1.5rem;font-weight:800;letter-spacing:-.3px;}
.page-hdr p{font-size:.86rem;color:var(--text-2);margin-top:3px;}
/* SEARCH CARD */
.search-card{background:var(--surface);border:1.5px solid var(--border);border-radius:var(--radius);box-shadow:var(--shadow-sm);padding:28px 30px;max-width:600px;}
.search-card h5{font-family:'Sora',sans-serif;font-size:1rem;font-weight:700;margin-bottom:4px;}
.search-card p{font-size:.84rem;color:var(--text-2);margin-bottom:16px;}
.track-form{display:flex;gap:10px;}
.track-input{flex:1;padding:11px 16px;background:var(--surface-2);border:1.5px solid var(--border);border-radius:12px;font-size:.9rem;color:var(--text);font-family:'Nunito',sans-serif;outline:none;transition:all .18s;}
.track-input:focus{border-color:var(--green-mid);box-shadow:0 0 0 3px rgba(22,163,74,.1);background:#fff;}
.track-input::placeholder{color:var(--text-3);}
.btn-track{padding:11px 24px;background:var(--navy);color:#fff;border:none;border-radius:12px;font-family:'Sora',sans-serif;font-weight:700;font-size:.88rem;cursor:pointer;transition:all .18s;display:flex;align-items:center;gap:7px;white-space:nowrap;}
.btn-track:hover{background:var(--green-dark);transform:translateY(-1px);}
/* QUICK LINKS */
.quick-chips{display:flex;flex-wrap:wrap;gap:8px;margin-top:16px;max-width:600px;}
.quick-chips-lbl{font-size:.72rem;font-weight:700;text-transform:uppercase;letter-spacing:.8px;color:var(--text-3);margin-bottom:8px;}
.chip-link{display:inline-flex;align-items:center;gap:6px;background:var(--green-pale);color:var(--green);border:1.5px solid var(--green-light);border-radius:99px;padding:5px 14px;font-size:.8rem;font-weight:700;transition:all .15s;}
.chip-link:hover{background:var(--green-light);border-color:var(--green-mid);}
/* RESULT CARD */
.result-card{background:var(--surface);border:1.5px solid var(--border);border-radius:var(--radius);box-shadow:var(--shadow);max-width:760px;overflow:hidden;margin-top:24px;}
.result-header{background:var(--navy);background-image:radial-gradient(ellipse at 80% 50%,rgba(34,197,94,.2) 0%,transparent 60%);padding:24px 28px;color:#fff;}
.result-header-top{display:flex;justify-content:space-between;align-items:flex-start;}
.result-tid-lbl{font-size:.68rem;opacity:.6;text-transform:uppercase;letter-spacing:1px;margin-bottom:4px;}
.result-tid{font-family:'Sora',sans-serif;font-size:1.3rem;font-weight:800;letter-spacing:.5px;}
.result-status-badge{display:inline-flex;align-items:center;gap:6px;background:rgba(255,255,255,.15);border:1px solid rgba(255,255,255,.25);color:#fff;border-radius:99px;padding:6px 14px;font-size:.82rem;font-weight:700;}
.result-body{padding:26px 28px;}
/* INFO GRID */
.info-grid{display:grid;grid-template-columns:1fr 1fr;gap:12px;margin-bottom:28px;}
.info-cell{background:var(--surface-2);border-radius:10px;padding:12px 16px;border:1px solid var(--border);}
.info-lbl{font-size:.68rem;font-weight:700;text-transform:uppercase;letter-spacing:.8px;color:var(--text-3);margin-bottom:4px;}
.info-val{font-family:'Sora',sans-serif;font-size:.92rem;font-weight:700;color:var(--text);}
/* TIMELINE */
.timeline-title{font-size:.75rem;font-weight:700;text-transform:uppercase;letter-spacing:1px;color:var(--text-3);margin-bottom:20px;display:flex;align-items:center;gap:6px;}
.tl-wrap{position:relative;padding-bottom:4px;}
.tl-line-bg{position:absolute;top:21px;left:21px;right:21px;height:3px;background:var(--border);border-radius:2px;z-index:0;}
.tl-line-fill{position:absolute;top:21px;left:21px;height:3px;background:var(--green-mid);border-radius:2px;z-index:1;transition:width .6s var(--ease);}
.tl-steps{display:flex;justify-content:space-between;position:relative;z-index:2;}
.tl-step{display:flex;flex-direction:column;align-items:center;flex:1;}
.tl-icon{width:44px;height:44px;border-radius:50%;display:flex;align-items:center;justify-content:center;font-size:1.05rem;border:3px solid var(--border);background:var(--surface);z-index:2;position:relative;transition:all .3s;}
.tl-step.done   .tl-icon{background:var(--green-mid);border-color:var(--green-mid);color:#fff;box-shadow:0 0 0 4px rgba(22,163,74,.15);}
.tl-step.active .tl-icon{background:var(--navy);border-color:var(--navy);color:#fff;box-shadow:0 0 0 6px rgba(26,60,52,.15);animation:tl-pulse 1.8s infinite;}
.tl-step.pending .tl-icon{background:var(--surface-2);border-color:var(--border);color:var(--text-3);}
@keyframes tl-pulse{0%,100%{box-shadow:0 0 0 4px rgba(26,60,52,.15);}50%{box-shadow:0 0 0 9px rgba(26,60,52,.06);}}
.tl-lbl{font-size:.7rem;font-weight:700;margin-top:8px;text-align:center;line-height:1.3;max-width:70px;}
.tl-step.done   .tl-lbl{color:var(--green-mid);}
.tl-step.active .tl-lbl{color:var(--navy);}
.tl-step.pending .tl-lbl{color:var(--text-3);}
/* PRODUCT LIST */
.product-list{margin-top:24px;}
.prod-row{display:flex;justify-content:space-between;align-items:center;font-size:.87rem;padding:9px 0;border-bottom:1px solid #ede9e1;}
.prod-row:last-child{border-bottom:none;}
.prod-row-name{font-weight:700;}
.prod-row-meta{color:var(--text-2);}
.prod-row-total{font-family:'Sora',sans-serif;font-weight:800;color:var(--navy);}
/* NOT FOUND */
.not-found{background:var(--surface);border:1.5px solid var(--border);border-radius:var(--radius);padding:40px;max-width:600px;text-align:center;box-shadow:var(--shadow-sm);margin-top:24px;}
.not-found i{font-size:3rem;color:var(--border);display:block;margin-bottom:14px;}
.not-found h5{margin-bottom:7px;}
.not-found p{font-size:.87rem;color:var(--text-2);}
</style>
</head>
<body>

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
    <h2><i class="bi bi-geo-alt-fill" style="color:var(--green-mid);margin-right:9px;"></i>Track Shipment</h2>
    <p>Enter your tracking ID to see live shipment status</p>
  </div>

  <!-- Search Box -->
  <div class="search-card">
    <h5>Enter Tracking ID</h5>
    <p>Find your tracking ID in <a href="customer_orders.jsp" style="color:var(--green-mid);font-weight:700;">My Orders</a></p>
    <form method="get" class="track-form">
      <input type="text" name="trackingId" class="track-input"
             placeholder="e.g. TRK-123456"
             value="<%= request.getParameter("trackingId") != null ? request.getParameter("trackingId") : "" %>"
             required>
      <button type="submit" class="btn-track"><i class="bi bi-search"></i> Track</button>
    </form>
  </div>

  <%
  Connection con = DBConnection.getConnection();
  PreparedStatement qps = con.prepareStatement(
      "SELECT order_id, tracking_id FROM orders WHERE customer_id=? AND tracking_id IS NOT NULL AND tracking_id != '' ORDER BY order_id DESC LIMIT 6");
  qps.setInt(1, user.getUserId());
  ResultSet qrs = qps.executeQuery();
  boolean hasTracked = false;
  StringBuilder chips = new StringBuilder();
  while(qrs.next()){
      hasTracked = true;
      chips.append("<a href='track_order.jsp?trackingId=").append(qrs.getString("tracking_id"))
           .append("' class='chip-link'><i class='bi bi-box'></i> Order #").append(qrs.getInt("order_id")).append("</a>");
  }
  qrs.close(); qps.close();
  if(hasTracked){
  %>
  <div style="margin-top:18px;max-width:600px;">
    <div class="quick-chips-lbl">Your Active Shipments</div>
    <div class="quick-chips"><%= chips.toString() %></div>
  </div>
  <% } %>

  <%
  String tid = request.getParameter("trackingId");
  if(tid != null && !tid.trim().isEmpty()){
      PreparedStatement ps = con.prepareStatement(
          "SELECT o.order_id, o.status, o.shipment_status, o.tracking_id, o.total_amount, o.order_date, " +
          "u.name AS seller_name " +
          "FROM orders o JOIN users u ON o.seller_id = u.user_id " +
          "WHERE o.tracking_id = ? AND o.customer_id = ?");
      ps.setString(1, tid.trim());
      ps.setInt(2, user.getUserId());
      ResultSet rs = ps.executeQuery();

      if(rs.next()){
          int    orderId     = rs.getInt("order_id");
          String orderStatus = rs.getString("status"); if(orderStatus==null) orderStatus="PLACED";
          String shipStatus  = rs.getString("shipment_status"); if(shipStatus==null) shipStatus="PLACED";
          double totalAmt    = rs.getDouble("total_amount");
          String orderDate   = rs.getString("order_date");
          String sellerName  = rs.getString("seller_name");

          int currentStep = 0;
          if("CONFIRMED".equals(shipStatus))  currentStep = 1;
          if("SHIPPED".equals(shipStatus))    currentStep = 2;
          if("IN TRANSIT".equals(shipStatus)) currentStep = 3;
          if("DELIVERED".equals(shipStatus))  currentStep = 4;

          // width = steps done / 4 total gaps * full width
          String progressStyle = currentStep == 0 ? "width:0" :
              "width:calc((" + currentStep + " / 4) * (100% - 42px))";

          PreparedStatement itemPs = con.prepareStatement(
              "SELECT p.name, oi.quantity, oi.price FROM order_items oi " +
              "JOIN products p ON oi.product_id = p.product_id WHERE oi.order_id=?");
          itemPs.setInt(1, orderId);
          ResultSet itemRs = itemPs.executeQuery();
  %>

  <div class="result-card">
    <div class="result-header">
      <div class="result-header-top">
        <div>
          <div class="result-tid-lbl">Tracking ID</div>
          <div class="result-tid"><%= tid.trim() %></div>
        </div>
        <% if("DELIVERED".equals(shipStatus)){ %>
          <div class="result-status-badge"><i class="bi bi-check-circle-fill" style="color:#86efac;"></i> Delivered</div>
        <% } else if("REJECTED".equals(orderStatus)){ %>
          <div class="result-status-badge" style="background:rgba(220,38,38,.3);border-color:rgba(220,38,38,.4);"><i class="bi bi-x-circle-fill"></i> Rejected</div>
        <% } else { %>
          <div class="result-status-badge"><i class="bi bi-truck"></i> <%= shipStatus %></div>
        <% } %>
      </div>
    </div>

    <div class="result-body">
      <!-- Info grid -->
      <div class="info-grid">
        <div class="info-cell">
          <div class="info-lbl">Order ID</div>
          <div class="info-val">#<%= orderId %></div>
        </div>
        <div class="info-cell">
          <div class="info-lbl">Order Date</div>
          <div class="info-val"><%= orderDate != null ? orderDate.substring(0,10) : "—" %></div>
        </div>
        <div class="info-cell">
          <div class="info-lbl">Seller</div>
          <div class="info-val"><%= sellerName %></div>
        </div>
        <div class="info-cell">
          <div class="info-lbl">Total Amount</div>
          <div class="info-val" style="color:var(--green-mid);">&#8377; <%= String.format("%.2f", totalAmt) %></div>
        </div>
      </div>

      <!-- Timeline -->
      <% if(!"REJECTED".equals(orderStatus)){ %>
      <div class="timeline-title"><i class="bi bi-map"></i> Shipment Progress</div>
      <%
      String[] stepLabels = {"Order Placed","Confirmed","Shipped","In Transit","Delivered"};
      String[] stepIcons  = {"bi-bag-check","bi-check2-circle","bi-box-seam","bi-truck","bi-house-check"};
      %>
      <div class="tl-wrap">
        <div class="tl-line-bg"></div>
        <div class="tl-line-fill" style="<%= progressStyle %>"></div>
        <div class="tl-steps">
        <% for(int s = 0; s <= 4; s++){
            String sc = s < currentStep ? "done" : (s == currentStep ? "active" : "pending");
        %>
        <div class="tl-step <%= sc %>">
          <div class="tl-icon">
            <% if(s < currentStep){ %><i class="bi bi-check-lg"></i><% } else { %><i class="bi <%= stepIcons[s] %>"></i><% } %>
          </div>
          <div class="tl-lbl"><%= stepLabels[s] %></div>
        </div>
        <% } %>
        </div>
      </div>
      <% } else { %>
      <div style="background:var(--rose-light);border:1px solid #fca5a5;border-radius:10px;padding:14px 18px;display:flex;align-items:center;gap:10px;font-size:.9rem;color:#991b1b;font-weight:600;margin-bottom:16px;">
        <i class="bi bi-exclamation-triangle-fill" style="font-size:1.1rem;"></i>
        This order was <strong>rejected</strong> by the seller. Please contact support.
      </div>
      <% } %>

      <!-- Items -->
      <div class="product-list">
        <div class="timeline-title" style="margin-top:20px;"><i class="bi bi-box"></i> Items in This Order</div>
        <%
        while(itemRs.next()){
        %>
        <div class="prod-row">
          <span class="prod-row-name"><%= itemRs.getString("name") %></span>
          <span class="prod-row-meta">Qty: <%= itemRs.getInt("quantity") %> &times; &#8377;<%= String.format("%.2f", itemRs.getDouble("price")) %></span>
          <span class="prod-row-total">&#8377; <%= String.format("%.2f", itemRs.getDouble("price") * itemRs.getInt("quantity")) %></span>
        </div>
        <% } itemRs.close(); itemPs.close(); %>
      </div>
    </div>
  </div>

  <%
      } else {
          // Not found
  %>
  <div class="not-found">
    <i class="bi bi-search"></i>
    <h5>Tracking ID Not Found</h5>
    <p>"<strong><%= tid %></strong>" doesn't match any of your orders.<br>
       Check the tracking ID from <a href="customer_orders.jsp" style="color:var(--green-mid);font-weight:700;">My Orders</a>.</p>
  </div>
  <%
      }
      rs.close(); ps.close();
  }
  con.close();
  %>
</main>
</body>
</html>
