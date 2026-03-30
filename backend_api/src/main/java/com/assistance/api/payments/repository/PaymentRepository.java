package com.assistance.api.payments.repository;

import com.assistance.api.payments.entity.Payment;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface PaymentRepository extends JpaRepository<Payment, Long> {
    List<Payment> findByUserId(Long userId);
    List<Payment> findByStatus(String status);
    Optional<Payment> findByTransactionId(String transactionId);
    List<Payment> findByCategory(String category);
    List<Payment> findByPaymentMethod(String paymentMethod);
}
