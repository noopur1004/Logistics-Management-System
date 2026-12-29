package controller;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.User;
import util.DBConnection;
import java.io.IOException;
import java.sql.*;
@WebServlet("/InitPaymentServlet")
public class InitPaymentServlet extends HttpServlet {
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
        int orderId;
        try {
            orderId = Integer.parseInt(request.getParameter("orderId"));
        } catch (NumberFormatException e) {
            response.sendRedirect("customer_orders.jsp");
            return;
        }
        try (Connection con = DBConnection.getConnection()) {
            PreparedStatement ps = con.prepareStatement(
                "SELECT order_id, seller_id, total_amount FROM orders " +
                "WHERE order_id = ? AND customer_id = ?"
            );
            ps.setInt(1, orderId);
            ps.setInt(2, user.getUserId());
            ResultSet rs = ps.executeQuery();
            if (!rs.next()) {
                // Order not found or doesn't belong to this customer
                response.sendRedirect("customer_orders.jsp");
                return;
            }

            int    sellerId = rs.getInt("seller_id");
            double amount   = rs.getDouble("total_amount");

            // 2. Check if already paid successfully — prevent double payment
            PreparedStatement checkPs = con.prepareStatement(
                "SELECT payment_id FROM payments WHERE order_id = ? AND payment_status = 'SUCCESS'"
            );
            checkPs.setInt(1, orderId);
            ResultSet checkRs = checkPs.executeQuery();

            if (checkRs.next()) {
                // Already paid — redirect back with a message
                session.setAttribute("success", "Order #" + orderId + " is already paid!");
                response.sendRedirect("customer_orders.jsp");
                return;
            }

            // 3. Set session attributes and go to payment page
            session.setAttribute("orderId",     orderId);
            session.setAttribute("sellerId",    sellerId);
            session.setAttribute("orderAmount", amount);

            response.sendRedirect("PaymentServlet");

        } catch (SQLException e) {
            e.printStackTrace();
            response.sendRedirect("customer_orders.jsp");
        }
    }
}
