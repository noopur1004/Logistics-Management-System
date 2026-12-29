package controller;

import implementor.PaymentDAOImpl;
import model.Payment;
import model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.UUID;

@WebServlet("/PaymentServlet")
public class PaymentServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        User user = (User) session.getAttribute("user");
        if (!"CUSTOMER".equals(user.getRole())) {
            response.sendRedirect("login.jsp");
            return;
        }
        if (session.getAttribute("orderId") == null) {
            response.sendRedirect("cart.jsp");
            return;
        }

        request.getRequestDispatcher("payment.jsp").forward(request, response);
    }
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        User user = (User) session.getAttribute("user");
        int customerId = user.getUserId();

        // ✅ These are set by PlaceOrderController / PlaceSingleOrderController
        int    orderId  = (int)    session.getAttribute("orderId");
        int    sellerId = (int)    session.getAttribute("sellerId");
        double amount   = Double.parseDouble(session.getAttribute("orderAmount").toString());

        String paymentMethod = request.getParameter("paymentMethod");

        // Generate unique transaction ID
        String transactionId = "TXN-" + UUID.randomUUID().toString().toUpperCase()
                                          .replace("-", "").substring(0, 12);

        Payment payment = new Payment(orderId, customerId, sellerId, amount, paymentMethod, transactionId);

        // Handle per payment method
        if ("CARD".equals(paymentMethod)) {
            String cardNumber = request.getParameter("cardNumber");
            if (cardNumber == null || cardNumber.replaceAll("\\s", "").length() != 16) {
                request.setAttribute("error", "Invalid card number.");
                request.getRequestDispatcher("payment.jsp").forward(request, response);
                return;
            }
            String masked = "**** **** **** " + cardNumber.replaceAll("\\s", "").substring(12);
            payment.setCardHolderName(request.getParameter("cardHolderName"));
            payment.setMaskedCardNumber(masked);
            payment.setCardExpiry(request.getParameter("cardExpiry"));

        } else if ("UPI".equals(paymentMethod)) {
            String upiId = request.getParameter("upiId");
            if (upiId == null || !upiId.contains("@")) {
                request.setAttribute("error", "Invalid UPI ID.");
                request.getRequestDispatcher("payment.jsp").forward(request, response);
                return;
            }
            payment.setUpiId(upiId);

        } else if ("NET_BANKING".equals(paymentMethod)) {
            payment.setCardHolderName(request.getParameter("bankName"));

        } else if ("WALLET".equals(paymentMethod)) {
            payment.setCardHolderName(request.getParameter("walletType"));
        }

        // Simulate payment (replace with Razorpay/PayU SDK call in production)
        boolean paymentSuccess = Math.random() > 0.1;
        payment.setPaymentStatus(paymentSuccess ? "SUCCESS" : "FAILED");

        // Save to DB
        PaymentDAOImpl dao = new PaymentDAOImpl();
        dao.insertPayment(payment);

        if (paymentSuccess) {
            session.setAttribute("transactionId", transactionId);
            session.setAttribute("paidAmount", amount);
            session.setAttribute("paymentMethod", paymentMethod);
            // Clean up payment session attrs
            session.removeAttribute("orderId");
            session.removeAttribute("orderAmount");
            session.removeAttribute("sellerId");
            response.sendRedirect("paymentSuccess.jsp");
        } else {
            request.setAttribute("error", "Payment failed. Please try again.");
            request.setAttribute("transactionId", transactionId);
            request.getRequestDispatcher("paymentFailed.jsp").forward(request, response);
        }
    }
}
