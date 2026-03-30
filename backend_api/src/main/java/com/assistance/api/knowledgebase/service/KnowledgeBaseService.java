package com.assistance.api.knowledgebase.service;

import com.assistance.api.knowledgebase.entity.KnowledgeBase;
import com.assistance.api.knowledgebase.repository.KnowledgeBaseRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Service
public class KnowledgeBaseService {
    
    @Autowired
    private KnowledgeBaseRepository knowledgeBaseRepository;
    
    public KnowledgeBase createArticle(KnowledgeBase article) {
        article.setCreatedAt(LocalDateTime.now());
        article.setUpdatedAt(LocalDateTime.now());
        if (article.getViewCount() == null) article.setViewCount(0);
        if (article.getHelpfulCount() == null) article.setHelpfulCount(0);
        if (article.getIsPublished() == null) article.setIsPublished(false);
        return knowledgeBaseRepository.save(article);
    }
    
    public List<KnowledgeBase> getAllArticles() {
        return knowledgeBaseRepository.findAll();
    }
    
    public List<KnowledgeBase> getPublishedArticles() {
        return knowledgeBaseRepository.findByIsPublished(true);
    }
    
    public Optional<KnowledgeBase> getArticleById(Long id) {
        return knowledgeBaseRepository.findById(id);
    }
    
    public List<KnowledgeBase> getArticlesByCategory(String category) {
        return knowledgeBaseRepository.findByCategory(category);
    }
    
    public List<KnowledgeBase> getArticlesBySubcategory(String subcategory) {
        return knowledgeBaseRepository.findBySubcategory(subcategory);
    }
    
    public List<KnowledgeBase> searchByTitle(String title) {
        return knowledgeBaseRepository.findByTitleContainingIgnoreCase(title);
    }
    
    public List<KnowledgeBase> searchByKeywords(String keywords) {
        return knowledgeBaseRepository.findByKeywordsContainingIgnoreCase(keywords);
    }
    
    public List<KnowledgeBase> getArticlesByAuthor(Long userId) {
        return knowledgeBaseRepository.findByCreatedByUserId(userId);
    }
    
    public KnowledgeBase publishArticle(Long id) {
        Optional<KnowledgeBase> article = knowledgeBaseRepository.findById(id);
        if (article.isPresent()) {
            KnowledgeBase kb = article.get();
            kb.setIsPublished(true);
            kb.setUpdatedAt(LocalDateTime.now());
            return knowledgeBaseRepository.save(kb);
        }
        return null;
    }
    
    public KnowledgeBase unpublishArticle(Long id) {
        Optional<KnowledgeBase> article = knowledgeBaseRepository.findById(id);
        if (article.isPresent()) {
            KnowledgeBase kb = article.get();
            kb.setIsPublished(false);
            kb.setUpdatedAt(LocalDateTime.now());
            return knowledgeBaseRepository.save(kb);
        }
        return null;
    }
    
    public KnowledgeBase incrementViewCount(Long id) {
        Optional<KnowledgeBase> article = knowledgeBaseRepository.findById(id);
        if (article.isPresent()) {
            KnowledgeBase kb = article.get();
            kb.setViewCount(kb.getViewCount() + 1);
            kb.setUpdatedAt(LocalDateTime.now());
            return knowledgeBaseRepository.save(kb);
        }
        return null;
    }
    
    public KnowledgeBase incrementHelpfulCount(Long id) {
        Optional<KnowledgeBase> article = knowledgeBaseRepository.findById(id);
        if (article.isPresent()) {
            KnowledgeBase kb = article.get();
            kb.setHelpfulCount(kb.getHelpfulCount() + 1);
            kb.setUpdatedAt(LocalDateTime.now());
            return knowledgeBaseRepository.save(kb);
        }
        return null;
    }
    
    public KnowledgeBase updateArticle(Long id, KnowledgeBase articleDetails) {
        Optional<KnowledgeBase> existingArticle = knowledgeBaseRepository.findById(id);
        if (existingArticle.isPresent()) {
            KnowledgeBase article = existingArticle.get();
            if (articleDetails.getTitle() != null) article.setTitle(articleDetails.getTitle());
            if (articleDetails.getContent() != null) article.setContent(articleDetails.getContent());
            if (articleDetails.getCategory() != null) article.setCategory(articleDetails.getCategory());
            if (articleDetails.getSubcategory() != null) article.setSubcategory(articleDetails.getSubcategory());
            if (articleDetails.getKeywords() != null) article.setKeywords(articleDetails.getKeywords());
            if (articleDetails.getLastModifiedByUserId() != null) article.setLastModifiedByUserId(articleDetails.getLastModifiedByUserId());
            article.setUpdatedAt(LocalDateTime.now());
            return knowledgeBaseRepository.save(article);
        }
        return null;
    }
    
    public Boolean deleteArticle(Long id) {
        if (knowledgeBaseRepository.existsById(id)) {
            knowledgeBaseRepository.deleteById(id);
            return true;
        }
        return false;
    }
}
