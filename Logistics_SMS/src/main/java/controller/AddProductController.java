package controller;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.Product;
import model.User;

import java.io.IOException;

import implementor.ProductDAOImpl;

@WebServlet("/addProduct")
public class AddProductController extends HttpServlet {
	private static final long serialVersionUID = 1L;
 protected void doPost(HttpServletRequest r,HttpServletResponse s)throws IOException{
   User u=(User)r.getSession().getAttribute("user");
   Product p=new Product();
   p.setSellerId(u.getUserId());
   p.setName(r.getParameter("name"));
   p.setPrice(Double.parseDouble(r.getParameter("price")));
   p.setQuantity(Integer.parseInt(r.getParameter("qty")));
   new ProductDAOImpl().add(p);
   
   // AFTER product is successfully inserted
   HttpSession session = r.getSession();
   session.setAttribute("successMsg", "Product added successfully!");
   s.sendRedirect("seller_add_product.jsp");
   
 }
}