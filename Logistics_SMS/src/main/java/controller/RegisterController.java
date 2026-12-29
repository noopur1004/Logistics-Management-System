package controller;

import dao.UserDAO;
import implementor.UserDAOImpl;
import java.io.IOException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/register")
public class RegisterController extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        String name = req.getParameter("name");
        String email = req.getParameter("email");
        String password = req.getParameter("password");
        String role = req.getParameter("role");

        UserDAO dao = new UserDAOImpl();
        boolean success = dao.register(name, email, password, role);

        if (success)
            resp.sendRedirect("login.jsp?registered=true");
        else
            resp.sendRedirect("register.jsp?error=true");
    }
}