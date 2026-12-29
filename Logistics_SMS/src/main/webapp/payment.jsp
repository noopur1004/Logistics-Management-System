<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.User" %>
<%
    // ✅ Your project uses session.getAttribute("user") — a User object
    User user = (User) session.getAttribute("user");
    if (user == null || !"CUSTOMER".equals(user.getRole())) {
        response.sendRedirect("login.jsp");
        return;
    }

    // ✅ These are set by PlaceOrderController or PlaceSingleOrderController
    Object amtObj  = session.getAttribute("orderAmount");
    Object oidObj  = session.getAttribute("orderId");

    double orderAmount = (amtObj != null) ? Double.parseDouble(amtObj.toString()) : 0.0;
    int    orderId     = (oidObj != null) ? (int) oidObj : 0;

    String error = (String) request.getAttribute("error");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Secure Payment | LogiPay</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Serif+Display&family=DM+Sans:wght@300;400;500;600&display=swap" rel="stylesheet">
    <style>
        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

        :root {
            --ink: #0f1117;
            --ink-soft: #4a4d5e;
            --border: #e2e4ec;
            --surface: #f7f8fc;
            --white: #ffffff;
            --accent: #2563eb;
            --accent-dark: #1d4ed8;
            --success: #16a34a;
            --error: #dc2626;
            --shadow: 0 1px 3px rgba(0,0,0,.06), 0 8px 32px rgba(0,0,0,.08);
        }

        body {
            font-family: 'DM Sans', sans-serif;
            background: var(--surface);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 2rem 1rem;
            background-image:
                radial-gradient(ellipse at 20% 10%, rgba(37,99,235,.07) 0%, transparent 60%),
                radial-gradient(ellipse at 80% 90%, rgba(212,160,23,.06) 0%, transparent 55%);
        }

        .gateway-wrap {
            display: grid;
            grid-template-columns: 340px 1fr;
            max-width: 860px;
            width: 100%;
            background: var(--white);
            border-radius: 20px;
            overflow: hidden;
            box-shadow: var(--shadow);
            border: 1px solid var(--border);
        }

        /* LEFT PANEL */
        .summary-panel {
            background: linear-gradient(160deg, #0f1117 0%, #1e2235 100%);
            color: #fff;
            padding: 2.5rem 2rem;
            display: flex;
            flex-direction: column;
            gap: 2rem;
            position: relative;
            overflow: hidden;
        }
        .summary-panel::before {
            content: '';
            position: absolute;
            top: -60px; right: -60px;
            width: 220px; height: 220px;
            border-radius: 50%;
            background: rgba(37,99,235,.15);
        }
        .brand {
            font-family: 'DM Serif Display', serif;
            font-size: 1.6rem;
            letter-spacing: .5px;
            display: flex;
            align-items: center;
            gap: .5rem;
        }
        .brand-dot { color: #2563eb; }
        .order-card {
            background: rgba(255,255,255,.07);
            border: 1px solid rgba(255,255,255,.12);
            border-radius: 14px;
            padding: 1.4rem;
        }
        .order-label {
            font-size: .7rem;
            letter-spacing: 1.5px;
            text-transform: uppercase;
            color: rgba(255,255,255,.45);
            margin-bottom: .4rem;
        }
        .order-amount {
            font-family: 'DM Serif Display', serif;
            font-size: 2.4rem;
            line-height: 1;
        }
        .order-amount span { font-size: 1.1rem; vertical-align: super; margin-right: 2px; }
        .order-meta { margin-top: 1rem; display: flex; flex-direction: column; gap: .5rem; }
        .meta-row {
            display: flex;
            justify-content: space-between;
            font-size: .82rem;
            color: rgba(255,255,255,.65);
        }
        .meta-row strong { color: rgba(255,255,255,.9); font-weight: 500; }
        .secure-badge {
            display: flex;
            align-items: center;
            gap: .5rem;
            font-size: .78rem;
            color: rgba(255,255,255,.4);
            margin-top: auto;
        }

        /* RIGHT PANEL */
        .form-panel { padding: 2.5rem 2.5rem; overflow-y: auto; }
        h2.form-title {
            font-family: 'DM Serif Display', serif;
            font-size: 1.5rem;
            color: var(--ink);
            margin-bottom: .3rem;
        }
        .form-subtitle { font-size: .85rem; color: var(--ink-soft); margin-bottom: 1.8rem; }

        .method-tabs {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: .5rem;
            margin-bottom: 2rem;
        }
        .method-tab {
            border: 1.5px solid var(--border);
            border-radius: 10px;
            padding: .7rem .4rem;
            text-align: center;
            cursor: pointer;
            transition: all .2s;
            background: var(--surface);
            font-size: .72rem;
            font-weight: 500;
            color: var(--ink-soft);
            display: flex;
            flex-direction: column;
            align-items: center;
            gap: .3rem;
        }
        .method-tab .tab-icon { font-size: 1.3rem; }
        .method-tab:hover { border-color: var(--accent); color: var(--accent); }
        .method-tab.active {
            border-color: var(--accent);
            background: #eff6ff;
            color: var(--accent);
            font-weight: 600;
        }

        .field-group { margin-bottom: 1.2rem; }
        .field-group label {
            display: block;
            font-size: .78rem;
            font-weight: 600;
            color: var(--ink);
            margin-bottom: .4rem;
        }
        .field-group input, .field-group select {
            width: 100%;
            padding: .72rem 1rem;
            border: 1.5px solid var(--border);
            border-radius: 9px;
            font-family: 'DM Sans', sans-serif;
            font-size: .88rem;
            color: var(--ink);
            background: var(--white);
            transition: border-color .2s, box-shadow .2s;
            outline: none;
        }
        .field-group input:focus, .field-group select:focus {
            border-color: var(--accent);
            box-shadow: 0 0 0 3px rgba(37,99,235,.1);
        }
        .field-row { display: grid; grid-template-columns: 1fr 1fr; gap: .8rem; }
        .card-number-wrap { position: relative; }
        .card-brand {
            position: absolute;
            right: 12px; top: 50%;
            transform: translateY(-50%);
            font-size: 1.1rem;
        }

        .pay-section { display: none; }
        .pay-section.active { display: block; }

        .upi-box {
            text-align: center;
            padding: 1rem;
            border: 1.5px dashed var(--border);
            border-radius: 12px;
            margin-bottom: 1.2rem;
        }
        .qr-placeholder {
            width: 100px; height: 100px;
            margin: 0 auto .7rem;
            background: linear-gradient(135deg, #e0e7ff, #f0f4ff);
            border-radius: 10px;
            display: flex; align-items: center; justify-content: center;
            font-size: 2.5rem;
        }

        .error-msg {
            background: #fef2f2;
            border: 1px solid #fecaca;
            color: var(--error);
            border-radius: 8px;
            padding: .7rem 1rem;
            font-size: .83rem;
            margin-bottom: 1.2rem;
        }

        .pay-btn {
            width: 100%;
            padding: .95rem;
            background: var(--accent);
            color: #fff;
            font-family: 'DM Sans', sans-serif;
            font-size: 1rem;
            font-weight: 600;
            border: none;
            border-radius: 12px;
            cursor: pointer;
            transition: background .2s, transform .15s;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: .5rem;
            margin-top: 1rem;
        }
        .pay-btn:hover { background: var(--accent-dark); transform: translateY(-1px); }

        .loading-overlay {
            display: none;
            position: fixed;
            inset: 0;
            background: rgba(255,255,255,.85);
            backdrop-filter: blur(4px);
            z-index: 100;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            gap: 1rem;
        }
        .loading-overlay.show { display: flex; }
        .spinner {
            width: 44px; height: 44px;
            border: 4px solid #e0e7ff;
            border-top-color: var(--accent);
            border-radius: 50%;
            animation: spin .7s linear infinite;
        }
        @keyframes spin { to { transform: rotate(360deg); } }
        .loading-text { font-family: 'DM Serif Display', serif; font-size: 1.1rem; color: var(--ink); }

        @media (max-width: 680px) {
            .gateway-wrap { grid-template-columns: 1fr; }
            .summary-panel { padding: 1.8rem 1.5rem; }
            .form-panel { padding: 1.8rem 1.5rem; }
            .method-tabs { grid-template-columns: repeat(2, 1fr); }
        }
    </style>
</head>
<body>

<div class="loading-overlay" id="loadingOverlay">
    <div class="spinner"></div>
    <div class="loading-text">Processing Payment…</div>
</div>

<div class="gateway-wrap">

    <!-- LEFT: Order Summary -->
    <div class="summary-panel">
        <div class="brand">Logi<span class="brand-dot">Pay</span></div>

        <div class="order-card">
            <div class="order-label">Amount Due</div>
            <div class="order-amount"><span>₹</span><%= String.format("%.2f", orderAmount) %></div>
            <div class="order-meta">
                <div class="meta-row">
                    <span>Order ID</span>
                    <strong>#<%= orderId %></strong>
                </div>
                <div class="meta-row">
                    <span>Customer</span>
                    <%-- ✅ Uses user.getName() from your User model --%>
                    <strong><%= user.getName() %></strong>
                </div>
                <div class="meta-row">
                    <span>Status</span>
                    <strong style="color:#facc15;">Pending</strong>
                </div>
            </div>
        </div>

        <div style="font-size:.82rem; color:rgba(255,255,255,.55); line-height:1.6;">
            Your payment is transferred directly and securely to the seller after verification.
        </div>

        <div class="secure-badge">
            🔒 256-bit SSL Encrypted · PCI DSS Compliant
        </div>
    </div>

    <!-- RIGHT: Payment Form -->
    <div class="form-panel">
        <h2 class="form-title">Complete Payment</h2>
        <p class="form-subtitle">Choose a payment method to proceed</p>

        <% if (error != null && !error.isEmpty()) { %>
        <div class="error-msg">⚠ <%= error %></div>
        <% } %>

        <div class="method-tabs">
            <div class="method-tab active" onclick="switchTab('CARD', this)">
                <span class="tab-icon">💳</span> Card
            </div>
            <div class="method-tab" onclick="switchTab('UPI', this)">
                <span class="tab-icon">📱</span> UPI
            </div>
            <div class="method-tab" onclick="switchTab('NET_BANKING', this)">
                <span class="tab-icon">🏦</span> Net Banking
            </div>
            <div class="method-tab" onclick="switchTab('WALLET', this)">
                <span class="tab-icon">👜</span> Wallet
            </div>
        </div>

        <%-- ✅ Posts to PaymentServlet in same webapp context --%>
        <form action="<%= request.getContextPath() %>/PaymentServlet" method="post"
              id="payForm" onsubmit="handleSubmit(event)">
            <input type="hidden" name="paymentMethod" id="paymentMethodInput" value="CARD">

            <!-- CARD -->
            <div class="pay-section active" id="section-CARD">
                <div class="field-group">
                    <label>Cardholder Name</label>
                    <input type="text" name="cardHolderName" placeholder="Name on card" autocomplete="cc-name">
                </div>
                <div class="field-group card-number-wrap">
                    <label>Card Number</label>
                    <input type="text" name="cardNumber" id="cardNumber" maxlength="19"
                           placeholder="1234 5678 9012 3456"
                           oninput="formatCard(this)" autocomplete="cc-number">
                    <span class="card-brand" id="cardBrandIcon">💳</span>
                </div>
                <div class="field-row">
                    <div class="field-group">
                        <label>Expiry</label>
                        <input type="text" name="cardExpiry" placeholder="MM / YY" maxlength="7"
                               oninput="formatExpiry(this)" autocomplete="cc-exp">
                    </div>
                    <div class="field-group">
                        <label>CVV</label>
                        <input type="password" name="cvv" placeholder="•••" maxlength="4" autocomplete="cc-csc">
                    </div>
                </div>
            </div>

            <!-- UPI -->
            <div class="pay-section" id="section-UPI">
                <div class="upi-box">
                    <div class="qr-placeholder">⬛</div>
                    <p>Scan QR with any UPI app</p>
                    <p style="margin-top:.3rem; font-size:.72rem;">or enter UPI ID below</p>
                </div>
                <div class="field-group">
                    <label>UPI ID</label>
                    <input type="text" name="upiId" placeholder="yourname@upi">
                </div>
            </div>

            <!-- NET BANKING -->
            <div class="pay-section" id="section-NET_BANKING">
                <div class="field-group">
                    <label>Select Bank</label>
                    <select name="bankName">
                        <option value="">-- Select your bank --</option>
                        <option>State Bank of India</option>
                        <option>HDFC Bank</option>
                        <option>ICICI Bank</option>
                        <option>Axis Bank</option>
                        <option>Kotak Mahindra Bank</option>
                        <option>Punjab National Bank</option>
                        <option>Bank of Baroda</option>
                        <option>Canara Bank</option>
                        <option>Other</option>
                    </select>
                </div>
                <p style="font-size:.8rem; color:var(--ink-soft); margin-top:-.5rem;">
                    You will be redirected to your bank's secure portal.
                </p>
            </div>

            <!-- WALLET -->
            <div class="pay-section" id="section-WALLET">
                <div class="field-group">
                    <label>Select Wallet</label>
                    <select name="walletType">
                        <option value="">-- Select wallet --</option>
                        <option>Paytm</option>
                        <option>PhonePe</option>
                        <option>Amazon Pay</option>
                        <option>Mobikwik</option>
                        <option>FreeCharge</option>
                    </select>
                </div>
            </div>

            <button type="submit" class="pay-btn">
                🔒 Pay ₹<%= String.format("%.2f", orderAmount) %>
            </button>
        </form>
    </div>
</div>

<script>
    function switchTab(method, el) {
        document.querySelectorAll('.method-tab').forEach(t => t.classList.remove('active'));
        document.querySelectorAll('.pay-section').forEach(s => s.classList.remove('active'));
        el.classList.add('active');
        document.getElementById('section-' + method).classList.add('active');
        document.getElementById('paymentMethodInput').value = method;
    }

    function formatCard(input) {
        let val = input.value.replace(/\D/g, '').substring(0, 16);
        input.value = val.replace(/(.{4})/g, '$1 ').trim();
        const icon = document.getElementById('cardBrandIcon');
        if (val.startsWith('4')) icon.textContent = '💳';
        else if (/^5[1-5]/.test(val)) icon.textContent = '🟠';
        else if (/^3[47]/.test(val)) icon.textContent = '🟦';
        else icon.textContent = '💳';
    }

    function formatExpiry(input) {
        let val = input.value.replace(/\D/g, '').substring(0, 4);
        if (val.length >= 2) val = val.substring(0, 2) + ' / ' + val.substring(2);
        input.value = val;
    }

    function handleSubmit(e) {
        document.getElementById('loadingOverlay').classList.add('show');
    }
</script>

</body>
</html>
