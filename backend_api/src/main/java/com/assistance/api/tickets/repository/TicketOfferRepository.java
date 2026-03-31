package com.assistance.api.tickets.repository;

import com.assistance.api.tickets.entity.TicketOffer;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface TicketOfferRepository extends JpaRepository<TicketOffer, Long> {
    List<TicketOffer> findByTicketId(Long ticketId);
    List<TicketOffer> findByTechnicianId(Long technicianId);
    boolean existsByTicketIdAndTechnicianId(Long ticketId, Long technicianId);
}
