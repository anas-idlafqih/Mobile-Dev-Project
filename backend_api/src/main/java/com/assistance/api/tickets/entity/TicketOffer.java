package com.assistance.api.tickets.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import java.time.LocalDateTime;
import java.math.BigDecimal;

@Data
@Entity
@Table(name = "ticket_offers")
@NoArgsConstructor
@AllArgsConstructor
public class TicketOffer {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(nullable = false)
    private Long ticketId;
    
    @Column(nullable = false)
    private Long technicianId;
    
    @Column(nullable = false)
    private BigDecimal price;
    
    @Column(columnDefinition = "TEXT")
    private String message;
    
    @Column(nullable = false)
    private String status = "PENDING"; // PENDING, ACCEPTED, REJECTED
    
    @Column(columnDefinition = "TIMESTAMP DEFAULT CURRENT_TIMESTAMP")
    private LocalDateTime createdAt = java.time.LocalDateTime.now();
    
    @Column(columnDefinition = "TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP")
    private LocalDateTime updatedAt = java.time.LocalDateTime.now();
    
    // Quick constructor for standard fields
    public TicketOffer(Long ticketId, Long technicianId, BigDecimal price, String message) {
        this.ticketId = ticketId;
        this.technicianId = technicianId;
        this.price = price;
        this.message = message;
    }
}
