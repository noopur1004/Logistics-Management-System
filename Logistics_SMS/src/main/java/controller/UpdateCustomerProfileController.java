package controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.User;
import util.DBConnection;

@WebServlet("/updateCustomerProfile")
public class UpdateCustomerProfileController extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest req, HttpServletResponse res)
    throws ServletException, IOException {

        Connection con = null;
        PreparedStatement ps = null;

        try {
            HttpSession session = req.getSession();
            User user = (User) session.getAttribute("user");

            if (user == null) {
                res.sendRedirect(req.getContextPath() + "/login.jsp");
                return;
            }

            int id = user.getUserId();

            String name    = req.getParameter("name")    != null ? req.getParameter("name").trim()    : "";
            String phone   = req.getParameter("phone")   != null ? req.getParameter("phone").trim()   : "";
            String address = req.getParameter("address") != null ? req.getParameter("address").trim() : "";
            String city    = req.getParameter("city")    != null ? req.getParameter("city").trim()    : "";
            String state   = req.getParameter("state")   != null ? req.getParameter("state").trim()   : "";
            String pincode = req.getParameter("pincode") != null ? req.getParameter("pincode").trim() : "";

            con = DBConnection.getConnection();

            // Step 1: Save to DB
            ps = con.prepareStatement(
                 "UPDATE users SET name=?,phone=?,address=?,city=?,state=?,pincode=? WHERE user_id=?");
            ps.setString(1, name);
            ps.setString(2, phone);
            ps.setString(3, address);
            ps.setString(4, city);
            ps.setString(5, state);
            ps.setString(6, pincode);
            ps.setInt(7, id);
            ps.executeUpdate();
            ps.close();

            // Step 2: Re-fetch the saved row from DB and rebuild session from scratch
            // This guarantees the session always reflects exactly what is in the DB
            ps = con.prepareStatement(
                 "SELECT * FROM users WHERE user_id=?");
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                User freshUser = new User();
                freshUser.setUserId(rs.getInt("user_id"));
                freshUser.setName(rs.getString("name"));
                freshUser.setEmail(rs.getString("email"));
                freshUser.setRole(rs.getString("role"));
                freshUser.setPhone(rs.getString("phone"));
                freshUser.setAddress(rs.getString("address"));
                freshUser.setCity(rs.getString("city"));
                freshUser.setState(rs.getString("state"));
                freshUser.setPincode(rs.getString("pincode"));

                // Replace old session user with freshly loaded one
                session.setAttribute("user", freshUser);
            }

            res.sendRedirect(req.getContextPath() + "/profile.jsp");

        } catch (Exception e) {
            e.printStackTrace();
            res.sendRedirect(req.getContextPath() + "/profile.jsp?error=updateFailed");
        } finally {
            try { if (ps  != null) ps.close();  } catch (Exception ignored) {}
            try { if (con != null) con.close(); } catch (Exception ignored) {}
        }
    }
}
