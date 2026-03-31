package com.assistance.api.ratings.service;

import com.assistance.api.users.entity.User;
import com.assistance.api.users.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import java.util.HashMap;
import java.util.Map;
import java.util.Optional;

@Service
public class RatingService {
    
    @Autowired
    private UserRepository userRepository;
    
    private Map<String, Double> ratings = new HashMap<>();
    
    public Map<String, Object> clientRatesProvider(Long clientId, Long providerId, Double rating, String comment) {
        String ratingKey = "client_" + clientId + "_provider_" + providerId;
        ratings.put(ratingKey, rating);
        
        Optional<User> provider = userRepository.findById(providerId);
        if (provider.isPresent()) {
            User p = provider.get();
            Double currentRating = p.getAverageRating() != null ? p.getAverageRating() : 0.0;
            Integer totalReviews = p.getTotalReviews() != null ? p.getTotalReviews() : 0;
            Double newAverage = (currentRating * totalReviews + rating) / (totalReviews + 1);
            p.setAverageRating(newAverage);
            p.setTotalReviews(totalReviews + 1);
            userRepository.save(p);
            
            Map<String, Object> result = new HashMap<>();
            result.put("success", true);
            result.put("providerId", providerId);
            result.put("rating", rating);
            result.put("newAverageRating", newAverage);
            result.put("totalReviews", totalReviews + 1);
            return result;
        }
        
        Map<String, Object> error = new HashMap<>();
        error.put("success", false);
        error.put("message", "Provider not found");
        return error;
    }
    
    public Map<String, Object> providerRatesClient(Long providerId, Long clientId, Double rating, String comment) {
        String ratingKey = "provider_" + providerId + "_client_" + clientId;
        ratings.put(ratingKey, rating);
        
        Optional<User> client = userRepository.findById(clientId);
        if (client.isPresent()) {
            User c = client.get();
            Double currentRating = c.getAverageRating() != null ? c.getAverageRating() : 0.0;
            Integer totalReviews = c.getTotalReviews() != null ? c.getTotalReviews() : 0;
            Double newAverage = (currentRating * totalReviews + rating) / (totalReviews + 1);
            c.setAverageRating(newAverage);
            c.setTotalReviews(totalReviews + 1);
            userRepository.save(c);
            
            Map<String, Object> result = new HashMap<>();
            result.put("success", true);
            result.put("clientId", clientId);
            result.put("rating", rating);
            result.put("newAverageRating", newAverage);
            result.put("totalReviews", totalReviews + 1);
            return result;
        }
        
        Map<String, Object> error = new HashMap<>();
        error.put("success", false);
        error.put("message", "Client not found");
        return error;
    }
    
    public Double getProviderRating(Long providerId) {
        Optional<User> provider = userRepository.findById(providerId);
        if (provider.isPresent()) {
            return provider.get().getAverageRating();
        }
        return 0.0;
    }
    
    public Integer getProviderReviewCount(Long providerId) {
        Optional<User> provider = userRepository.findById(providerId);
        if (provider.isPresent()) {
            return provider.get().getTotalReviews();
        }
        return 0;
    }
    
    public Double getClientRating(Long clientId) {
        Optional<User> client = userRepository.findById(clientId);
        if (client.isPresent()) {
            return client.get().getAverageRating();
        }
        return 0.0;
    }
    
    public Double getRating(Long fromUserId, Long toUserId) {
        String ratingKey = "user_" + fromUserId + "_to_" + toUserId;
        return ratings.getOrDefault(ratingKey, 0.0);
    }
}
