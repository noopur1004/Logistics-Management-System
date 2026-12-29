package controller;

import dao.UserDAO;
import implementor.UserDAOImpl;
import java.io.IOException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import model.User;

@WebServlet("/login")
public class LoginController extends HttpServlet {

    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws IOException, ServletException {

        String email = req.getParameter("email");
        String password = req.getParameter("password");
        String role = req.getParameter("role");

        UserDAO dao = new UserDAOImpl();
        User user = dao.login(email, password, role);

        if (user != null) {

            // ✅ CREATE SESSION PROPERLY
            HttpSession session = req.getSession();
            session.setAttribute("user", user);
            session.setAttribute("role", user.getRole());

            // ✅ Remember Me
            if ("on".equals(req.getParameter("remember"))) {
                Cookie cookie = new Cookie("rememberEmail", user.getEmail());
                cookie.setMaxAge(7 * 24 * 60 * 60); // 7 days
                resp.addCookie(cookie);
            }

            // ✅ Role Based Redirect
            if ("SELLER".equals(user.getRole())) {
                resp.sendRedirect("seller_dashboard.jsp");
            } else {
                resp.sendRedirect("customer_dashboard.jsp");
            }

        } else {

            // ❌ Login Failed
            req.setAttribute("error", "Invalid Credentials");
            req.getRequestDispatcher("login.jsp").forward(req, resp);
        }
    }
}