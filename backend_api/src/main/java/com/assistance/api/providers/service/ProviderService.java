package com.assistance.api.providers.service;

import com.assistance.api.users.entity.User;
import com.assistance.api.users.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
public class ProviderService {
    
    @Autowired
    private UserRepository userRepository;
    
    public User createProvider(User provider) {
        provider.setRole("TECHNICIAN");
        provider.setIsActive(true);
        return userRepository.save(provider);
    }
    
    public List<User> getAllProviders() {
        return userRepository.findByRole("TECHNICIAN");
    }
    
    public Optional<User> getProviderById(Long id) {
        Optional<User> user = userRepository.findById(id);
        if (user.isPresent() && "TECHNICIAN".equals(user.get().getRole())) {
            return user;
        }
        return Optional.empty();
    }
    
    public List<User> getAvailableProviders() {
        return userRepository.findByRole("TECHNICIAN").stream()
                .filter(User::getIsAvailable)
                .collect(Collectors.toList());
    }
    
    public List<User> getProvidersBySpecialization(String specialization) {
        return userRepository.findByRole("TECHNICIAN").stream()
                .filter(p -> specialization.equalsIgnoreCase(p.getSpecialization()))
                .collect(Collectors.toList());
    }
    
    public List<User> getProvidersByExperience(Integer minYears) {
        return userRepository.findByRole("TECHNICIAN").stream()
                .filter(p -> p.getYearsOfExperience() >= minYears)
                .collect(Collectors.toList());
    }
    
    public List<User> getTopRatedProviders(Integer limit) {
        return userRepository.findByRole("TECHNICIAN").stream()
                .sorted((p1, p2) -> p2.getAverageRating().compareTo(p1.getAverageRating()))
                .limit(limit)
                .collect(Collectors.toList());
    }
    
    public List<User> getProvidersByLocation(String city) {
        return userRepository.findByRole("TECHNICIAN").stream()
                .filter(p -> city.equalsIgnoreCase(p.getCity()))
                .collect(Collectors.toList());
    }
    
    public User updateProviderAvailability(Long id, Boolean isAvailable) {
        Optional<User> provider = getProviderById(id);
        if (provider.isPresent()) {
            User p = provider.get();
            p.setIsAvailable(isAvailable);
            return userRepository.save(p);
        }
        return null;
    }
    
    public User updateProviderRate(Long id, Integer newRate) {
        Optional<User> provider = getProviderById(id);
        if (provider.isPresent()) {
            User p = provider.get();
            p.setHourlyRate(java.math.BigDecimal.valueOf(newRate));
            return userRepository.save(p);
        }
        return null;
    }
    
    public User updateProviderRating(Long id, Double newRating) {
        Optional<User> provider = getProviderById(id);
        if (provider.isPresent()) {
            User p = provider.get();
            p.setAverageRating(newRating);
            return userRepository.save(p);
        }
        return null;
    }
    
    public List<User> searchProviders(String specialization, Boolean isAvailable, String city) {
        List<User> providers = userRepository.findByRole("TECHNICIAN");
        
        if (specialization != null) {
            providers = providers.stream()
                    .filter(p -> specialization.equalsIgnoreCase(p.getSpecialization()))
                    .collect(Collectors.toList());
        }
        
        if (isAvailable != null) {
            providers = providers.stream()
                    .filter(p -> p.getIsAvailable().equals(isAvailable))
                    .collect(Collectors.toList());
        }
        
        if (city != null) {
            providers = providers.stream()
                    .filter(p -> city.equalsIgnoreCase(p.getCity()))
                    .collect(Collectors.toList());
        }
        
        return providers;
    }
    
    public Boolean deactivateProvider(Long id) {
        Optional<User> provider = getProviderById(id);
        if (provider.isPresent()) {
            User p = provider.get();
            p.setIsActive(false);
            userRepository.save(p);
            return true;
        }
        return false;
    }
}
