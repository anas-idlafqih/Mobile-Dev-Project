package com.assistance.api.users.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Entity
@Table(name="users")
@NoArgsConstructor
@AllArgsConstructor
public class User {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(nullable = false, unique = true)
    private String username;
    
    @Column(nullable = false, unique = true)
    private String email;
    
    @Column(nullable = false)
    private String password;
    
    @Column(nullable = false)
    private String fullName;
    
    @Column
    private String phone;
    
    @Column
    private String profilePicture;
    
    @Column(nullable = false)
    private String role = "CLIENT";
    
    @Column
    private String department;
    
    @Column
    private String specialization;
    
    @Column
    private Integer yearsOfExperience;
    
    @Column
    private java.math.BigDecimal hourlyRate;
    
    @Column(columnDefinition = "BOOLEAN DEFAULT TRUE")
    private Boolean isAvailable = true;
    
    @Column
    private String address;
    
    @Column
    private String city;
    
    @Column
    private String postalCode;
    
    @Column
    private String latitude;
    
    @Column
    private String longitude;
    
    @Column
    private Double averageRating = 0.0;
    
    @Column
    private Integer totalReviews = 0;
    
    @Column(columnDefinition = "BOOLEAN DEFAULT TRUE")
    private Boolean isActive = true;
    
    @Column(columnDefinition = "TIMESTAMP DEFAULT CURRENT_TIMESTAMP")
    private java.time.LocalDateTime createdAt;
    
    @Column(columnDefinition = "TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP")
    private java.time.LocalDateTime updatedAt;
}
