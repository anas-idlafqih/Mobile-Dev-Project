package com.assistance.api.tickets.service;

import com.assistance.api.tickets.entity.TicketComment;
import com.assistance.api.tickets.repository.TicketCommentRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Service
public class TicketCommentService {
    
    @Autowired
    private TicketCommentRepository ticketCommentRepository;
    
    public TicketComment addComment(TicketComment comment) {
        comment.setCreatedAt(LocalDateTime.now());
        comment.setUpdatedAt(LocalDateTime.now());
        if (comment.getIsInternal() == null) comment.setIsInternal(false);
        return ticketCommentRepository.save(comment);
    }
    
    public List<TicketComment> getAllComments() {
        return ticketCommentRepository.findAll();
    }
    
    public Optional<TicketComment> getCommentById(Long id) {
        return ticketCommentRepository.findById(id);
    }
    
    public List<TicketComment> getCommentsByTicketId(Long ticketId) {
        return ticketCommentRepository.findByTicketId(ticketId);
    }
    
    public List<TicketComment> getPublicCommentsByTicketId(Long ticketId) {
        return ticketCommentRepository.findByTicketIdAndIsInternal(ticketId, false);
    }
    
    public List<TicketComment> getInternalCommentsByTicketId(Long ticketId) {
        return ticketCommentRepository.findByTicketIdAndIsInternal(ticketId, true);
    }
    
    public List<TicketComment> getCommentsByUserId(Long userId) {
        return ticketCommentRepository.findByUserId(userId);
    }
    
    public TicketComment updateComment(Long id, TicketComment commentDetails) {
        Optional<TicketComment> existingComment = ticketCommentRepository.findById(id);
        if (existingComment.isPresent()) {
            TicketComment comment = existingComment.get();
            if (commentDetails.getComment() != null) comment.setComment(commentDetails.getComment());
            if (commentDetails.getAttachmentUrl() != null) comment.setAttachmentUrl(commentDetails.getAttachmentUrl());
            if (commentDetails.getIsInternal() != null) comment.setIsInternal(commentDetails.getIsInternal());
            comment.setUpdatedAt(LocalDateTime.now());
            return ticketCommentRepository.save(comment);
        }
        return null;
    }
    
    public Boolean deleteComment(Long id) {
        if (ticketCommentRepository.existsById(id)) {
            ticketCommentRepository.deleteById(id);
            return true;
        }
        return false;
    }
}
