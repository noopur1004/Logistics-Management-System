package controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.User;
import util.DBConnection;
import util.PasswordUtil;

@WebServlet("/updateProfile")
public class UpdateProfileController extends HttpServlet {
	private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws IOException {

        User u = (User) req.getSession().getAttribute("user");

        if (u == null) {
            res.sendRedirect("login.jsp");
            return;
        }

        int id = u.getUserId();
        String name = req.getParameter("name");
        String password = req.getParameter("password");
        String confirmPassword = req.getParameter("confirmPassword");

        try (Connection con = DBConnection.getConnection()) {

            // Check password match
            if (password != null && !password.trim().isEmpty()) {

                if (!password.equals(confirmPassword)) {

                    res.getWriter().println(
                        "<script>alert('Passwords do not match');history.back();</script>"
                    );
                    return;
                }
            }

            String sql = "UPDATE users SET name=?";

            if (password != null && !password.trim().isEmpty()) {
                sql += ", password=?";
            }

            sql += " WHERE user_id=?";

            PreparedStatement ps = con.prepareStatement(sql);

            ps.setString(1, name);

            int index = 2;

            if (password != null && !password.trim().isEmpty()) {
                String hashed = PasswordUtil.hashPassword(password);
                ps.setString(index++, hashed);
            }

            ps.setInt(index, id);

            ps.executeUpdate();

            // update session
            u.setName(name);
            req.getSession().setAttribute("user", u);

            res.sendRedirect("seller_profile.jsp?success=1");

        } catch (Exception e) {
            e.printStackTrace();
            res.sendRedirect("seller_profile.jsp");
        }
    }
}