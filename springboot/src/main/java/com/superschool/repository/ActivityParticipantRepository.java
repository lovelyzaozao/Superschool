package com.superschool.repository;

import com.superschool.entity.ActivityParticipant;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface ActivityParticipantRepository extends JpaRepository<ActivityParticipant, Long> {

    long countByActivityId(Long activityId);

    boolean existsByActivityIdAndUserId(Long activityId, Long userId);

    Optional<ActivityParticipant> findByActivityIdAndUserId(Long activityId, Long userId);

    java.util.List<ActivityParticipant> findByUserIdOrderByJoinTimeDesc(Long userId);

    void deleteByActivityIdAndUserId(Long activityId, Long userId);

    void deleteByActivityId(Long activityId);
}
