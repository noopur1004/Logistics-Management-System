package dao;

import model.User;

public interface UserDAO {
    boolean register(String name, String email, String password, String role);
    User login(String email, String password, String role);
}