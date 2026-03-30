package com.assistance.api.knowledgebase.repository;

import com.assistance.api.knowledgebase.entity.KnowledgeBase;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;

@Repository
public interface KnowledgeBaseRepository extends JpaRepository<KnowledgeBase, Long> {
    List<KnowledgeBase> findByCategory(String category);
    List<KnowledgeBase> findBySubcategory(String subcategory);
    List<KnowledgeBase> findByIsPublished(Boolean isPublished);
    List<KnowledgeBase> findByTitleContainingIgnoreCase(String title);
    List<KnowledgeBase> findByKeywordsContainingIgnoreCase(String keyword);
    List<KnowledgeBase> findByCreatedByUserId(Long userId);
}
