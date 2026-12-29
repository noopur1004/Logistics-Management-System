package implementor;

import dao.UserDAO;
import model.User;
import util.DBConnection;

import java.sql.*;
import org.mindrot.jbcrypt.BCrypt;

public class UserDAOImpl implements UserDAO {

    // ================= REGISTER =================
    public boolean register(String name, String email, String password, String role) {

        String sql = "INSERT INTO users(name,email,password,role) VALUES(?,?,?,?)";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            String hashedPassword = BCrypt.hashpw(password, BCrypt.gensalt());

            ps.setString(1, name);
            ps.setString(2, email);
            ps.setString(3, hashedPassword);
            ps.setString(4, role);

            return ps.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // ================= LOGIN =================
    public User login(String email, String password, String role) {

        String sql = "SELECT * FROM users WHERE email=? AND role=?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, email);
            ps.setString(2, role);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {

                String storedHashedPassword = rs.getString("password");

                if (BCrypt.checkpw(password, storedHashedPassword)) {

                    User u = new User();
                    u.setUserId(rs.getInt("user_id"));
                    u.setName(rs.getString("name"));
                    u.setEmail(rs.getString("email"));
                    u.setRole(rs.getString("role"));
                    // ✅ FIX: Load ALL profile fields into session on login
                    u.setPhone(rs.getString("phone"));
                    u.setAddress(rs.getString("address"));
                    u.setCity(rs.getString("city"));
                    u.setState(rs.getString("state"));
                    u.setPincode(rs.getString("pincode"));

                    return u;
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return null;
    }
}