package com.assistance.api.tickets.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import java.time.LocalDateTime;
import java.math.BigDecimal;

@Data
@Entity
@Table(name = "tickets")
@NoArgsConstructor
@AllArgsConstructor
public class Ticket {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(nullable = false, unique = true)
    private String ticketNumber;
    
    @Column(nullable = false)
    private Long clientId;
    
    @Column
    private Long assignedTechnicianId;
    
    @Column(nullable = false)
    private String title;
    
    @Column(columnDefinition = "TEXT")
    private String description;
    
    @Column(nullable = false)
    private String status = "OPEN";
    
    @Column(nullable = false)
    private String requestMode = "DIRECT"; // "DIRECT" or "BIDDING"

    
    @Column(nullable = false)
    private String priority = "MEDIUM";
    
    @Column(nullable = false)
    private String severity = "MEDIUM";
    
    @Column(nullable = true)
    private String category;
    
    @Column
    private String subcategory;
    
    @Column
    private LocalDateTime dueDate;
    
    @Column
    private LocalDateTime resolvedAt;
    
    @Column(columnDefinition = "TEXT")
    private String resolution;
    
    @Column
    private Integer estimatedTimeMinutes;
    
    @Column
    private Integer actualTimeMinutes;
    
    @Column
    private String location;
    
    @Column
    private String latitude;
    
    @Column
    private String longitude;
    
    @Column
    private BigDecimal estimatedPrice;
    
    @Column
    private BigDecimal finalPrice;
    
    @Column
    private String currency = "MAD";
    
    @Column(columnDefinition = "TIMESTAMP DEFAULT CURRENT_TIMESTAMP")
    private LocalDateTime createdAt;
    
    @Column(columnDefinition = "TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP")
    private LocalDateTime updatedAt;
}
