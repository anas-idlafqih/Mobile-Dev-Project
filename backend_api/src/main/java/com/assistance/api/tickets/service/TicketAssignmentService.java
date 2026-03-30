package com.assistance.api.tickets.service;

import com.assistance.api.tickets.entity.TicketAssignment;
import com.assistance.api.tickets.repository.TicketAssignmentRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Service
public class TicketAssignmentService {
    
    @Autowired
    private TicketAssignmentRepository ticketAssignmentRepository;
    
    public TicketAssignment createAssignment(TicketAssignment assignment) {
        assignment.setAssignedAt(LocalDateTime.now());
        assignment.setCreatedAt(LocalDateTime.now());
        assignment.setUpdatedAt(LocalDateTime.now());
        if (assignment.getStatus() == null) assignment.setStatus("ASSIGNED");
        return ticketAssignmentRepository.save(assignment);
    }
    
    public List<TicketAssignment> getAllAssignments() {
        return ticketAssignmentRepository.findAll();
    }
    
    public Optional<TicketAssignment> getAssignmentById(Long id) {
        return ticketAssignmentRepository.findById(id);
    }
    
    public List<TicketAssignment> getAssignmentsByTicketId(Long ticketId) {
        return ticketAssignmentRepository.findByTicketId(ticketId);
    }
    
    public List<TicketAssignment> getAssignmentsByTechnicianId(Long technicianId) {
        return ticketAssignmentRepository.findByTechnicianId(technicianId);
    }
    
    public List<TicketAssignment> getActiveAssignmentsForTechnician(Long technicianId) {
        return ticketAssignmentRepository.findByTechnicianIdAndStatus(technicianId, "ASSIGNED");
    }
    
    public TicketAssignment markAsCompleted(Long id) {
        Optional<TicketAssignment> assignment = ticketAssignmentRepository.findById(id);
        if (assignment.isPresent()) {
            TicketAssignment ta = assignment.get();
            ta.setStatus("COMPLETED");
            ta.setCompletedAt(LocalDateTime.now());
            ta.setUpdatedAt(LocalDateTime.now());
            return ticketAssignmentRepository.save(ta);
        }
        return null;
    }
    
    public TicketAssignment updateAssignment(Long id, TicketAssignment assignmentDetails) {
        Optional<TicketAssignment> existingAssignment = ticketAssignmentRepository.findById(id);
        if (existingAssignment.isPresent()) {
            TicketAssignment assignment = existingAssignment.get();
            if (assignmentDetails.getStatus() != null) assignment.setStatus(assignmentDetails.getStatus());
            if (assignmentDetails.getNotes() != null) assignment.setNotes(assignmentDetails.getNotes());
            assignment.setUpdatedAt(LocalDateTime.now());
            return ticketAssignmentRepository.save(assignment);
        }
        return null;
    }
    
    public Boolean deleteAssignment(Long id) {
        if (ticketAssignmentRepository.existsById(id)) {
            ticketAssignmentRepository.deleteById(id);
            return true;
        }
        return false;
    }
}
