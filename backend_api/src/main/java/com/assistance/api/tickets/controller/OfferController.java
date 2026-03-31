package com.assistance.api.tickets.controller;

import com.assistance.api.tickets.entity.TicketOffer;
import com.assistance.api.tickets.service.TicketOfferService;
import com.assistance.api.users.entity.User;
import com.assistance.api.users.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/api/tickets/offers")
@CrossOrigin(origins = "*", maxAge = 3600)
public class OfferController {

    @Autowired
    private TicketOfferService offerService;

    @Autowired
    private UserRepository userRepository;

    /**
     * Enriches an offer with the technician's name for display on the client side.
     */
    private Map<String, Object> enrichOffer(TicketOffer offer) {
        Map<String, Object> enriched = new HashMap<>();
        enriched.put("id", offer.getId());
        enriched.put("ticketId", offer.getTicketId());
        enriched.put("technicianId", offer.getTechnicianId());
        enriched.put("price", offer.getPrice());
        enriched.put("message", offer.getMessage());
        enriched.put("status", offer.getStatus());
        enriched.put("createdAt", offer.getCreatedAt() != null ? offer.getCreatedAt().toString() : null);
        
        // Add technician full name so the Flutter UI can display it
        Optional<User> tech = userRepository.findById(offer.getTechnicianId());
        enriched.put("technicianName", tech.map(User::getFullName).orElse("Technicien"));
        enriched.put("technicianRating", tech.map(User::getAverageRating).orElse(0.0));
        
        return enriched;
    }

    // Client fetching all offers for their ticket
    @GetMapping("/ticket/{ticketId}")
    public ResponseEntity<List<Map<String, Object>>> getOffersForTicket(@PathVariable Long ticketId) {
        List<TicketOffer> offers = offerService.getOffersForTicket(ticketId);
        List<Map<String, Object>> enriched = offers.stream()
                .map(this::enrichOffer)
                .collect(Collectors.toList());
        return new ResponseEntity<>(enriched, HttpStatus.OK);
    }

    // Technician fetching all their submitted offers
    @GetMapping("/technician/{technicianId}")
    public ResponseEntity<List<Map<String, Object>>> getOffersByTechnician(@PathVariable Long technicianId) {
        List<TicketOffer> offers = offerService.getOffersByTechnician(technicianId);
        List<Map<String, Object>> enriched = offers.stream()
                .map(this::enrichOffer)
                .collect(Collectors.toList());
        return new ResponseEntity<>(enriched, HttpStatus.OK);
    }

    // Technician submits an offer
    @PostMapping
    public ResponseEntity<?> createOffer(@RequestBody TicketOffer offer) {
        try {
            TicketOffer createdOffer = offerService.createOffer(offer);
            return new ResponseEntity<>(enrichOffer(createdOffer), HttpStatus.CREATED);
        } catch (Exception e) {
            return new ResponseEntity<>(e.getMessage(), HttpStatus.BAD_REQUEST);
        }
    }

    // Client accepts an offer
    @PutMapping("/{id}/accept")
    public ResponseEntity<?> acceptOffer(@PathVariable Long id) {
        try {
            TicketOffer acceptedOffer = offerService.acceptOffer(id);
            return new ResponseEntity<>(enrichOffer(acceptedOffer), HttpStatus.OK);
        } catch (Exception e) {
            return new ResponseEntity<>(e.getMessage(), HttpStatus.BAD_REQUEST);
        }
    }

    // Client manually rejects an offer
    @PutMapping("/{id}/reject")
    public ResponseEntity<?> rejectOffer(@PathVariable Long id) {
        try {
            offerService.rejectOffer(id);
            return new ResponseEntity<>(HttpStatus.OK);
        } catch (Exception e) {
            return new ResponseEntity<>(e.getMessage(), HttpStatus.BAD_REQUEST);
        }
    }
}
