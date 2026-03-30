package com.assistance.api.knowledgebase.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import java.time.LocalDateTime;

@Data
@Entity
@Table(name = "knowledge_base")
@NoArgsConstructor
@AllArgsConstructor
public class KnowledgeBase {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(nullable = false)
    private String title;
    
    @Column(columnDefinition = "LONGTEXT", nullable = false)
    private String content;
    
    @Column(nullable = false)
    private String category;
    
    @Column
    private String subcategory;
    
    @Column
    private String keywords;
    
    @Column
    private Long createdByUserId;
    
    @Column
    private Long lastModifiedByUserId;
    
    @Column
    private Boolean isPublished = false;
    
    @Column(columnDefinition = "INT DEFAULT 0")
    private Integer viewCount = 0;
    
    @Column(columnDefinition = "INT DEFAULT 0")
    private Integer helpfulCount = 0;
    
    @Column(columnDefinition = "TIMESTAMP DEFAULT CURRENT_TIMESTAMP")
    private LocalDateTime createdAt;
    
    @Column(columnDefinition = "TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP")
    private LocalDateTime updatedAt;
}
