package com.assistance.api.tickets.service;

import com.assistance.api.tickets.entity.Ticket;
import com.assistance.api.tickets.entity.TicketOffer;
import com.assistance.api.tickets.repository.TicketOfferRepository;
import com.assistance.api.tickets.repository.TicketRepository;
import com.assistance.api.users.entity.User;
import com.assistance.api.users.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Service
public class TicketOfferService {

    @Autowired
    private TicketOfferRepository offerRepository;

    @Autowired
    private TicketRepository ticketRepository;

    @Autowired
    private UserRepository userRepository;

    public List<TicketOffer> getOffersForTicket(Long ticketId) {
        return offerRepository.findByTicketId(ticketId);
    }

    public List<TicketOffer> getOffersByTechnician(Long technicianId) {
        return offerRepository.findByTechnicianId(technicianId);
    }

    public TicketOffer createOffer(TicketOffer offer) {
        // Validation: Ensure the ticket is in OPEN or OPEN_FOR_BIDS status
        Optional<Ticket> ticketOpt = ticketRepository.findById(offer.getTicketId());
        if (ticketOpt.isEmpty()) {
            throw new RuntimeException("Ticket not found");
        }
        Ticket ticket = ticketOpt.get();
        if (!ticket.getStatus().equals("OPEN") && !ticket.getStatus().equals("OPEN_FOR_BIDS")) {
            throw new RuntimeException("Ticket is no longer accepting offers. Current status: " + ticket.getStatus());
        }

        // Validation: Technicien hasn't already submitted an offer for this ticket
        if (offerRepository.existsByTicketIdAndTechnicianId(offer.getTicketId(), offer.getTechnicianId())) {
            throw new RuntimeException("You have already submitted an offer for this ticket");
        }

        offer.setStatus("PENDING");
        return offerRepository.save(offer);
    }

    @Transactional
    public TicketOffer acceptOffer(Long offerId) {
        Optional<TicketOffer> offerOpt = offerRepository.findById(offerId);
        if (offerOpt.isEmpty()) {
            throw new RuntimeException("Offer not found");
        }
        
        TicketOffer acceptedOffer = offerOpt.get();
        Long ticketId = acceptedOffer.getTicketId();
        
        // Ensure ticket exists and is not already assigned
        Optional<Ticket> ticketOpt = ticketRepository.findById(ticketId);
        if (ticketOpt.isEmpty()) {
            throw new RuntimeException("Associated ticket not found");
        }
        Ticket ticket = ticketOpt.get();
        if (!ticket.getStatus().equals("OPEN_FOR_BIDS") && !ticket.getStatus().equals("OPEN")) {
            throw new RuntimeException("Ticket is no longer available to accept offers");
        }

        // Mark the selected offer as ACCEPTED
        acceptedOffer.setStatus("ACCEPTED");
        acceptedOffer.setUpdatedAt(LocalDateTime.now());
        offerRepository.save(acceptedOffer);

        // Mark ALL OTHER offers for this ticket as REJECTED
        List<TicketOffer> allOffers = offerRepository.findByTicketId(ticketId);
        for (TicketOffer o : allOffers) {
            if (!o.getId().equals(offerId) && o.getStatus().equals("PENDING")) {
                o.setStatus("REJECTED");
                o.setUpdatedAt(LocalDateTime.now());
                offerRepository.save(o);
            }
        }

        // Assign the ticket to the winning technician and update ticket status
        ticket.setAssignedTechnicianId(acceptedOffer.getTechnicianId());
        ticket.setFinalPrice(acceptedOffer.getPrice());
        ticket.setStatus("ASSIGNED");
        ticketRepository.save(ticket);

        // Optionally, make the technician unavailable automatically
        Optional<User> techOpt = userRepository.findById(acceptedOffer.getTechnicianId());
        if(techOpt.isPresent()) {
            User tech = techOpt.get();
            tech.setIsAvailable(false); // They are now busy
            userRepository.save(tech);
        }

        return acceptedOffer;
    }
    
    @Transactional
    public void rejectOffer(Long offerId) {
        Optional<TicketOffer> offerOpt = offerRepository.findById(offerId);
        if (offerOpt.isPresent()) {
            TicketOffer offer = offerOpt.get();
            offer.setStatus("REJECTED");
            offer.setUpdatedAt(LocalDateTime.now());
            offerRepository.save(offer);
        }
    }
}
