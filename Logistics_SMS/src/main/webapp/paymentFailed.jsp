<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String error = (String) request.getAttribute("error");
    String txnId = (String) request.getAttribute("transactionId");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Payment Failed | LogiPay</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Serif+Display&family=DM+Sans:wght@400;500;600&display=swap" rel="stylesheet">
    <style>
        *, *::before, *::after { box-sizing: border-box; margin:0; padding:0; }
        body {
            font-family: 'DM Sans', sans-serif;
            min-height: 100vh;
            display: flex; align-items: center; justify-content: center;
            background: #fff7f7;
            background-image: radial-gradient(ellipse at 50% 0%, rgba(220,38,38,.08) 0%, transparent 60%);
        }
        .card {
            background: #fff;
            border-radius: 20px;
            padding: 3rem 2.5rem;
            max-width: 420px;
            width: 100%;
            text-align: center;
            box-shadow: 0 4px 40px rgba(0,0,0,.07);
            border: 1px solid #fee2e2;
            animation: popIn .5s cubic-bezier(.34,1.56,.64,1);
        }
        @keyframes popIn { from { opacity:0; transform:scale(.88); } to { opacity:1; transform:scale(1); } }
        .x-circle {
            width: 80px; height: 80px;
            background: linear-gradient(135deg, #dc2626, #f87171);
            border-radius: 50%;
            display: flex; align-items: center; justify-content: center;
            font-size: 2.2rem;
            margin: 0 auto 1.5rem;
            box-shadow: 0 8px 24px rgba(220,38,38,.3);
        }
        h1 { font-family: 'DM Serif Display', serif; font-size: 1.8rem; color: #b91c1c; margin-bottom:.4rem; }
        .subtitle { color: #6b7280; font-size: .9rem; margin-bottom: 1.5rem; }
        .error-box {
            background: #fef2f2; border-radius: 10px;
            padding: .9rem 1rem; font-size: .85rem; color: #b91c1c;
            margin-bottom: 2rem;
        }
        .txn-note { font-size: .78rem; color: #9ca3af; margin-bottom: 2rem; }
        .btn { display:inline-block; padding:.8rem 2rem; border-radius:10px; font-family:'DM Sans',sans-serif; font-size:.9rem; font-weight:600; cursor:pointer; text-decoration:none; transition:.2s; }
        .btn-danger { background:#dc2626; color:#fff; }
        .btn-danger:hover { background:#b91c1c; }
        .btn-outline { background:transparent; color:#374151; border:1.5px solid #d1d5db; margin-left:.7rem; }
        .btn-outline:hover { background:#f3f4f6; }
    </style>
</head>
<body>
<div class="card">
    <div class="x-circle">✕</div>
    <h1>Payment Failed</h1>
    <p class="subtitle">We couldn't process your payment. Please try again.</p>

    <% if (error != null) { %>
    <div class="error-box"><%= error %></div>
    <% } %>

    <% if (txnId != null) { %>
    <p class="txn-note">Reference ID: <%= txnId %></p>
    <% } %>

    <a href="<%= request.getContextPath() %>/PaymentServlet" class="btn btn-danger">Retry Payment</a>
    <a href="<%= request.getContextPath() %>/dashboard.jsp" class="btn btn-outline">Cancel</a>
</div>
</body>
</html>
