package dao;

import model.Payment;

public interface PaymentDAO {
    boolean insertPayment(Payment payment);
    boolean updatePaymentStatus(String transactionId, String status);
    Payment getPaymentByTransactionId(String transactionId);
    Payment getPaymentByOrderId(int orderId);
}

