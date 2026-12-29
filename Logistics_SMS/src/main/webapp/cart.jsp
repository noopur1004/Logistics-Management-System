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
<title>My Cart — Logistics SMS</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link href="https://fonts.googleapis.com/css2?family=Sora:wght@400;500;600;700;800&family=Nunito:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
<style>
:root {
  --green:#15803d;--green-dark:#14532d;--green-mid:#16a34a;--green-light:#dcfce7;--green-pale:#f0fdf4;
  --amber:#d97706;--amber-light:#fef3c7;--rose:#dc2626;--rose-light:#fee2e2;--sky:#0284c7;--sky-light:#e0f2fe;
  --navy:#1a3c34;--bg:#f7f5f0;--surface:#ffffff;--surface-2:#fafaf8;--border:#e8e4dc;
  --text:#1c1917;--text-2:#57534e;--text-3:#a8a29e;
  --sidebar-w:260px;--nav-h:62px;--radius:16px;--radius-sm:10px;
  --shadow-sm:0 1px 3px rgba(0,0,0,.06),0 1px 2px rgba(0,0,0,.04);
  --shadow:0 4px 16px rgba(0,0,0,.08);--shadow-lg:0 12px 40px rgba(0,0,0,.12);
  --ease:cubic-bezier(.4,0,.2,1);
}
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
/* CART ITEM */
.cart-item{background:var(--surface);border:1.5px solid var(--border);border-radius:var(--radius);box-shadow:var(--shadow-sm);transition:all .22s var(--ease);overflow:hidden;}
.cart-item:hover{box-shadow:var(--shadow);border-color:#c5c0b8;}
.cart-item-body{padding:18px 20px;}
.item-num{width:30px;height:30px;border-radius:50%;background:var(--green-pale);color:var(--green-mid);display:flex;align-items:center;justify-content:center;font-size:.78rem;font-weight:700;flex-shrink:0;font-family:'Sora',sans-serif;}
.item-name{font-family:'Sora',sans-serif;font-size:.95rem;font-weight:700;}
.item-price{font-size:.83rem;color:var(--text-2);}
.item-total{font-family:'Sora',sans-serif;font-size:1.05rem;font-weight:800;color:var(--navy);}
.cart-item-foot{padding:11px 20px;background:var(--surface-2);border-top:1px solid var(--border);display:flex;align-items:center;gap:10px;flex-wrap:wrap;}
.qty-input{width:62px;padding:7px 10px;border:1.5px solid var(--border);border-radius:8px;font-size:.85rem;text-align:center;font-family:'Nunito',sans-serif;outline:none;background:var(--surface);transition:border-color .15s;}
.qty-input:focus{border-color:var(--green-mid);}
/* BUTTONS */
.btn-c{display:inline-flex;align-items:center;gap:6px;font-family:'Nunito',sans-serif;font-weight:700;font-size:.83rem;padding:8px 16px;border-radius:var(--radius-sm);cursor:pointer;border:none;transition:all .18s var(--ease);white-space:nowrap;}
.btn-c-green{background:var(--green-mid);color:#fff;box-shadow:0 2px 8px rgba(22,163,74,.3);}
.btn-c-green:hover{background:var(--green);transform:translateY(-1px);}
.btn-c-amber{background:var(--amber);color:#fff;}
.btn-c-amber:hover{background:#b45309;transform:translateY(-1px);}
.btn-c-ghost{background:transparent;color:var(--text-2);border:1.5px solid var(--border);}
.btn-c-ghost:hover{background:var(--surface-2);border-color:#c7c3bb;}
.btn-c-outline-update{background:transparent;color:var(--green-mid);border:1.5px solid var(--green-light);border-radius:8px;font-size:.78rem;font-weight:700;padding:5px 11px;cursor:pointer;font-family:'Nunito',sans-serif;transition:all .15s;}
.btn-c-outline-update:hover{background:var(--green-pale);}
.btn-c-remove{background:none;border:none;color:var(--text-3);cursor:pointer;padding:5px 8px;border-radius:7px;font-size:.9rem;transition:all .15s;margin-left:auto;}
.btn-c-remove:hover{background:var(--rose-light);color:var(--rose);}
/* SUMMARY */
.summary-card{background:var(--surface);border:1.5px solid var(--border);border-radius:var(--radius);box-shadow:var(--shadow-sm);padding:22px;position:sticky;top:82px;}
.summary-title{font-family:'Sora',sans-serif;font-size:.95rem;font-weight:700;margin-bottom:16px;display:flex;align-items:center;gap:7px;}
.summary-row{display:flex;justify-content:space-between;align-items:center;font-size:.87rem;padding:8px 0;border-bottom:1px solid #f0ede7;}
.summary-row:last-child{border-bottom:none;}
.summary-total{font-family:'Sora',sans-serif;font-size:1.2rem;font-weight:800;color:var(--navy);}
.divider-or{display:flex;align-items:center;gap:10px;margin:12px 0;color:var(--text-3);font-size:.78rem;font-weight:600;}
.divider-or::before,.divider-or::after{content:'';flex:1;height:1px;background:var(--border);}
.btn-pay-all{width:100%;display:flex;align-items:center;justify-content:center;gap:7px;padding:13px;border-radius:12px;background:var(--navy);color:#fff;border:none;font-family:'Sora',sans-serif;font-weight:700;font-size:.9rem;cursor:pointer;transition:all .18s;box-shadow:0 4px 14px rgba(26,60,52,.3);}
.btn-pay-all:hover{background:var(--green-dark);transform:translateY(-2px);}
.btn-order-only{width:100%;display:flex;align-items:center;justify-content:center;gap:7px;padding:12px;border-radius:12px;background:transparent;color:var(--text-2);border:1.5px solid var(--border);font-family:'Sora',sans-serif;font-weight:700;font-size:.9rem;cursor:pointer;transition:all .18s;margin-top:2px;}
.btn-order-only:hover{background:var(--surface-2);border-color:#b5b0a8;}
.btn-buy-now-item{background:var(--green-mid);color:#fff;border:none;border-radius:8px;padding:5px 13px;font-size:.78rem;font-weight:700;white-space:nowrap;cursor:pointer;font-family:'Nunito',sans-serif;transition:all .15s;}
.btn-buy-now-item:hover{background:var(--green);}
.btn-order-item{background:transparent;color:var(--text-2);border:1.5px solid var(--border);border-radius:8px;padding:5px 13px;font-size:.78rem;font-weight:700;white-space:nowrap;cursor:pointer;font-family:'Nunito',sans-serif;transition:all .15s;}
.btn-order-item:hover{background:var(--surface-2);}
/* EMPTY */
.empty-cart{text-align:center;padding:72px 20px;}
.empty-cart i{font-size:4rem;color:var(--border);display:block;margin-bottom:16px;}
.empty-cart h5{font-size:1.05rem;color:var(--text-2);margin-bottom:6px;}
.empty-cart p{font-size:.87rem;color:var(--text-3);}
/* LAYOUT */
.page-hdr{display:flex;align-items:center;justify-content:space-between;margin-bottom:24px;}
.page-hdr h2{font-size:1.5rem;font-weight:800;letter-spacing:-.3px;}
.cart-layout{display:grid;grid-template-columns:1fr 340px;gap:24px;align-items:start;}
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
<%
Connection con = DBConnection.getConnection();
PreparedStatement ps = con.prepareStatement(
    "SELECT p.product_id, p.name, c.quantity, p.price " +
    "FROM cart c JOIN products p ON c.product_id = p.product_id " +
    "WHERE c.customer_id = ?");
ps.setInt(1, user.getUserId());
ResultSet rs = ps.executeQuery();

double total = 0;
int itemCount = 0;
java.util.List<Integer> productIds = new java.util.ArrayList<>();
java.util.List<String>  names      = new java.util.ArrayList<>();
java.util.List<Integer> quantities = new java.util.ArrayList<>();
java.util.List<Double>  prices     = new java.util.ArrayList<>();

while (rs.next()) {
    productIds.add(rs.getInt("product_id"));
    names.add(rs.getString("name"));
    quantities.add(rs.getInt("quantity"));
    prices.add(rs.getDouble("price"));
    total += rs.getDouble("price") * rs.getInt("quantity");
    itemCount++;
}
rs.close(); ps.close();
boolean hasItems = itemCount > 0;
%>

<div class="page-hdr">
  <h2><i class="bi bi-cart3" style="color:var(--green-mid);margin-right:9px;"></i>My Cart
    <% if(hasItems){ %>
    <span style="font-size:.75rem;font-weight:700;background:var(--green-mid);color:#fff;padding:3px 11px;border-radius:99px;margin-left:8px;vertical-align:middle;"><%= itemCount %> item<%= itemCount>1?"s":"" %></span>
    <% } %>
  </h2>
  <% if(hasItems){ %>
  <a href="customer_products.jsp" class="btn-c btn-c-ghost"><i class="bi bi-plus"></i> Add More Items</a>
  <% } %>
</div>

<% if(!hasItems){ %>
<div class="empty-cart">
  <i class="bi bi-cart-x"></i>
  <h5>Your cart is empty</h5>
  <p style="margin-bottom:20px;">Looks like you haven't added anything yet.</p>
  <a href="customer_products.jsp" class="btn-c btn-c-green"><i class="bi bi-shop"></i> Browse Products</a>
</div>
<% } else { %>

<div class="cart-layout">
  <!-- Items -->
  <div style="display:flex;flex-direction:column;gap:14px;">
  <%
  for(int i = 0; i < itemCount; i++){
    int pid = productIds.get(i);
    String pname = names.get(i);
    int qty = quantities.get(i);
    double price = prices.get(i);
    double subtotal = price * qty;
  %>
  <div class="cart-item">
    <div class="cart-item-body">
      <div style="display:flex;align-items:flex-start;gap:13px;">
        <div class="item-num"><%= (i+1) %></div>
        <div style="flex:1;">
          <div style="display:flex;justify-content:space-between;align-items:start;gap:8px;">
            <div>
              <div class="item-name"><%= pname %></div>
              <div class="item-price" style="margin-top:2px;">&#8377; <%= String.format("%.2f", price) %> &times; <%= qty %></div>
            </div>
            <div class="item-total">&#8377; <%= String.format("%.2f", subtotal) %></div>
          </div>
        </div>
      </div>
    </div>
    <div class="cart-item-foot">
      <!-- Update qty -->
      <form action="<%= request.getContextPath() %>/updateCart" method="post" style="display:flex;align-items:center;gap:7px;">
        <input type="hidden" name="productId" value="<%= pid %>">
        <span style="font-size:.78rem;color:var(--text-2);font-weight:600;">Qty:</span>
        <input type="number" name="quantity" value="<%= qty %>" min="1" class="qty-input">
        <button class="btn-c-outline-update"><i class="bi bi-arrow-repeat"></i> Update</button>
      </form>

      <!-- Buy Now per item -->
      <form action="<%= request.getContextPath() %>/placeSingleOrder" method="post">
        <input type="hidden" name="productId" value="<%= pid %>">
        <input type="hidden" name="quantity" value="<%= qty %>">
        <input type="hidden" name="payNow" value="true">
        <button class="btn-buy-now-item"><i class="bi bi-lightning-charge"></i> Buy &amp; Pay Now</button>
      </form>

      <!-- Order Only per item -->
      <form action="<%= request.getContextPath() %>/placeSingleOrder" method="post">
        <input type="hidden" name="productId" value="<%= pid %>">
        <input type="hidden" name="quantity" value="<%= qty %>">
        <input type="hidden" name="payNow" value="false">
        <button class="btn-order-item"><i class="bi bi-bag-check"></i> Order Only</button>
      </form>

      <!-- Remove -->
      <form action="<%= request.getContextPath() %>/removeFromCart" method="post" style="margin-left:auto;">
        <input type="hidden" name="productId" value="<%= pid %>">
        <button class="btn-c-remove" title="Remove"><i class="bi bi-trash3"></i></button>
      </form>
    </div>
  </div>
  <% } %>
  </div>

  <!-- Summary -->
  <div class="summary-card">
    <div class="summary-title"><i class="bi bi-receipt" style="color:var(--green-mid);"></i> Order Summary</div>

    <% for(int i = 0; i < itemCount; i++){ %>
    <div class="summary-row">
      <span style="color:var(--text-2);max-width:180px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;" title="<%= names.get(i) %>"><%= names.get(i) %></span>
      <span style="font-weight:700;">&#8377; <%= String.format("%.2f", prices.get(i) * quantities.get(i)) %></span>
    </div>
    <% } %>

    <div class="summary-row" style="margin-top:4px;">
      <span style="color:var(--text-2);">Shipping</span>
      <span style="color:var(--green-mid);font-weight:700;">Free</span>
    </div>
    <div style="border-top:2px solid var(--border);margin:12px 0 14px;"></div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:18px;">
      <span style="font-weight:700;">Grand Total</span>
      <span class="summary-total">&#8377; <%= String.format("%.2f", total) %></span>
    </div>

    <form action="<%= request.getContextPath() %>/placeOrder" method="post">
      <input type="hidden" name="payNow" value="true">
      <button type="submit" class="btn-pay-all">
        <i class="bi bi-lock-fill"></i> Place Order &amp; Pay Now
      </button>
    </form>

    <div class="divider-or">or</div>

    <form action="<%= request.getContextPath() %>/placeOrder" method="post">
      <input type="hidden" name="payNow" value="false">
      <button type="submit" class="btn-order-only">
        <i class="bi bi-bag-check"></i> Place Order Only
      </button>
    </form>

    <p style="font-size:.74rem;color:var(--text-3);text-align:center;margin-top:14px;line-height:1.5;">
      <i class="bi bi-info-circle" style="margin-right:3px;"></i>
      "Place Order Only" saves your order &mdash; pay later from
      <a href="customer_orders.jsp" style="color:var(--green-mid);font-weight:700;">My Orders</a>.
    </p>
  </div>
</div>

<% } %>
<% con.close(); %>
</main>
</body>
</html>
