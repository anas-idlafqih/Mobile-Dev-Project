package com.assistance.api.dashboard.service;

import com.assistance.api.dashboard.dto.DashboardStats;
import com.assistance.api.tickets.repository.TicketRepository;
import com.assistance.api.users.repository.UserRepository;
import com.assistance.api.payments.repository.PaymentRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import java.math.BigDecimal;

@Service
public class DashboardService {
    
    @Autowired
    private UserRepository userRepository;
    
    @Autowired
    private TicketRepository ticketRepository;
    
    @Autowired
    private PaymentRepository paymentRepository;
    
    public DashboardStats getDashboardStats() {
        DashboardStats stats = new DashboardStats();
        
        stats.setTotalUsers((long) userRepository.findAll().size());
        stats.setTotalClients((long) userRepository.findByRole("CLIENT").size());
        stats.setTotalProviders((long) userRepository.findByRole("TECHNICIAN").size());
        stats.setTotalTickets((long) ticketRepository.findAll().size());
        stats.setOpenTickets((long) ticketRepository.findByStatus("OPEN").size());
        stats.setResolvedTickets((long) ticketRepository.findByStatus("RESOLVED").size());
        stats.setClosedTickets((long) ticketRepository.findByStatus("CLOSED").size());
        
        BigDecimal totalRevenue = BigDecimal.ZERO;
        for (var payment : paymentRepository.findAll()) {
            if ("COMPLETED".equals(payment.getStatus())) {
                totalRevenue = totalRevenue.add(payment.getAmount());
            }
        }
        stats.setTotalRevenue(totalRevenue);
        
        Double avgProviderRating = userRepository.findByRole("TECHNICIAN").stream()
                .mapToDouble(u -> u.getAverageRating() != null ? u.getAverageRating() : 0.0)
                .average()
                .orElse(0.0);
        stats.setAverageProviderRating(avgProviderRating);
        
        Double avgClientSatisfaction = userRepository.findByRole("CLIENT").stream()
                .mapToDouble(u -> u.getAverageRating() != null ? u.getAverageRating() : 0.0)
                .average()
                .orElse(0.0);
        stats.setAverageClientSatisfaction(avgClientSatisfaction);
        
        return stats;
    }
    
    public Long getTotalUsers() {
        return (long) userRepository.findAll().size();
    }
    
    public Long getTotalTickets() {
        return (long) ticketRepository.findAll().size();
    }
    
    public Long getTotalClients() {
        return (long) userRepository.findByRole("CLIENT").size();
    }
    
    public Long getTotalProviders() {
        return (long) userRepository.findByRole("TECHNICIAN").size();
    }
    
    public Long getOpenTicketsCount() {
        return (long) ticketRepository.findByStatus("OPEN").size();
    }
    
    public Long getResolvedTicketsCount() {
        return (long) ticketRepository.findByStatus("RESOLVED").size();
    }
    
    public Long getClosedTicketsCount() {
        return (long) ticketRepository.findByStatus("CLOSED").size();
    }
    
    public BigDecimal getTotalRevenue() {
        return paymentRepository.findAll().stream()
                .filter(p -> "COMPLETED".equals(p.getStatus()))
                .map(p -> p.getAmount())
                .reduce(BigDecimal.ZERO, BigDecimal::add);
    }
}
