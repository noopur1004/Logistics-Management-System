<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String txnId      = (String) session.getAttribute("transactionId");
    Object amtObj     = session.getAttribute("paidAmount");
    String method     = (String) session.getAttribute("paymentMethod");
    double paidAmount = (amtObj != null) ? Double.parseDouble(amtObj.toString()) : 0.0;
    if (txnId == null) { response.sendRedirect("index.jsp"); return; }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Payment Successful | LogiPay</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Serif+Display&family=DM+Sans:wght@400;500;600&display=swap" rel="stylesheet">
    <style>
        *, *::before, *::after { box-sizing: border-box; margin:0; padding:0; }
        body {
            font-family: 'DM Sans', sans-serif;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            background: #f0fdf4;
            background-image: radial-gradient(ellipse at 50% 0%, rgba(22,163,74,.1) 0%, transparent 60%);
        }
        .card {
            background: #fff;
            border-radius: 20px;
            padding: 3rem 2.5rem;
            max-width: 440px;
            width: 100%;
            text-align: center;
            box-shadow: 0 4px 40px rgba(0,0,0,.08);
            border: 1px solid #dcfce7;
            animation: popIn .5s cubic-bezier(.34,1.56,.64,1);
        }
        @keyframes popIn { from { opacity:0; transform:scale(.88); } to { opacity:1; transform:scale(1); } }
        .check-circle {
            width: 80px; height: 80px;
            background: linear-gradient(135deg, #16a34a, #4ade80);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 2.2rem;
            margin: 0 auto 1.5rem;
            box-shadow: 0 8px 24px rgba(22,163,74,.3);
        }
        h1 { font-family: 'DM Serif Display', serif; font-size: 1.8rem; color: #15803d; margin-bottom:.4rem; }
        .subtitle { color: #4b5563; font-size: .9rem; margin-bottom: 2rem; }
        .receipt {
            background: #f9fafb;
            border-radius: 12px;
            padding: 1.3rem;
            text-align: left;
            margin-bottom: 2rem;
        }
        .receipt-row {
            display: flex;
            justify-content: space-between;
            font-size: .85rem;
            padding: .45rem 0;
            border-bottom: 1px solid #f3f4f6;
        }
        .receipt-row:last-child { border-bottom: none; }
        .receipt-row span:first-child { color: #6b7280; }
        .receipt-row span:last-child { font-weight: 600; color: #111827; }
        .amount-big { font-family: 'DM Serif Display', serif; font-size: 1.4rem; color: #16a34a !important; }
        .btn {
            display: inline-block;
            padding: .8rem 2rem;
            border-radius: 10px;
            font-family: 'DM Sans', sans-serif;
            font-size: .9rem;
            font-weight: 600;
            cursor: pointer;
            text-decoration: none;
            transition: .2s;
        }
        .btn-primary { background: #16a34a; color: #fff; }
        .btn-primary:hover { background: #15803d; }
        .btn-outline { background: transparent; color: #374151; border: 1.5px solid #d1d5db; margin-left: .7rem; }
        .btn-outline:hover { background: #f3f4f6; }
    </style>
</head>
<body>
<div class="card">
    <div class="check-circle">✓</div>
    <h1>Payment Successful!</h1>
    <p class="subtitle">Your payment has been processed and the seller has been notified.</p>

    <div class="receipt">
        <div class="receipt-row">
            <span>Transaction ID</span>
            <span><%= txnId %></span>
        </div>
        <div class="receipt-row">
            <span>Amount Paid</span>
            <span class="amount-big">₹<%= String.format("%.2f", paidAmount) %></span>
        </div>
        <div class="receipt-row">
            <span>Payment Method</span>
            <span><%= method %></span>
        </div>
        <div class="receipt-row">
            <span>Status</span>
            <span style="color:#16a34a;">✔ Confirmed</span>
        </div>
    </div>

    <a href="<%= request.getContextPath() %>/customer_dashboard.jsp" class="btn btn-primary">Go to Dashboard</a>
    <a href="<%= request.getContextPath() %>/customer_orders.jsp" class="btn btn-outline">View Orders</a>
</div>
</body>
</html>
