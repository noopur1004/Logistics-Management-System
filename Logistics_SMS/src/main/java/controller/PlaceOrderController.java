package controller;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.User;
import util.DBConnection;

import java.io.IOException;
import java.sql.*;

@WebServlet("/placeOrder")
public class PlaceOrderController extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        // ✅ Read payNow flag from form — "true" means go to payment, "false" means go to orders
        boolean payNow = "true".equals(request.getParameter("payNow"));

        try (Connection con = DBConnection.getConnection()) {

            con.setAutoCommit(false);

            String cartSql = "SELECT p.product_id, p.price, p.seller_id, c.quantity " +
                             "FROM cart c JOIN products p ON c.product_id=p.product_id " +
                             "WHERE c.customer_id=?";

            PreparedStatement cartPs = con.prepareStatement(cartSql);
            cartPs.setInt(1, user.getUserId());
            ResultSet cartRs = cartPs.executeQuery();

            int    lastOrderId  = 0;
            int    lastSellerId = 0;
            double grandTotal   = 0;

            while (cartRs.next()) {
                int    pid         = cartRs.getInt("product_id");
                int    sellerId    = cartRs.getInt("seller_id");
                int    qty         = cartRs.getInt("quantity");
                double price       = cartRs.getDouble("price");
                double totalAmount = price * qty;

                grandTotal   += totalAmount;
                lastSellerId  = sellerId;

                PreparedStatement orderPs = con.prepareStatement(
                    "INSERT INTO orders(customer_id, seller_id, status, total_amount) VALUES (?,?,?,?)",
                    Statement.RETURN_GENERATED_KEYS);
                orderPs.setInt(1, user.getUserId());
                orderPs.setInt(2, sellerId);
                orderPs.setString(3, "PLACED");
                orderPs.setDouble(4, totalAmount);
                orderPs.executeUpdate();

                ResultSet orderRs = orderPs.getGeneratedKeys();
                orderRs.next();
                lastOrderId = orderRs.getInt(1);

                PreparedStatement itemPs = con.prepareStatement(
                    "INSERT INTO order_items(order_id, product_id, quantity, price) VALUES (?,?,?,?)");
                itemPs.setInt(1, lastOrderId);
                itemPs.setInt(2, pid);
                itemPs.setInt(3, qty);
                itemPs.setDouble(4, price);
                itemPs.executeUpdate();
            }

            // Clear cart
            PreparedStatement clearPs = con.prepareStatement("DELETE FROM cart WHERE customer_id=?");
            clearPs.setInt(1, user.getUserId());
            clearPs.executeUpdate();

            con.commit();

            if (payNow) {
                // ✅ Go to payment gateway
                session.setAttribute("orderId",     lastOrderId);
                session.setAttribute("sellerId",    lastSellerId);
                session.setAttribute("orderAmount", grandTotal);
                response.sendRedirect("PaymentServlet");
            } else {
                // ✅ Just place the order, go to My Orders — customer will pay later
                session.setAttribute("success", "Order placed! You can pay from My Orders anytime.");
                response.sendRedirect("customer_orders.jsp");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("cart.jsp");
        }
    }
}
