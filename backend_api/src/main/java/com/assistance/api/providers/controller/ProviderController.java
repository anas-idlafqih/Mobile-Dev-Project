package com.assistance.api.providers.controller;

import com.assistance.api.users.entity.User;
import com.assistance.api.providers.service.ProviderService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.List;
import java.util.Optional;

@RestController
@RequestMapping("/api/providers")
@CrossOrigin(origins = "*", maxAge = 3600)
public class ProviderController {
    
    @Autowired
    private ProviderService providerService;
    
    @PostMapping
    public ResponseEntity<User> createProvider(@RequestBody User provider) {
        User createdProvider = providerService.createProvider(provider);
        return new ResponseEntity<>(createdProvider, HttpStatus.CREATED);
    }
    
    @GetMapping
    public ResponseEntity<List<User>> getAllProviders() {
        List<User> providers = providerService.getAllProviders();
        return new ResponseEntity<>(providers, HttpStatus.OK);
    }
    
    @GetMapping("/{id}")
    public ResponseEntity<User> getProviderById(@PathVariable Long id) {
        Optional<User> provider = providerService.getProviderById(id);
        return provider.map(value -> new ResponseEntity<>(value, HttpStatus.OK))
                .orElseGet(() -> new ResponseEntity<>(HttpStatus.NOT_FOUND));
    }
    
    @GetMapping("/available")
    public ResponseEntity<List<User>> getAvailableProviders() {
        List<User> providers = providerService.getAvailableProviders();
        return new ResponseEntity<>(providers, HttpStatus.OK);
    }
    
    @GetMapping("/specialization/{specialization}")
    public ResponseEntity<List<User>> getProvidersBySpecialization(@PathVariable String specialization) {
        List<User> providers = providerService.getProvidersBySpecialization(specialization);
        return new ResponseEntity<>(providers, HttpStatus.OK);
    }
    
    @GetMapping("/experience/{minYears}")
    public ResponseEntity<List<User>> getProvidersByExperience(@PathVariable Integer minYears) {
        List<User> providers = providerService.getProvidersByExperience(minYears);
        return new ResponseEntity<>(providers, HttpStatus.OK);
    }
    
    @GetMapping("/top-rated/{limit}")
    public ResponseEntity<List<User>> getTopRatedProviders(@PathVariable Integer limit) {
        List<User> providers = providerService.getTopRatedProviders(limit);
        return new ResponseEntity<>(providers, HttpStatus.OK);
    }
    
    @GetMapping("/city/{city}")
    public ResponseEntity<List<User>> getProvidersByLocation(@PathVariable String city) {
        List<User> providers = providerService.getProvidersByLocation(city);
        return new ResponseEntity<>(providers, HttpStatus.OK);
    }
    
    @GetMapping("/search")
    public ResponseEntity<List<User>> searchProviders(
            @RequestParam(required = false) String specialization,
            @RequestParam(required = false) Boolean isAvailable,
            @RequestParam(required = false) String city) {
        List<User> providers = providerService.searchProviders(specialization, isAvailable, city);
        return new ResponseEntity<>(providers, HttpStatus.OK);
    }
    
    @PutMapping("/{id}/availability/{isAvailable}")
    public ResponseEntity<User> updateProviderAvailability(@PathVariable Long id, @PathVariable Boolean isAvailable) {
        User updatedProvider = providerService.updateProviderAvailability(id, isAvailable);
        if (updatedProvider != null) {
            return new ResponseEntity<>(updatedProvider, HttpStatus.OK);
        }
        return new ResponseEntity<>(HttpStatus.NOT_FOUND);
    }
    
    @PutMapping("/{id}/rate/{newRate}")
    public ResponseEntity<User> updateProviderRate(@PathVariable Long id, @PathVariable Integer newRate) {
        User updatedProvider = providerService.updateProviderRate(id, newRate);
        if (updatedProvider != null) {
            return new ResponseEntity<>(updatedProvider, HttpStatus.OK);
        }
        return new ResponseEntity<>(HttpStatus.NOT_FOUND);
    }
    
    @DeleteMapping("/{id}")
    public ResponseEntity<Boolean> deactivateProvider(@PathVariable Long id) {
        Boolean deleted = providerService.deactivateProvider(id);
        if (deleted) {
            return new ResponseEntity<>(true, HttpStatus.OK);
        }
        return new ResponseEntity<>(false, HttpStatus.NOT_FOUND);
    }
}
