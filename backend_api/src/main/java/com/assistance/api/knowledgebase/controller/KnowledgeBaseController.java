package com.assistance.api.knowledgebase.controller;

import com.assistance.api.knowledgebase.entity.KnowledgeBase;
import com.assistance.api.knowledgebase.service.KnowledgeBaseService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.List;
import java.util.Optional;

@RestController
@RequestMapping("/api/knowledge-base")
@CrossOrigin(origins = "*", maxAge = 3600)
public class KnowledgeBaseController {
    
    @Autowired
    private KnowledgeBaseService knowledgeBaseService;
    
    @PostMapping
    public ResponseEntity<KnowledgeBase> createArticle(@RequestBody KnowledgeBase article) {
        KnowledgeBase createdArticle = knowledgeBaseService.createArticle(article);
        return new ResponseEntity<>(createdArticle, HttpStatus.CREATED);
    }
    
    @GetMapping
    public ResponseEntity<List<KnowledgeBase>> getAllArticles() {
        List<KnowledgeBase> articles = knowledgeBaseService.getAllArticles();
        return new ResponseEntity<>(articles, HttpStatus.OK);
    }
    
    @GetMapping("/published")
    public ResponseEntity<List<KnowledgeBase>> getPublishedArticles() {
        List<KnowledgeBase> articles = knowledgeBaseService.getPublishedArticles();
        return new ResponseEntity<>(articles, HttpStatus.OK);
    }
    
    @GetMapping("/{id}")
    public ResponseEntity<KnowledgeBase> getArticleById(@PathVariable Long id) {
        Optional<KnowledgeBase> article = knowledgeBaseService.getArticleById(id);
        return article.map(value -> new ResponseEntity<>(value, HttpStatus.OK))
                .orElseGet(() -> new ResponseEntity<>(HttpStatus.NOT_FOUND));
    }
    
    @GetMapping("/category/{category}")
    public ResponseEntity<List<KnowledgeBase>> getArticlesByCategory(@PathVariable String category) {
        List<KnowledgeBase> articles = knowledgeBaseService.getArticlesByCategory(category);
        return new ResponseEntity<>(articles, HttpStatus.OK);
    }
    
    @GetMapping("/subcategory/{subcategory}")
    public ResponseEntity<List<KnowledgeBase>> getArticlesBySubcategory(@PathVariable String subcategory) {
        List<KnowledgeBase> articles = knowledgeBaseService.getArticlesBySubcategory(subcategory);
        return new ResponseEntity<>(articles, HttpStatus.OK);
    }
    
    @GetMapping("/search/title")
    public ResponseEntity<List<KnowledgeBase>> searchByTitle(@RequestParam String title) {
        List<KnowledgeBase> articles = knowledgeBaseService.searchByTitle(title);
        return new ResponseEntity<>(articles, HttpStatus.OK);
    }
    
    @GetMapping("/search/keywords")
    public ResponseEntity<List<KnowledgeBase>> searchByKeywords(@RequestParam String keywords) {
        List<KnowledgeBase> articles = knowledgeBaseService.searchByKeywords(keywords);
        return new ResponseEntity<>(articles, HttpStatus.OK);
    }
    
    @GetMapping("/author/{userId}")
    public ResponseEntity<List<KnowledgeBase>> getArticlesByAuthor(@PathVariable Long userId) {
        List<KnowledgeBase> articles = knowledgeBaseService.getArticlesByAuthor(userId);
        return new ResponseEntity<>(articles, HttpStatus.OK);
    }
    
    @PutMapping("/{id}")
    public ResponseEntity<KnowledgeBase> updateArticle(@PathVariable Long id, @RequestBody KnowledgeBase articleDetails) {
        KnowledgeBase updatedArticle = knowledgeBaseService.updateArticle(id, articleDetails);
        if (updatedArticle != null) {
            return new ResponseEntity<>(updatedArticle, HttpStatus.OK);
        }
        return new ResponseEntity<>(HttpStatus.NOT_FOUND);
    }
    
    @PutMapping("/{id}/publish")
    public ResponseEntity<KnowledgeBase> publishArticle(@PathVariable Long id) {
        KnowledgeBase publishedArticle = knowledgeBaseService.publishArticle(id);
        if (publishedArticle != null) {
            return new ResponseEntity<>(publishedArticle, HttpStatus.OK);
        }
        return new ResponseEntity<>(HttpStatus.NOT_FOUND);
    }
    
    @PutMapping("/{id}/unpublish")
    public ResponseEntity<KnowledgeBase> unpublishArticle(@PathVariable Long id) {
        KnowledgeBase unpublishedArticle = knowledgeBaseService.unpublishArticle(id);
        if (unpublishedArticle != null) {
            return new ResponseEntity<>(unpublishedArticle, HttpStatus.OK);
        }
        return new ResponseEntity<>(HttpStatus.NOT_FOUND);
    }
    
    @PutMapping("/{id}/view")
    public ResponseEntity<KnowledgeBase> incrementViewCount(@PathVariable Long id) {
        KnowledgeBase article = knowledgeBaseService.incrementViewCount(id);
        if (article != null) {
            return new ResponseEntity<>(article, HttpStatus.OK);
        }
        return new ResponseEntity<>(HttpStatus.NOT_FOUND);
    }
    
    @PutMapping("/{id}/helpful")
    public ResponseEntity<KnowledgeBase> incrementHelpfulCount(@PathVariable Long id) {
        KnowledgeBase article = knowledgeBaseService.incrementHelpfulCount(id);
        if (article != null) {
            return new ResponseEntity<>(article, HttpStatus.OK);
        }
        return new ResponseEntity<>(HttpStatus.NOT_FOUND);
    }
    
    @DeleteMapping("/{id}")
    public ResponseEntity<Boolean> deleteArticle(@PathVariable Long id) {
        Boolean deleted = knowledgeBaseService.deleteArticle(id);
        if (deleted) {
            return new ResponseEntity<>(true, HttpStatus.OK);
        }
        return new ResponseEntity<>(false, HttpStatus.NOT_FOUND);
    }
}
