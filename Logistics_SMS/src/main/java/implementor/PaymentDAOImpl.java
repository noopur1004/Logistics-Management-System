package implementor;

import dao.PaymentDAO;
import model.Payment;
import util.DBConnection;

import java.sql.*;

public class PaymentDAOImpl implements PaymentDAO {

    @Override
    public boolean insertPayment(Payment payment) {
        String sql = "INSERT INTO payments (order_id, customer_id, seller_id, amount, " +
                     "payment_method, payment_status, transaction_id, " +
                     "card_holder_name, masked_card_number, card_expiry, upi_id) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, payment.getOrderId());
            ps.setInt(2, payment.getCustomerId());
            ps.setInt(3, payment.getSellerId());
            ps.setDouble(4, payment.getAmount());
            ps.setString(5, payment.getPaymentMethod());
            ps.setString(6, payment.getPaymentStatus());
            ps.setString(7, payment.getTransactionId());
            ps.setString(8, payment.getCardHolderName());
            ps.setString(9, payment.getMaskedCardNumber());
            ps.setString(10, payment.getCardExpiry());
            ps.setString(11, payment.getUpiId());

            return ps.executeUpdate() > 0;

        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    @Override
    public boolean updatePaymentStatus(String transactionId, String status) {
        String sql = "UPDATE payments SET payment_status = ? WHERE transaction_id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, status);
            ps.setString(2, transactionId);
            return ps.executeUpdate() > 0;

        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    @Override
    public Payment getPaymentByTransactionId(String transactionId) {
        String sql = "SELECT * FROM payments WHERE transaction_id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, transactionId);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                return mapPayment(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    @Override
    public Payment getPaymentByOrderId(int orderId) {
        String sql = "SELECT * FROM payments WHERE order_id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, orderId);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                return mapPayment(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    private Payment mapPayment(ResultSet rs) throws SQLException {
        Payment p = new Payment();
        p.setPaymentId(rs.getInt("payment_id"));
        p.setOrderId(rs.getInt("order_id"));
        p.setCustomerId(rs.getInt("customer_id"));
        p.setSellerId(rs.getInt("seller_id"));
        p.setAmount(rs.getDouble("amount"));
        p.setPaymentMethod(rs.getString("payment_method"));
        p.setPaymentStatus(rs.getString("payment_status"));
        p.setTransactionId(rs.getString("transaction_id"));
        p.setPaymentDate(rs.getString("payment_date"));
        p.setCardHolderName(rs.getString("card_holder_name"));
        p.setMaskedCardNumber(rs.getString("masked_card_number"));
        p.setCardExpiry(rs.getString("card_expiry"));
        p.setUpiId(rs.getString("upi_id"));
        return p;
    }
}

