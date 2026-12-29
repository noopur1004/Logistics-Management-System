package controller;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.User;
import util.DBConnection;
import java.io.IOException;
import java.sql.*;

@WebServlet("/addToCart")
public class AddToCartController extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        try {

            int pid = Integer.parseInt(request.getParameter("pid"));
            int qty = Integer.parseInt(request.getParameter("qty"));

            Connection con = DBConnection.getConnection();

            // ✅ CHECK IF PRODUCT ALREADY EXISTS IN CART
            String checkSql = "SELECT quantity FROM cart WHERE customer_id=? AND product_id=?";
            PreparedStatement checkPs = con.prepareStatement(checkSql);
            checkPs.setInt(1, user.getUserId());
            checkPs.setInt(2, pid);

            ResultSet rs = checkPs.executeQuery();

            if (rs.next()) {

                // ✅ UPDATE QUANTITY
                int existingQty = rs.getInt("quantity");
                int newQty = existingQty + qty;

                String updateSql = "UPDATE cart SET quantity=? WHERE customer_id=? AND product_id=?";
                PreparedStatement updatePs = con.prepareStatement(updateSql);
                updatePs.setInt(1, newQty);
                updatePs.setInt(2, user.getUserId());
                updatePs.setInt(3, pid);
                updatePs.executeUpdate();

            } else {

                // ✅ INSERT NEW ROW
                String insertSql = "INSERT INTO cart(customer_id, product_id, quantity) VALUES(?,?,?)";
                PreparedStatement insertPs = con.prepareStatement(insertSql);
                insertPs.setInt(1, user.getUserId());
                insertPs.setInt(2, pid);
                insertPs.setInt(3, qty);
                insertPs.executeUpdate();
            }

            session.setAttribute("success", "Product added to cart successfully!");

        } catch (Exception e) {
            session.setAttribute("success", "Something went wrong!");
        }

        response.sendRedirect("customer_products.jsp");
    }
}