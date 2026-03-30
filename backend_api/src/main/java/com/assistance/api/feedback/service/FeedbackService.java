package com.assistance.api.feedback.service;

import com.assistance.api.feedback.entity.Feedback;
import com.assistance.api.feedback.repository.FeedbackRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Service
public class FeedbackService {
    
    @Autowired
    private FeedbackRepository feedbackRepository;
    
    public Feedback createFeedback(Feedback feedback) {
        feedback.setCreatedAt(LocalDateTime.now());
        feedback.setUpdatedAt(LocalDateTime.now());
        if (feedback.getStatus() == null) {
            feedback.setStatus("OPEN");
        }
        return feedbackRepository.save(feedback);
    }
    
    
    public List<Feedback> getAllFeedback() {
        return feedbackRepository.findAll();
    }
    
    
    public Optional<Feedback> getFeedbackById(Long id) {
        return feedbackRepository.findById(id);
    }
    
    public List<Feedback> getFeedbackByUserId(Long userId) {
        return feedbackRepository.findByUserId(userId);
    }
    
    public List<Feedback> getFeedbackByStatus(String status) {
        return feedbackRepository.findByStatus(status);
    }
    
    
    public List<Feedback> getFeedbackByCategory(String category) {
        return feedbackRepository.findByCategory(category);
    }
    
    public Feedback updateFeedback(Long id, Feedback feedbackDetails) {
        Optional<Feedback> existingFeedback = feedbackRepository.findById(id);
        if (existingFeedback.isPresent()) {
            Feedback feedback = existingFeedback.get();
            if (feedbackDetails.getTitle() != null) feedback.setTitle(feedbackDetails.getTitle());
            if (feedbackDetails.getDescription() != null) feedback.setDescription(feedbackDetails.getDescription());
            if (feedbackDetails.getCategory() != null) feedback.setCategory(feedbackDetails.getCategory());
            if (feedbackDetails.getStatus() != null) feedback.setStatus(feedbackDetails.getStatus());
            if (feedbackDetails.getRating() != null) feedback.setRating(feedbackDetails.getRating());
            feedback.setUpdatedAt(LocalDateTime.now());
            return feedbackRepository.save(feedback);
        }
        return null;
    }
    

    public Boolean deleteFeedback(Long id) {
        if (feedbackRepository.existsById(id)) {
            feedbackRepository.deleteById(id);
            return true;
        }
        return false;
    }
    
    public Feedback updateFeedbackStatus(Long id, String status) {
        Optional<Feedback> feedback = feedbackRepository.findById(id);
        if (feedback.isPresent()) {
            Feedback f = feedback.get();
            f.setStatus(status);
            f.setUpdatedAt(LocalDateTime.now());
            return feedbackRepository.save(f);
        }
        return null;
    }
}
