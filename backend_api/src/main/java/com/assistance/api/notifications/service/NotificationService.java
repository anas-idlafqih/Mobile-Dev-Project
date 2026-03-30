package com.assistance.api.notifications.service;

import com.assistance.api.notifications.entity.Notification;
import com.assistance.api.notifications.repository.NotificationRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Service
public class NotificationService {
    
    @Autowired
    private NotificationRepository notificationRepository;
    
    /**
     * Send notification to user
     */
    public Notification sendNotification(Notification notification) {
        notification.setCreatedAt(LocalDateTime.now());
        notification.setUpdatedAt(LocalDateTime.now());
        if (notification.getIsRead() == null) {
            notification.setIsRead(false);
        }
        return notificationRepository.save(notification);
    }
    
    /**
     * Notify provider about new service request
     */
    public Notification notifyProviderNewRequest(Long providerId, Long ticketId, String ticketNumber, String serviceTitle) {
        Notification notification = new Notification();
        notification.setRecipientId(providerId);
        notification.setType("NEW_SERVICE_REQUEST");
        notification.setTitle("Nouvelle demande de service");
        notification.setMessage("Une nouvelle demande de service a été créée: " + serviceTitle);
        notification.setTicketId(ticketId);
        notification.setActionUrl("/tickets/" + ticketId);
        return sendNotification(notification);
    }
    
    /**
     * Get all notifications for user
     */
    public List<Notification> getUserNotifications(Long userId) {
        return notificationRepository.findByRecipientId(userId);
    }
    
    /**
     * Get unread notifications for user
     */
    public List<Notification> getUnreadNotifications(Long userId) {
        return notificationRepository.findByRecipientIdAndIsRead(userId, false);
    }
    
    /**
     * Get notification by ID
     */
    public Optional<Notification> getNotificationById(Long id) {
        return notificationRepository.findById(id);
    }
    
    /**
     * Mark notification as read
     */
    public Notification markAsRead(Long id) {
        Optional<Notification> notification = notificationRepository.findById(id);
        if (notification.isPresent()) {
            Notification n = notification.get();
            n.setIsRead(true);
            n.setUpdatedAt(LocalDateTime.now());
            return notificationRepository.save(n);
        }
        return null;
    }
    
    /**
     * Mark all notifications as read for user
     */
    public List<Notification> markAllAsRead(Long userId) {
        List<Notification> unreadNotifications = getUnreadNotifications(userId);
        unreadNotifications.forEach(notification -> {
            notification.setIsRead(true);
            notification.setUpdatedAt(LocalDateTime.now());
        });
        return notificationRepository.saveAll(unreadNotifications);
    }
    
    /**
     * Delete notification
     */
    public Boolean deleteNotification(Long id) {
        if (notificationRepository.existsById(id)) {
            notificationRepository.deleteById(id);
            return true;
        }
        return false;
    }
    
    /**
     * Delete all notifications for user
     */
    public void deleteAllUserNotifications(Long userId) {
        List<Notification> notifications = getUserNotifications(userId);
        notificationRepository.deleteAll(notifications);
    }
    
    /**
     * Get notifications by type
     */
    public List<Notification> getNotificationsByType(String type) {
        return notificationRepository.findByType(type);
    }
    
    /**
     * Get notifications for ticket
     */
    public List<Notification> getNotificationsByTicketId(Long ticketId) {
        return notificationRepository.findByTicketId(ticketId);
    }
}
