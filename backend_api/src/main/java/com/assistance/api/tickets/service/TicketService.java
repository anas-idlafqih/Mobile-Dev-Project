package com.assistance.api.tickets.service;

import com.assistance.api.tickets.entity.Ticket;
import com.assistance.api.tickets.repository.TicketRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Service
public class TicketService {
    
    @Autowired
    private TicketRepository ticketRepository;
    
    public Ticket createTicket(Ticket ticket) {
        ticket.setTicketNumber("TKT-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase());
        ticket.setCreatedAt(LocalDateTime.now());
        ticket.setUpdatedAt(LocalDateTime.now());
        if (ticket.getPriority() == null) ticket.setPriority("MEDIUM");
        if (ticket.getSeverity() == null) ticket.setSeverity("MEDIUM");
        if (ticket.getRequestMode() == null) ticket.setRequestMode("DIRECT");
        // Auto-set status based on requestMode
        if ("BIDDING".equals(ticket.getRequestMode())) {
            ticket.setStatus("OPEN_FOR_BIDS");
        } else {
            if (ticket.getStatus() == null) ticket.setStatus("OPEN");
        }
        return ticketRepository.save(ticket);
    }
    
    public List<Ticket> getAllTickets() {
        return ticketRepository.findAll();
    }
    
    public Optional<Ticket> getTicketById(Long id) {
        return ticketRepository.findById(id);
    }
    
    public Optional<Ticket> getTicketByNumber(String ticketNumber) {
        return ticketRepository.findByTicketNumber(ticketNumber);
    }
    
    public List<Ticket> getTicketsByClientId(Long clientId) {
        return ticketRepository.findByClientId(clientId);
    }
    
    public List<Ticket> getTicketsByTechnicianId(Long technicianId) {
        return ticketRepository.findByAssignedTechnicianId(technicianId);
    }
    
    public List<Ticket> getTicketsByStatus(String status) {
        return ticketRepository.findByStatus(status);
    }
    
    public List<Ticket> getTicketsByPriority(String priority) {
        return ticketRepository.findByPriority(priority);
    }
    
    public List<Ticket> getTicketsBySeverity(String severity) {
        return ticketRepository.findBySeverity(severity);
    }
    
    public List<Ticket> getTicketsByCategory(String category) {
        return ticketRepository.findByCategory(category);
    }
    
    public List<Ticket> getOpenTicketsForTechnician(Long technicianId) {
        return ticketRepository.findByStatusAndAssignedTechnicianId("OPEN", technicianId);
    }
    
    public List<Ticket> getOpenTicketsForClient(Long clientId) {
        return ticketRepository.findByStatusAndClientId("OPEN", clientId);
    }
    
    public Ticket updateTicket(Long id, Ticket ticketDetails) {
        Optional<Ticket> existingTicket = ticketRepository.findById(id);
        if (existingTicket.isPresent()) {
            Ticket ticket = existingTicket.get();
            if (ticketDetails.getTitle() != null) ticket.setTitle(ticketDetails.getTitle());
            if (ticketDetails.getDescription() != null) ticket.setDescription(ticketDetails.getDescription());
            if (ticketDetails.getStatus() != null) ticket.setStatus(ticketDetails.getStatus());
            if (ticketDetails.getPriority() != null) ticket.setPriority(ticketDetails.getPriority());
            if (ticketDetails.getSeverity() != null) ticket.setSeverity(ticketDetails.getSeverity());
            if (ticketDetails.getCategory() != null) ticket.setCategory(ticketDetails.getCategory());
            if (ticketDetails.getSubcategory() != null) ticket.setSubcategory(ticketDetails.getSubcategory());
            if (ticketDetails.getDueDate() != null) ticket.setDueDate(ticketDetails.getDueDate());
            if (ticketDetails.getAssignedTechnicianId() != null) ticket.setAssignedTechnicianId(ticketDetails.getAssignedTechnicianId());
            ticket.setUpdatedAt(LocalDateTime.now());
            return ticketRepository.save(ticket);
        }
        return null;
    }
    
    public Ticket resolveTicket(Long id, String resolution) {
        Optional<Ticket> ticket = ticketRepository.findById(id);
        if (ticket.isPresent()) {
            Ticket t = ticket.get();
            t.setStatus("RESOLVED");
            t.setResolution(resolution);
            t.setResolvedAt(LocalDateTime.now());
            t.setUpdatedAt(LocalDateTime.now());
            return ticketRepository.save(t);
        }
        return null;
    }
    
    public Ticket closeTicket(Long id) {
        Optional<Ticket> ticket = ticketRepository.findById(id);
        if (ticket.isPresent()) {
            Ticket t = ticket.get();
            t.setStatus("CLOSED");
            t.setUpdatedAt(LocalDateTime.now());
            return ticketRepository.save(t);
        }
        return null;
    }
    
    public Ticket assignTicketToTechnician(Long id, Long technicianId) {
        Optional<Ticket> ticket = ticketRepository.findById(id);
        if (ticket.isPresent()) {
            Ticket t = ticket.get();
            t.setAssignedTechnicianId(technicianId);
            t.setStatus("PENDING_ACCEPTANCE"); // Sent to technician, awaiting their approval
            t.setUpdatedAt(LocalDateTime.now());
            return ticketRepository.save(t);
        }
        return null;
    }
    
    /**
     * Generic status transition helper called by start-mission and request-bidding endpoints.
     */
    public Ticket updateTicketStatus(Long id, String newStatus) {
        Optional<Ticket> ticketOpt = ticketRepository.findById(id);
        if (ticketOpt.isPresent()) {
            Ticket t = ticketOpt.get();
            t.setStatus(newStatus);
            t.setUpdatedAt(LocalDateTime.now());
            return ticketRepository.save(t);
        }
        return null;
    }

    /**
     * Explicitly opens a ticket for bidding (used by admin or client).
     */
    public Ticket openForBids(Long id) {
        return updateTicketStatus(id, "OPEN_FOR_BIDS");
    }

    public Boolean deleteTicket(Long id) {
        if (ticketRepository.existsById(id)) {
            ticketRepository.deleteById(id);
            return true;
        }
        return false;
    }

    /**
     * Technician starts a mission: ASSIGNED -> IN_PROGRESS
     */
    public Ticket startTicket(Long id) {
        return updateTicketStatus(id, "IN_PROGRESS");
    }

    /**
     * Technician explicitly accepts a directly assigned ticket.
     * Transitions from PENDING_ACCEPTANCE to ASSIGNED.
     */
    @Autowired
    private com.assistance.api.users.repository.UserRepository userRepository;

    public Ticket acceptDirectTicket(Long id) {
        Optional<Ticket> ticketOpt = ticketRepository.findById(id);
        if (ticketOpt.isPresent()) {
            Ticket t = ticketOpt.get();
            t.setStatus("ASSIGNED");
            t.setUpdatedAt(LocalDateTime.now());
            
            // Mark the technician as unavailable since they just accepted a job
            if (t.getAssignedTechnicianId() != null) {
                userRepository.findById(t.getAssignedTechnicianId()).ifPresent(user -> {
                    user.setIsAvailable(false);
                    userRepository.save(user);
                });
            }
            return ticketRepository.save(t);
        }
        return null;
    }

    /**
     * Technician explicitly declines a directly assigned ticket.
     * Transitions from PENDING_ACCEPTANCE back to OPEN and unassigns the technician.
     */
    public Ticket declineDirectTicket(Long id) {
        Optional<Ticket> ticketOpt = ticketRepository.findById(id);
        if (ticketOpt.isPresent()) {
            Ticket t = ticketOpt.get();
            t.setStatus("OPEN");
            t.setAssignedTechnicianId(null);
            t.setUpdatedAt(LocalDateTime.now());
            return ticketRepository.save(t);
        }
        return null;
    }
}
