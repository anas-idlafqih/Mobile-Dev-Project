package com.assistance.api.missions.controller;

import com.assistance.api.missions.entity.Mission;
import com.assistance.api.missions.service.MissionService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Optional;

@RestController
@RequestMapping("/api/missions")
@CrossOrigin(origins = "*", maxAge = 3600)
public class MissionController {
    
    @Autowired
    private MissionService missionService;
    
    @PostMapping
    public ResponseEntity<Mission> createMission(@RequestBody Mission mission) {
        Mission createdMission = missionService.createMission(mission);
        return new ResponseEntity<>(createdMission, HttpStatus.CREATED);
    }
    
    @GetMapping
    public ResponseEntity<List<Mission>> getAllMissions() {
        List<Mission> missions = missionService.getAllMissions();
        return new ResponseEntity<>(missions, HttpStatus.OK);
    }
    
    @GetMapping("/{id}")
    public ResponseEntity<Mission> getMissionById(@PathVariable Long id) {
        Optional<Mission> mission = missionService.getMissionById(id);
        return mission.map(value -> new ResponseEntity<>(value, HttpStatus.OK))
                .orElseGet(() -> new ResponseEntity<>(HttpStatus.NOT_FOUND));
    }
    
    @GetMapping("/user/{userId}")
    public ResponseEntity<List<Mission>> getMissionsByUserId(@PathVariable Long userId) {
        List<Mission> missions = missionService.getMissionsByUserId(userId);
        return new ResponseEntity<>(missions, HttpStatus.OK);
    }
    
    @GetMapping("/status/{status}")
    public ResponseEntity<List<Mission>> getMissionsByStatus(@PathVariable String status) {
        List<Mission> missions = missionService.getMissionsByStatus(status);
        return new ResponseEntity<>(missions, HttpStatus.OK);
    }
    
    @GetMapping("/priority/{priority}")
    public ResponseEntity<List<Mission>> getMissionsByPriority(@PathVariable String priority) {
        List<Mission> missions = missionService.getMissionsByPriority(priority);
        return new ResponseEntity<>(missions, HttpStatus.OK);
    }
    
    @GetMapping("/category/{category}")
    public ResponseEntity<List<Mission>> getMissionsByCategory(@PathVariable String category) {
        List<Mission> missions = missionService.getMissionsByCategory(category);
        return new ResponseEntity<>(missions, HttpStatus.OK);
    }
    
    @GetMapping("/user/{userId}/status/{status}")
    public ResponseEntity<List<Mission>> getMissionsByUserIdAndStatus(@PathVariable Long userId, @PathVariable String status) {
        List<Mission> missions = missionService.getMissionsByUserIdAndStatus(userId, status);
        return new ResponseEntity<>(missions, HttpStatus.OK);
    }
    
    @PutMapping("/{id}")
    public ResponseEntity<Mission> updateMission(@PathVariable Long id, @RequestBody Mission missionDetails) {
        Mission updatedMission = missionService.updateMission(id, missionDetails);
        if (updatedMission != null) {
            return new ResponseEntity<>(updatedMission, HttpStatus.OK);
        }
        return new ResponseEntity<>(HttpStatus.NOT_FOUND);
    }
    
    @DeleteMapping("/{id}")
    public ResponseEntity<Boolean> deleteMission(@PathVariable Long id) {
        Boolean deleted = missionService.deleteMission(id);
        if (deleted) {
            return new ResponseEntity<>(true, HttpStatus.OK);
        }
        return new ResponseEntity<>(false, HttpStatus.NOT_FOUND);
    }
    
    @PutMapping("/{id}/status/{status}")
    public ResponseEntity<Mission> updateMissionStatus(@PathVariable Long id, @PathVariable String status) {
        Mission updatedMission = missionService.updateMissionStatus(id, status);
        if (updatedMission != null) {
            return new ResponseEntity<>(updatedMission, HttpStatus.OK);
        }
        return new ResponseEntity<>(HttpStatus.NOT_FOUND);
    }
    
    @PutMapping("/{id}/progress/{completionPercentage}")
    public ResponseEntity<Mission> updateMissionProgress(@PathVariable Long id, @PathVariable Integer completionPercentage) {
        Mission updatedMission = missionService.updateMissionProgress(id, completionPercentage);
        if (updatedMission != null) {
            return new ResponseEntity<>(updatedMission, HttpStatus.OK);
        }
        return new ResponseEntity<>(HttpStatus.NOT_FOUND);
    }
}
