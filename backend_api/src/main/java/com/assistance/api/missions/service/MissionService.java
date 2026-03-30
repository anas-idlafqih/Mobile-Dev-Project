package com.assistance.api.missions.service;

import com.assistance.api.missions.entity.Mission;
import com.assistance.api.missions.repository.MissionRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Service
public class MissionService {
    
    @Autowired
    private MissionRepository missionRepository;
    
    /**
     * Create new mission
     */
    public Mission createMission(Mission mission) {
        mission.setCreatedAt(LocalDateTime.now());
        mission.setUpdatedAt(LocalDateTime.now());
        if (mission.getStatus() == null) {
            mission.setStatus("PENDING");
        }
        if (mission.getCompletionPercentage() == null) {
            mission.setCompletionPercentage(0);
        }
        return missionRepository.save(mission);
    }
    
    /**
     * Get all missions
     */
    public List<Mission> getAllMissions() {
        return missionRepository.findAll();
    }
    
    /**
     * Get mission by ID
     */
    public Optional<Mission> getMissionById(Long id) {
        return missionRepository.findById(id);
    }
    
    /**
     * Get missions by user ID
     */
    public List<Mission> getMissionsByUserId(Long userId) {
        return missionRepository.findByUserId(userId);
    }
    
    /**
     * Get missions by status
     */
    public List<Mission> getMissionsByStatus(String status) {
        return missionRepository.findByStatus(status);
    }
    
    /**
     * Get missions by priority
     */
    public List<Mission> getMissionsByPriority(String priority) {
        return missionRepository.findByPriority(priority);
    }
    
    /**
     * Get missions by category
     */
    public List<Mission> getMissionsByCategory(String category) {
        return missionRepository.findByCategory(category);
    }
    
    /**
     * Get missions by user ID and status
     */
    public List<Mission> getMissionsByUserIdAndStatus(Long userId, String status) {
        return missionRepository.findByUserIdAndStatus(userId, status);
    }
    
    /**
     * Update mission
     */
    public Mission updateMission(Long id, Mission missionDetails) {
        Optional<Mission> existingMission = missionRepository.findById(id);
        if (existingMission.isPresent()) {
            Mission mission = existingMission.get();
            if (missionDetails.getTitle() != null) mission.setTitle(missionDetails.getTitle());
            if (missionDetails.getDescription() != null) mission.setDescription(missionDetails.getDescription());
            if (missionDetails.getStatus() != null) mission.setStatus(missionDetails.getStatus());
            if (missionDetails.getPriority() != null) mission.setPriority(missionDetails.getPriority());
            if (missionDetails.getDueDate() != null) mission.setDueDate(missionDetails.getDueDate());
            if (missionDetails.getCategory() != null) mission.setCategory(missionDetails.getCategory());
            if (missionDetails.getCompletionPercentage() != null) mission.setCompletionPercentage(missionDetails.getCompletionPercentage());
            mission.setUpdatedAt(LocalDateTime.now());
            return missionRepository.save(mission);
        }
        return null;
    }
    
    /**
     * Delete mission by ID
     */
    public Boolean deleteMission(Long id) {
        if (missionRepository.existsById(id)) {
            missionRepository.deleteById(id);
            return true;
        }
        return false;
    }
    
    /**
     * Update mission status
     */
    public Mission updateMissionStatus(Long id, String status) {
        Optional<Mission> mission = missionRepository.findById(id);
        if (mission.isPresent()) {
            Mission m = mission.get();
            m.setStatus(status);
            m.setUpdatedAt(LocalDateTime.now());
            return missionRepository.save(m);
        }
        return null;
    }
    
    /**
     * Update mission completion percentage
     */
    public Mission updateMissionProgress(Long id, Integer completionPercentage) {
        Optional<Mission> mission = missionRepository.findById(id);
        if (mission.isPresent()) {
            Mission m = mission.get();
            m.setCompletionPercentage(completionPercentage);
            m.setUpdatedAt(LocalDateTime.now());
            return missionRepository.save(m);
        }
        return null;
    }
}
