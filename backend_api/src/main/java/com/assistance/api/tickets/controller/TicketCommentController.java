package com.assistance.api.tickets.controller;

import com.assistance.api.tickets.entity.TicketComment;
import com.assistance.api.tickets.service.TicketCommentService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.List;
import java.util.Optional;

@RestController
@RequestMapping("/api/ticket-comments")
@CrossOrigin(origins = "*", maxAge = 3600)
public class TicketCommentController {
    
    @Autowired
    private TicketCommentService ticketCommentService;
    
    @PostMapping
    public ResponseEntity<TicketComment> addComment(@RequestBody TicketComment comment) {
        TicketComment addedComment = ticketCommentService.addComment(comment);
        return new ResponseEntity<>(addedComment, HttpStatus.CREATED);
    }
    
    @GetMapping
    public ResponseEntity<List<TicketComment>> getAllComments() {
        List<TicketComment> comments = ticketCommentService.getAllComments();
        return new ResponseEntity<>(comments, HttpStatus.OK);
    }
    
    @GetMapping("/{id}")
    public ResponseEntity<TicketComment> getCommentById(@PathVariable Long id) {
        Optional<TicketComment> comment = ticketCommentService.getCommentById(id);
        return comment.map(value -> new ResponseEntity<>(value, HttpStatus.OK))
                .orElseGet(() -> new ResponseEntity<>(HttpStatus.NOT_FOUND));
    }
    
    @GetMapping("/ticket/{ticketId}")
    public ResponseEntity<List<TicketComment>> getCommentsByTicketId(@PathVariable Long ticketId) {
        List<TicketComment> comments = ticketCommentService.getCommentsByTicketId(ticketId);
        return new ResponseEntity<>(comments, HttpStatus.OK);
    }
    
    @GetMapping("/ticket/{ticketId}/public")
    public ResponseEntity<List<TicketComment>> getPublicCommentsByTicketId(@PathVariable Long ticketId) {
        List<TicketComment> comments = ticketCommentService.getPublicCommentsByTicketId(ticketId);
        return new ResponseEntity<>(comments, HttpStatus.OK);
    }
    
    @GetMapping("/ticket/{ticketId}/internal")
    public ResponseEntity<List<TicketComment>> getInternalCommentsByTicketId(@PathVariable Long ticketId) {
        List<TicketComment> comments = ticketCommentService.getInternalCommentsByTicketId(ticketId);
        return new ResponseEntity<>(comments, HttpStatus.OK);
    }
    
    @GetMapping("/user/{userId}")
    public ResponseEntity<List<TicketComment>> getCommentsByUserId(@PathVariable Long userId) {
        List<TicketComment> comments = ticketCommentService.getCommentsByUserId(userId);
        return new ResponseEntity<>(comments, HttpStatus.OK);
    }
    
    @PutMapping("/{id}")
    public ResponseEntity<TicketComment> updateComment(@PathVariable Long id, @RequestBody TicketComment commentDetails) {
        TicketComment updatedComment = ticketCommentService.updateComment(id, commentDetails);
        if (updatedComment != null) {
            return new ResponseEntity<>(updatedComment, HttpStatus.OK);
        }
        return new ResponseEntity<>(HttpStatus.NOT_FOUND);
    }
    
    @DeleteMapping("/{id}")
    public ResponseEntity<Boolean> deleteComment(@PathVariable Long id) {
        Boolean deleted = ticketCommentService.deleteComment(id);
        if (deleted) {
            return new ResponseEntity<>(true, HttpStatus.OK);
        }
        return new ResponseEntity<>(false, HttpStatus.NOT_FOUND);
    }
}
