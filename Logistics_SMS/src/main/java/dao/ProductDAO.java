package dao;

import model.Product;
import java.util.List;

public interface ProductDAO {
    void add(Product p);
    void update(Product p);
    void delete(int productId);
    List<Product> getBySeller(int sellerId);
    List<Product> getAll();
    Product getById(int id);
    void reduceStock(int productId, int qty);
}