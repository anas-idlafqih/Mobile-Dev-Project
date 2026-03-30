package com.assistance.api.tickets.repository;

import com.assistance.api.tickets.entity.TicketAssignment;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;

@Repository
public interface TicketAssignmentRepository extends JpaRepository<TicketAssignment, Long> {
    List<TicketAssignment> findByTicketId(Long ticketId);
    List<TicketAssignment> findByTechnicianId(Long technicianId);
    List<TicketAssignment> findByStatus(String status);
    List<TicketAssignment> findByTechnicianIdAndStatus(Long technicianId, String status);
}
