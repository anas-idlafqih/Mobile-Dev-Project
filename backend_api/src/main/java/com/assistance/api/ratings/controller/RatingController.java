package com.assistance.api.ratings.controller;

import com.assistance.api.ratings.service.RatingService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/ratings")
@CrossOrigin(origins = "*", maxAge = 3600)
public class RatingController {
    
    @Autowired
    private RatingService ratingService;
    
    @PostMapping("/client/{clientId}/provider/{providerId}")
    public ResponseEntity<Map<String, Object>> clientRatesProvider(
            @PathVariable Long clientId,
            @PathVariable Long providerId,
            @RequestParam Double rating,
            @RequestParam(required = false) String comment) {
        Map<String, Object> result = ratingService.clientRatesProvider(clientId, providerId, rating, comment);
        return new ResponseEntity<>(result, HttpStatus.OK);
    }
    
    @PostMapping("/provider/{providerId}/client/{clientId}")
    public ResponseEntity<Map<String, Object>> providerRatesClient(
            @PathVariable Long providerId,
            @PathVariable Long clientId,
            @RequestParam Double rating,
            @RequestParam(required = false) String comment) {
        Map<String, Object> result = ratingService.providerRatesClient(providerId, clientId, rating, comment);
        return new ResponseEntity<>(result, HttpStatus.OK);
    }
    
    @GetMapping("/provider/{providerId}")
    public ResponseEntity<Map<String, Object>> getProviderRating(@PathVariable Long providerId) {
        Double rating = ratingService.getProviderRating(providerId);
        Integer reviewCount = ratingService.getProviderReviewCount(providerId);
        
        Map<String, Object> response = new HashMap<>();
        response.put("providerId", providerId);
        response.put("averageRating", rating);
        response.put("totalReviews", reviewCount);
        
        return new ResponseEntity<>(response, HttpStatus.OK);
    }
    
    @GetMapping("/client/{clientId}")
    public ResponseEntity<Map<String, Object>> getClientRating(@PathVariable Long clientId) {
        Double rating = ratingService.getClientRating(clientId);
        
        Map<String, Object> response = new HashMap<>();
        response.put("clientId", clientId);
        response.put("averageRating", rating);
        
        return new ResponseEntity<>(response, HttpStatus.OK);
    }
    
    @GetMapping("/from/{fromUserId}/to/{toUserId}")
    public ResponseEntity<Map<String, Object>> getRating(@PathVariable Long fromUserId, @PathVariable Long toUserId) {
        Double rating = ratingService.getRating(fromUserId, toUserId);
        
        Map<String, Object> response = new HashMap<>();
        response.put("fromUserId", fromUserId);
        response.put("toUserId", toUserId);
        response.put("rating", rating);
        
        return new ResponseEntity<>(response, HttpStatus.OK);
    }
}
