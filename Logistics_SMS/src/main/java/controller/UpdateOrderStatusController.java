package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import util.DBConnection;

@WebServlet("/updateOrderStatus")
public class UpdateOrderStatusController extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Connection con = null;
        PreparedStatement ps = null;

        try {

            int orderId = Integer.parseInt(request.getParameter("orderId"));
            String status = request.getParameter("status");
            String shipment = request.getParameter("shipment");
            String filter = request.getParameter("filter");

            if (filter == null) {
                filter = "all";
            }

            con = DBConnection.getConnection();

            /* ==============================
               CASE 1: ACCEPT ORDER
            ============================== */
            if ("ACCEPTED".equals(status)) {

                String trackingId = "TRK" + System.currentTimeMillis();

                ps = con.prepareStatement(
                        "UPDATE orders SET status=?, shipment_status='CONFIRMED', " +
                        "tracking_id=COALESCE(tracking_id, ?) WHERE order_id=?"
                );

                ps.setString(1, "ACCEPTED");
                ps.setString(2, trackingId);
                ps.setInt(3, orderId);
                ps.executeUpdate();
                ps.close();
            }

            /* ==============================
               CASE 2: REJECT ORDER
            ============================== */
            else if ("REJECTED".equals(status)) {

                ps = con.prepareStatement(
                        "UPDATE orders SET status='REJECTED', shipment_status=NULL, tracking_id=NULL WHERE order_id=?"
                );

                ps.setInt(1, orderId);
                ps.executeUpdate();
                ps.close();
            }

            /* ==============================
               CASE 3: UPDATE SHIPMENT
            ============================== */
            if (shipment != null) {

                ps = con.prepareStatement(
                        "UPDATE orders SET shipment_status=? WHERE order_id=?"
                );

                ps.setString(1, shipment);
                ps.setInt(2, orderId);
                ps.executeUpdate();
                ps.close();
            }

            con.close();

            /* Redirect back with filter */
            response.sendRedirect("seller_orders.jsp?filter=" + filter);

        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().println("Error: " + e.getMessage());
        }
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doPost(request, response);
    }
}