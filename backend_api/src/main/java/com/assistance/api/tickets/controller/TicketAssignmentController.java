package com.assistance.api.tickets.controller;

import com.assistance.api.tickets.entity.TicketAssignment;
import com.assistance.api.tickets.service.TicketAssignmentService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.List;
import java.util.Optional;

@RestController
@RequestMapping("/api/ticket-assignments")
@CrossOrigin(origins = "*", maxAge = 3600)
public class TicketAssignmentController {
    
    @Autowired
    private TicketAssignmentService ticketAssignmentService;
    
    @PostMapping
    public ResponseEntity<TicketAssignment> createAssignment(@RequestBody TicketAssignment assignment) {
        TicketAssignment createdAssignment = ticketAssignmentService.createAssignment(assignment);
        return new ResponseEntity<>(createdAssignment, HttpStatus.CREATED);
    }
    
    @GetMapping
    public ResponseEntity<List<TicketAssignment>> getAllAssignments() {
        List<TicketAssignment> assignments = ticketAssignmentService.getAllAssignments();
        return new ResponseEntity<>(assignments, HttpStatus.OK);
    }
    
    @GetMapping("/{id}")
    public ResponseEntity<TicketAssignment> getAssignmentById(@PathVariable Long id) {
        Optional<TicketAssignment> assignment = ticketAssignmentService.getAssignmentById(id);
        return assignment.map(value -> new ResponseEntity<>(value, HttpStatus.OK))
                .orElseGet(() -> new ResponseEntity<>(HttpStatus.NOT_FOUND));
    }
    
    @GetMapping("/ticket/{ticketId}")
    public ResponseEntity<List<TicketAssignment>> getAssignmentsByTicketId(@PathVariable Long ticketId) {
        List<TicketAssignment> assignments = ticketAssignmentService.getAssignmentsByTicketId(ticketId);
        return new ResponseEntity<>(assignments, HttpStatus.OK);
    }
    
    @GetMapping("/technician/{technicianId}")
    public ResponseEntity<List<TicketAssignment>> getAssignmentsByTechnicianId(@PathVariable Long technicianId) {
        List<TicketAssignment> assignments = ticketAssignmentService.getAssignmentsByTechnicianId(technicianId);
        return new ResponseEntity<>(assignments, HttpStatus.OK);
    }
    
    @GetMapping("/technician/{technicianId}/active")
    public ResponseEntity<List<TicketAssignment>> getActiveAssignmentsForTechnician(@PathVariable Long technicianId) {
        List<TicketAssignment> assignments = ticketAssignmentService.getActiveAssignmentsForTechnician(technicianId);
        return new ResponseEntity<>(assignments, HttpStatus.OK);
    }
    
    @PutMapping("/{id}")
    public ResponseEntity<TicketAssignment> updateAssignment(@PathVariable Long id, @RequestBody TicketAssignment assignmentDetails) {
        TicketAssignment updatedAssignment = ticketAssignmentService.updateAssignment(id, assignmentDetails);
        if (updatedAssignment != null) {
            return new ResponseEntity<>(updatedAssignment, HttpStatus.OK);
        }
        return new ResponseEntity<>(HttpStatus.NOT_FOUND);
    }
    
    @PutMapping("/{id}/complete")
    public ResponseEntity<TicketAssignment> markAsCompleted(@PathVariable Long id) {
        TicketAssignment completedAssignment = ticketAssignmentService.markAsCompleted(id);
        if (completedAssignment != null) {
            return new ResponseEntity<>(completedAssignment, HttpStatus.OK);
        }
        return new ResponseEntity<>(HttpStatus.NOT_FOUND);
    }
    
    @DeleteMapping("/{id}")
    public ResponseEntity<Boolean> deleteAssignment(@PathVariable Long id) {
        Boolean deleted = ticketAssignmentService.deleteAssignment(id);
        if (deleted) {
            return new ResponseEntity<>(true, HttpStatus.OK);
        }
        return new ResponseEntity<>(false, HttpStatus.NOT_FOUND);
    }
}
