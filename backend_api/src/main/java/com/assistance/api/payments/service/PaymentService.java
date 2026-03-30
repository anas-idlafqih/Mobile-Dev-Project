package com.assistance.api.payments.service;

import com.assistance.api.payments.entity.Payment;
import com.assistance.api.payments.repository.PaymentRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Service
public class PaymentService {
    
    @Autowired
    private PaymentRepository paymentRepository;
    
    /**
     * Create new payment
     */
    public Payment createPayment(Payment payment) {
        payment.setCreatedAt(LocalDateTime.now());
        payment.setUpdatedAt(LocalDateTime.now());
        if (payment.getStatus() == null) {
            payment.setStatus("PENDING");
        }
        if (payment.getCurrency() == null) {
            payment.setCurrency("USD");
        }
        return paymentRepository.save(payment);
    }
    
    /**
     * Get all payments
     */
    public List<Payment> getAllPayments() {
        return paymentRepository.findAll();
    }
    
    /**
     * Get payment by ID
     */
    public Optional<Payment> getPaymentById(Long id) {
        return paymentRepository.findById(id);
    }
    
    /**
     * Get payments by user ID
     */
    public List<Payment> getPaymentsByUserId(Long userId) {
        return paymentRepository.findByUserId(userId);
    }
    
    /**
     * Get payments by status
     */
    public List<Payment> getPaymentsByStatus(String status) {
        return paymentRepository.findByStatus(status);
    }
    
    /**
     * Get payment by transaction ID
     */
    public Optional<Payment> getPaymentByTransactionId(String transactionId) {
        return paymentRepository.findByTransactionId(transactionId);
    }
    
    /**
     * Get payments by category
     */
    public List<Payment> getPaymentsByCategory(String category) {
        return paymentRepository.findByCategory(category);
    }
    
    /**
     * Get payments by payment method
     */
    public List<Payment> getPaymentsByPaymentMethod(String paymentMethod) {
        return paymentRepository.findByPaymentMethod(paymentMethod);
    }
    
    /**
     * Update payment
     */
    public Payment updatePayment(Long id, Payment paymentDetails) {
        Optional<Payment> existingPayment = paymentRepository.findById(id);
        if (existingPayment.isPresent()) {
            Payment payment = existingPayment.get();
            if (paymentDetails.getAmount() != null) payment.setAmount(paymentDetails.getAmount());
            if (paymentDetails.getCurrency() != null) payment.setCurrency(paymentDetails.getCurrency());
            if (paymentDetails.getPaymentMethod() != null) payment.setPaymentMethod(paymentDetails.getPaymentMethod());
            if (paymentDetails.getStatus() != null) payment.setStatus(paymentDetails.getStatus());
            if (paymentDetails.getTransactionId() != null) payment.setTransactionId(paymentDetails.getTransactionId());
            if (paymentDetails.getDescription() != null) payment.setDescription(paymentDetails.getDescription());
            if (paymentDetails.getCategory() != null) payment.setCategory(paymentDetails.getCategory());
            payment.setUpdatedAt(LocalDateTime.now());
            return paymentRepository.save(payment);
        }
        return null;
    }
    
    /**
     * Delete payment by ID
     */
    public Boolean deletePayment(Long id) {
        if (paymentRepository.existsById(id)) {
            paymentRepository.deleteById(id);
            return true;
        }
        return false;
    }
    
    /**
     * Process payment (update status to COMPLETED)
     */
    public Payment processPayment(Long id) {
        Optional<Payment> payment = paymentRepository.findById(id);
        if (payment.isPresent()) {
            Payment p = payment.get();
            p.setStatus("COMPLETED");
            p.setUpdatedAt(LocalDateTime.now());
            return paymentRepository.save(p);
        }
        return null;
    }
    
    /**
     * Cancel payment (update status to CANCELLED)
     */
    public Payment cancelPayment(Long id) {
        Optional<Payment> payment = paymentRepository.findById(id);
        if (payment.isPresent()) {
            Payment p = payment.get();
            p.setStatus("CANCELLED");
            p.setUpdatedAt(LocalDateTime.now());
            return paymentRepository.save(p);
        }
        return null;
    }
}
