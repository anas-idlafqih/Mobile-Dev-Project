package com.assistance.api.tickets.controller;

import com.assistance.api.tickets.entity.Ticket;
import com.assistance.api.tickets.service.TicketService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.List;
import java.util.Map;
import java.util.Optional;

@RestController
@RequestMapping("/api/tickets")
@CrossOrigin(origins = "*", maxAge = 3600)
public class TicketController {
    
    @Autowired
    private TicketService ticketService;
    
    @PostMapping
    public ResponseEntity<Ticket> createTicket(@RequestBody Ticket ticket) {
        Ticket createdTicket = ticketService.createTicket(ticket);
        return new ResponseEntity<>(createdTicket, HttpStatus.CREATED);
    }
    
    @GetMapping
    public ResponseEntity<List<Ticket>> getAllTickets() {
        List<Ticket> tickets = ticketService.getAllTickets();
        return new ResponseEntity<>(tickets, HttpStatus.OK);
    }
    
    @GetMapping("/{id}")
    public ResponseEntity<Ticket> getTicketById(@PathVariable Long id) {
        Optional<Ticket> ticket = ticketService.getTicketById(id);
        return ticket.map(value -> new ResponseEntity<>(value, HttpStatus.OK))
                .orElseGet(() -> new ResponseEntity<>(HttpStatus.NOT_FOUND));
    }
    
    @GetMapping("/number/{ticketNumber}")
    public ResponseEntity<Ticket> getTicketByNumber(@PathVariable String ticketNumber) {
        Optional<Ticket> ticket = ticketService.getTicketByNumber(ticketNumber);
        return ticket.map(value -> new ResponseEntity<>(value, HttpStatus.OK))
                .orElseGet(() -> new ResponseEntity<>(HttpStatus.NOT_FOUND));
    }
    
    @GetMapping("/client/{clientId}")
    public ResponseEntity<List<Ticket>> getTicketsByClientId(@PathVariable Long clientId) {
        List<Ticket> tickets = ticketService.getTicketsByClientId(clientId);
        return new ResponseEntity<>(tickets, HttpStatus.OK);
    }
    
    @GetMapping("/technician/{technicianId}")
    public ResponseEntity<List<Ticket>> getTicketsByTechnicianId(@PathVariable Long technicianId) {
        List<Ticket> tickets = ticketService.getTicketsByTechnicianId(technicianId);
        return new ResponseEntity<>(tickets, HttpStatus.OK);
    }
    
    @GetMapping("/status/{status}")
    public ResponseEntity<List<Ticket>> getTicketsByStatus(@PathVariable String status) {
        List<Ticket> tickets = ticketService.getTicketsByStatus(status);
        return new ResponseEntity<>(tickets, HttpStatus.OK);
    }
    
    @GetMapping("/priority/{priority}")
    public ResponseEntity<List<Ticket>> getTicketsByPriority(@PathVariable String priority) {
        List<Ticket> tickets = ticketService.getTicketsByPriority(priority);
        return new ResponseEntity<>(tickets, HttpStatus.OK);
    }
    
    @GetMapping("/category/{category}")
    public ResponseEntity<List<Ticket>> getTicketsByCategory(@PathVariable String category) {
        List<Ticket> tickets = ticketService.getTicketsByCategory(category);
        return new ResponseEntity<>(tickets, HttpStatus.OK);
    }
    
    @PutMapping("/{id}")
    public ResponseEntity<Ticket> updateTicket(@PathVariable Long id, @RequestBody Ticket ticketDetails) {
        Ticket updatedTicket = ticketService.updateTicket(id, ticketDetails);
        if (updatedTicket != null) {
            return new ResponseEntity<>(updatedTicket, HttpStatus.OK);
        }
        return new ResponseEntity<>(HttpStatus.NOT_FOUND);
    }
    
    @PutMapping("/{id}/resolve")
    public ResponseEntity<Ticket> resolveTicket(@PathVariable Long id, @RequestBody Map<String, String> request) {
        String resolution = request.get("resolution");
        Ticket resolvedTicket = ticketService.resolveTicket(id, resolution);
        if (resolvedTicket != null) {
            return new ResponseEntity<>(resolvedTicket, HttpStatus.OK);
        }
        return new ResponseEntity<>(HttpStatus.NOT_FOUND);
    }
    
    @PutMapping("/{id}/start-mission")
    public ResponseEntity<Ticket> startMission(@PathVariable Long id) {
        Ticket ticket = ticketService.updateTicketStatus(id, "IN_PROGRESS");
        if (ticket != null) {
            return new ResponseEntity<>(ticket, HttpStatus.OK);
        }
        return new ResponseEntity<>(HttpStatus.NOT_FOUND);
    }

    @PutMapping("/{id}/request-bidding")
    public ResponseEntity<Ticket> requestBidding(@PathVariable Long id, @RequestParam String requestMode) {
        if ("BIDDING".equals(requestMode)) {
            Ticket ticket = ticketService.updateTicketStatus(id, "OPEN_FOR_BIDS");
            if (ticket != null) {
                return new ResponseEntity<>(ticket, HttpStatus.OK);
            }
        }
        return new ResponseEntity<>(HttpStatus.NOT_FOUND);
    }
    
    @PutMapping("/{id}/close")
    public ResponseEntity<Ticket> closeTicket(@PathVariable Long id) {
        Ticket closedTicket = ticketService.closeTicket(id);
        if (closedTicket != null) {
            return new ResponseEntity<>(closedTicket, HttpStatus.OK);
        }
        return new ResponseEntity<>(HttpStatus.NOT_FOUND);
    }
    
    @PutMapping("/{id}/assign/{technicianId}")
    public ResponseEntity<Ticket> assignTicketToTechnician(@PathVariable Long id, @PathVariable Long technicianId) {
        Ticket assignedTicket = ticketService.assignTicketToTechnician(id, technicianId);
        if (assignedTicket != null) {
            return new ResponseEntity<>(assignedTicket, HttpStatus.OK);
        }
        return new ResponseEntity<>(HttpStatus.NOT_FOUND);
    }
    
    @PutMapping("/{id}/accept-direct")
    public ResponseEntity<Ticket> acceptDirectTicket(@PathVariable Long id) {
        Ticket ticket = ticketService.acceptDirectTicket(id);
        if (ticket != null) {
            return new ResponseEntity<>(ticket, HttpStatus.OK);
        }
        return new ResponseEntity<>(HttpStatus.NOT_FOUND);
    }
    
    @PutMapping("/{id}/decline-direct")
    public ResponseEntity<Ticket> declineDirectTicket(@PathVariable Long id) {
        Ticket ticket = ticketService.declineDirectTicket(id);
        if (ticket != null) {
            return new ResponseEntity<>(ticket, HttpStatus.OK);
        }
        return new ResponseEntity<>(HttpStatus.NOT_FOUND);
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Boolean> deleteTicket(@PathVariable Long id) {
        Boolean deleted = ticketService.deleteTicket(id);
        if (deleted) {
            return new ResponseEntity<>(true, HttpStatus.OK);
        }
        return new ResponseEntity<>(false, HttpStatus.NOT_FOUND);
    }
}
