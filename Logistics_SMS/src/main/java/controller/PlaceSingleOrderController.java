package controller;

import java.io.IOException;
import java.sql.*;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import model.User;
import util.DBConnection;

@WebServlet("/placeSingleOrder")
public class PlaceSingleOrderController extends HttpServlet {
    private static final long serialVersionUID = 1L;
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        if (user == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        int productId = Integer.parseInt(request.getParameter("productId"));
        int quantity  = Integer.parseInt(request.getParameter("quantity"));
        boolean payNow = "true".equals(request.getParameter("payNow"));
        try (Connection con = DBConnection.getConnection()) {
            PreparedStatement ps = con.prepareStatement(
                    "SELECT price, seller_id FROM products WHERE product_id=?");
            ps.setInt(1, productId);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                double price    = rs.getDouble("price");
                int    sellerId = rs.getInt("seller_id");
                double total    = price * quantity;

                PreparedStatement orderPs = con.prepareStatement(
                    "INSERT INTO orders(customer_id, seller_id, total_amount, status) VALUES(?,?,?,'PLACED')",
                    Statement.RETURN_GENERATED_KEYS);
                orderPs.setInt(1, user.getUserId());
                orderPs.setInt(2, sellerId);
                orderPs.setDouble(3, total);
                orderPs.executeUpdate();

                ResultSet keys = orderPs.getGeneratedKeys();
                keys.next();
                int orderId = keys.getInt(1);

                PreparedStatement itemPs = con.prepareStatement(
                    "INSERT INTO order_items(order_id, product_id, quantity, price) VALUES(?,?,?,?)");
                itemPs.setInt(1, orderId);
                itemPs.setInt(2, productId);
                itemPs.setInt(3, quantity);
                itemPs.setDouble(4, price);
                itemPs.executeUpdate();

                PreparedStatement deletePs = con.prepareStatement(
                    "DELETE FROM cart WHERE customer_id=? AND product_id=?");
                deletePs.setInt(1, user.getUserId());
                deletePs.setInt(2, productId);
                deletePs.executeUpdate();

                if (payNow) {
                    // ✅ Go to payment gateway
                    session.setAttribute("orderId",     orderId);
                    session.setAttribute("sellerId",    sellerId);
                    session.setAttribute("orderAmount", total);
                    response.sendRedirect("PaymentServlet");
                } else {
                    // ✅ Order placed, pay later from My Orders
                    session.setAttribute("success", "Order placed! You can pay from My Orders anytime.");
                    response.sendRedirect("customer_orders.jsp");
                }
                return;
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        response.sendRedirect("cart.jsp");
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        doPost(request, response);
    }
}
