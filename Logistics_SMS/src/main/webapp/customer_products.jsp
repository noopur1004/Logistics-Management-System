<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="model.User,java.util.*,model.Product,implementor.ProductDAOImpl" %>
<%
User user = (User) session.getAttribute("user");
if (user == null || !"CUSTOMER".equals(user.getRole())) {
    response.sendRedirect("login.jsp");
    return;
}
List<Product> products = new ProductDAOImpl().getAll();
String cp = request.getRequestURI();
String success = (String) session.getAttribute("success");
session.removeAttribute("success");
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Browse Products — Logistics SMS</title>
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
.c-nav{position:fixed;top:0;left:0;right:0;height:var(--nav-h);z-index:900;background:var(--navy);display:flex;align-items:center;padding:0 24px 0 0;box-shadow:0 2px 12px rgba(0,0,0,.15);}
.c-nav-brand{width:var(--sidebar-w);flex-shrink:0;display:flex;align-items:center;gap:11px;padding:0 22px;height:100%;border-right:1px solid rgba(255,255,255,.1);}
.brand-mark{width:34px;height:34px;border-radius:10px;background:linear-gradient(135deg,#22c55e,#15803d);display:flex;align-items:center;justify-content:center;font-size:1rem;flex-shrink:0;box-shadow:0 2px 8px rgba(34,197,94,.35);}
.brand-text{font-family:'Sora',sans-serif;font-weight:800;font-size:.9rem;color:#fff;line-height:1.2;}
.brand-sub{font-size:.6rem;font-weight:500;color:rgba(255,255,255,.5);letter-spacing:.8px;text-transform:uppercase;}
.c-nav-right{margin-left:auto;display:flex;align-items:center;gap:8px;}
.c-nav-icon{width:36px;height:36px;border-radius:9px;background:rgba(255,255,255,.08);border:1px solid rgba(255,255,255,.12);color:rgba(255,255,255,.7);display:flex;align-items:center;justify-content:center;font-size:1rem;transition:all .18s var(--ease);}
.c-nav-icon:hover{background:rgba(255,255,255,.16);color:#fff;}
.c-nav-user{display:flex;align-items:center;gap:9px;padding:0 8px;color:rgba(255,255,255,.8);font-size:.85rem;font-weight:600;}
.c-avatar{width:34px;height:34px;border-radius:50%;background:linear-gradient(135deg,#22c55e,#0d9488);display:flex;align-items:center;justify-content:center;font-weight:700;font-size:.85rem;color:#fff;font-family:'Sora',sans-serif;flex-shrink:0;}
.c-nav-logout{padding:6px 14px;font-size:.8rem;font-weight:700;font-family:'Nunito',sans-serif;background:rgba(220,38,38,.15);border:1px solid rgba(220,38,38,.3);color:#fca5a5;border-radius:8px;transition:all .18s;white-space:nowrap;cursor:pointer;}
.c-nav-logout:hover{background:var(--rose);color:#fff;border-color:var(--rose);}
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
.c-main{margin-left:var(--sidebar-w);margin-top:var(--nav-h);padding:30px 32px 56px;min-height:calc(100vh - var(--nav-h));animation:fadeSlide .38s var(--ease) both;}
@keyframes fadeSlide{from{opacity:0;transform:translateY(14px);}to{opacity:1;transform:translateY(0);}}
.c-page-hdr{display:flex;align-items:flex-start;justify-content:space-between;margin-bottom:24px;gap:16px;flex-wrap:wrap;}
.c-page-hdr h2{font-size:1.5rem;font-weight:800;letter-spacing:-.3px;}
.c-page-hdr p{font-size:.86rem;color:var(--text-2);margin-top:3px;}
/* SEARCH */
.search-wrap{display:flex;align-items:center;gap:12px;margin-bottom:24px;flex-wrap:wrap;}
.search-box{position:relative;}
.search-box input{padding:10px 14px 10px 38px;background:var(--surface);border:1.5px solid var(--border);border-radius:12px;font-size:.9rem;color:var(--text);font-family:'Nunito',sans-serif;outline:none;width:280px;transition:all .18s var(--ease);}
.search-box input:focus{border-color:var(--green-mid);box-shadow:0 0 0 3px rgba(22,163,74,.1);}
.search-box input::placeholder{color:var(--text-3);}
.search-box i{position:absolute;left:12px;top:50%;transform:translateY(-50%);color:var(--text-3);}
.sort-count{font-size:.84rem;color:var(--text-2);font-weight:600;margin-left:auto;}
/* PRODUCT GRID */
.prod-grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(220px,1fr));gap:18px;}
.prod-card{background:var(--surface);border:1.5px solid var(--border);border-radius:var(--radius);padding:0;box-shadow:var(--shadow-sm);transition:all .22s var(--ease);display:flex;flex-direction:column;overflow:hidden;}
.prod-card:hover{box-shadow:var(--shadow);transform:translateY(-4px);border-color:var(--green-mid);}
.prod-card-top{padding:22px 20px 14px;flex:1;}
.prod-icon{width:52px;height:52px;border-radius:14px;background:var(--green-pale);display:flex;align-items:center;justify-content:center;font-size:1.4rem;color:var(--green-mid);margin-bottom:14px;}
.prod-name{font-family:'Sora',sans-serif;font-size:.95rem;font-weight:700;color:var(--text);margin-bottom:4px;line-height:1.3;}
.prod-price{font-size:1.3rem;font-weight:800;color:var(--navy);font-family:'Sora',sans-serif;margin-bottom:8px;}
.prod-stock{font-size:.76rem;font-weight:600;color:var(--text-3);display:flex;align-items:center;gap:5px;}
.prod-card-foot{padding:12px 20px 16px;background:var(--surface-2);border-top:1px solid var(--border);}
.qty-row{display:flex;gap:8px;align-items:center;}
.qty-input{width:58px;padding:7px 10px;border:1.5px solid var(--border);border-radius:8px;font-size:.85rem;background:var(--surface);outline:none;transition:border-color .15s;font-family:'Nunito',sans-serif;text-align:center;}
.qty-input:focus{border-color:var(--green-mid);}
.b{display:inline-flex;align-items:center;gap:4px;font-size:.7rem;font-weight:700;letter-spacing:.3px;padding:3px 10px;border-radius:99px;white-space:nowrap;}
.b-rose{background:var(--rose-light);color:#991b1b;}.b-amber{background:var(--amber-light);color:#78350f;}.b-slate{background:#f5f5f4;color:#57534e;}
.btn-c{display:inline-flex;align-items:center;gap:6px;font-family:'Nunito',sans-serif;font-weight:700;font-size:.83rem;padding:8px 16px;border-radius:var(--radius-sm);cursor:pointer;border:none;transition:all .18s var(--ease);white-space:nowrap;}
.btn-c-green{background:var(--green-mid);color:#fff;box-shadow:0 2px 8px rgba(22,163,74,.3);flex:1;justify-content:center;}
.btn-c-green:hover{background:var(--green);transform:translateY(-1px);}
.btn-c-disabled{background:var(--surface-2);color:var(--text-3);border:1.5px solid var(--border);cursor:not-allowed;flex:1;justify-content:center;}
/* TOAST */
.c-toast{position:fixed;top:74px;left:50%;transform:translateX(-50%);z-index:2000;display:flex;align-items:center;gap:9px;padding:12px 24px;border-radius:12px;font-size:.88rem;font-weight:700;box-shadow:var(--shadow-lg);animation:toastIn .3s var(--ease);}
@keyframes toastIn{from{opacity:0;transform:translateX(-50%) translateY(-10px);}to{opacity:1;transform:translateX(-50%) translateY(0);}}
.c-toast-success{background:var(--green-mid);color:#fff;}
/* EMPTY */
.empty-state{text-align:center;padding:64px 20px;}
.empty-state i{font-size:3.5rem;color:var(--border);display:block;margin-bottom:14px;}
.empty-state h5{font-size:1rem;color:var(--text-2);margin-bottom:6px;}
.empty-state p{font-size:.85rem;color:var(--text-3);}
</style>
</head>
<body>

<% if(success != null) { %>
<div class="c-toast c-toast-success" id="toastMsg"><i class="bi bi-check-circle-fill"></i> <%= success %></div>
<script>setTimeout(function(){var t=document.getElementById("toastMsg");if(t)t.style.display="none";},2200);</script>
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
    <a href="cart.jsp" class="c-nav-icon" title="Cart"><i class="bi bi-cart3"></i></a>
    <a href="profile.jsp" class="c-nav-icon" title="Profile"><i class="bi bi-person-circle"></i></a>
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
  <div class="c-page-hdr">
    <div>
      <h2><i class="bi bi-shop" style="color:var(--green-mid);margin-right:9px;"></i>Browse Products</h2>
      <p><%= products.size() %> product<%= products.size()!=1?"s":"" %> available for purchase</p>
    </div>
  </div>

  <div class="search-wrap">
    <div class="search-box">
      <i class="bi bi-search"></i>
      <input type="text" id="prodSearch" placeholder="Search products…" oninput="filterProducts()">
    </div>
    <span class="sort-count" id="countLabel"><%= products.size() %> products</span>
  </div>

  <div class="prod-grid" id="prodGrid">
  <% for(Product p : products){ %>
  <div class="prod-card" data-name="<%= p.getName().toLowerCase() %>">
    <div class="prod-card-top">
      <div class="prod-icon"><i class="bi bi-box-seam"></i></div>
      <div class="prod-name"><%= p.getName() %></div>
      <div class="prod-price">&#8377; <%= p.getPrice() %></div>
      <div class="prod-stock">
        <i class="bi bi-archive"></i> <%= p.getQuantity() %> units in stock
        <% if(p.getQuantity() == 0){ %>&nbsp;<span class="b b-slate">Out of Stock</span>
        <% } else if(p.getQuantity() < 5){ %>&nbsp;<span class="b b-rose">Low Stock</span>
        <% } %>
      </div>
    </div>
    <div class="prod-card-foot">
      <form action="addToCart" method="post">
        <input type="hidden" name="pid" value="<%= p.getProductId() %>">
        <% if(p.getQuantity() > 0){ %>
        <div class="qty-row">
          <input type="number" name="qty" value="1" min="1" max="<%= p.getQuantity() %>" class="qty-input">
          <button class="btn-c btn-c-green"><i class="bi bi-cart-plus"></i> Add to Cart</button>
        </div>
        <% } else { %>
        <button class="btn-c btn-c-disabled" disabled style="width:100%;"><i class="bi bi-ban"></i> Not Available</button>
        <% } %>
      </form>
    </div>
  </div>
  <% } %>
  </div>

  <div id="emptyState" class="empty-state" style="display:none;">
    <i class="bi bi-search"></i>
    <h5>No products found</h5>
    <p>Try a different search term</p>
  </div>
</main>

<script>
function filterProducts(){
  var q = document.getElementById('prodSearch').value.toLowerCase();
  var cards = document.querySelectorAll('#prodGrid .prod-card');
  var visible = 0;
  cards.forEach(function(c){
    var show = !q || c.dataset.name.includes(q);
    c.style.display = show ? '' : 'none';
    if(show) visible++;
  });
  document.getElementById('countLabel').textContent = visible + ' product' + (visible!==1?'s':'');
  document.getElementById('emptyState').style.display = visible === 0 ? '' : 'none';
}
</script>
</body>
</html>
