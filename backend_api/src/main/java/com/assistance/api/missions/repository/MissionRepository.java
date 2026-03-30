package com.assistance.api.missions.repository;

import com.assistance.api.missions.entity.Mission;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface MissionRepository extends JpaRepository<Mission, Long> {
    List<Mission> findByUserId(Long userId);
    List<Mission> findByStatus(String status);
    List<Mission> findByPriority(String priority);
    List<Mission> findByCategory(String category);
    List<Mission> findByUserIdAndStatus(Long userId, String status);
}
