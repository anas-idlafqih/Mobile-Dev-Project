package com.assistance.api.tickets.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import java.time.LocalDateTime;

@Data
@Entity
@Table(name = "ticket_assignments")
@NoArgsConstructor
@AllArgsConstructor
public class TicketAssignment {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(nullable = false)
    private Long ticketId;
    
    @Column(nullable = false)
    private Long technicianId;
    
    @Column(nullable = false)
    private String status = "ASSIGNED";
    
    @Column
    private LocalDateTime assignedAt;
    
    @Column
    private LocalDateTime completedAt;
    
    @Column
    private String notes;
    
    @Column(columnDefinition = "TIMESTAMP DEFAULT CURRENT_TIMESTAMP")
    private LocalDateTime createdAt;
    
    @Column(columnDefinition = "TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP")
    private LocalDateTime updatedAt;
}
