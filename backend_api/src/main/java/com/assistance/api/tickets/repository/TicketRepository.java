package com.assistance.api.tickets.repository;

import com.assistance.api.tickets.entity.Ticket;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;
import java.util.Optional;

@Repository
public interface TicketRepository extends JpaRepository<Ticket, Long> {
    Optional<Ticket> findByTicketNumber(String ticketNumber);
    List<Ticket> findByClientId(Long clientId);
    List<Ticket> findByAssignedTechnicianId(Long technicianId);
    List<Ticket> findByStatus(String status);
    List<Ticket> findByPriority(String priority);
    List<Ticket> findBySeverity(String severity);
    List<Ticket> findByCategory(String category);
    List<Ticket> findByStatusAndAssignedTechnicianId(String status, Long technicianId);
    List<Ticket> findByStatusAndClientId(String status, Long clientId);
}
