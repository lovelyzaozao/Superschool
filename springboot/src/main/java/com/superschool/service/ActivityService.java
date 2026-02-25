package com.superschool.service;

import com.superschool.dto.ActivityVO;
import com.superschool.dto.CreateActivityRequest;
import com.superschool.entity.Activity;
import com.superschool.entity.ActivityParticipant;
import com.superschool.entity.User;
import com.superschool.repository.ActivityParticipantRepository;
import com.superschool.repository.ActivityRepository;
import com.superschool.repository.UserRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

@Service
public class ActivityService {

    private final ActivityRepository activityRepository;
    private final ActivityParticipantRepository participantRepository;
    private final UserRepository userRepository;

    public ActivityService(ActivityRepository activityRepository,
                           ActivityParticipantRepository participantRepository,
                           UserRepository userRepository) {
        this.activityRepository = activityRepository;
        this.participantRepository = participantRepository;
        this.userRepository = userRepository;
    }

    public List<ActivityVO> listAll(Long currentUserId) {
        List<Activity> activities = activityRepository.findAllByOrderByCreateTimeDesc();
        List<ActivityVO> result = new ArrayList<>();
        for (Activity a : activities) {
            long count = participantRepository.countByActivityId(a.getId());
            boolean joined = currentUserId != null && participantRepository.existsByActivityIdAndUserId(a.getId(), currentUserId);
            ActivityVO vo = ActivityVO.from(a, count, joined);
            userRepository.findById(a.getCreatorId()).ifPresent(u -> vo.setCreatorName(u.getName()));
            result.add(vo);
        }
        return result;
    }

    public Optional<ActivityVO> getById(Long id, Long currentUserId) {
        return activityRepository.findById(id).map(a -> {
            long count = participantRepository.countByActivityId(a.getId());
            boolean joined = currentUserId != null && participantRepository.existsByActivityIdAndUserId(a.getId(), currentUserId);
            ActivityVO vo = ActivityVO.from(a, count, joined);
            userRepository.findById(a.getCreatorId()).ifPresent(u -> vo.setCreatorName(u.getName()));
            return vo;
        });
    }

    public ActivityVO create(CreateActivityRequest request) {
        User creator = userRepository.findById(request.getCreatorId())
                .orElseThrow(() -> new RuntimeException("用户不存在"));
        if (creator.getRole() != User.Role.ADMIN) {
            throw new RuntimeException("只有管理员可以发布活动");
        }
        Activity activity = new Activity();
        activity.setTitle(request.getTitle());
        activity.setContent(request.getContent());
        activity.setImageUrl(request.getImageBase64());
        activity.setCreatorId(request.getCreatorId());
        activity = activityRepository.save(activity);
        return ActivityVO.from(activity, 0, false);
    }

    public long join(Long activityId, Long userId) {
        if (activityRepository.findById(activityId).isEmpty()) {
            throw new RuntimeException("活动不存在");
        }
        if (participantRepository.existsByActivityIdAndUserId(activityId, userId)) {
            throw new RuntimeException("已参加该活动");
        }
        ActivityParticipant p = new ActivityParticipant();
        p.setActivityId(activityId);
        p.setUserId(userId);
        participantRepository.save(p);
        return participantRepository.countByActivityId(activityId);
    }

    @Transactional
    public long cancel(Long activityId, Long userId) {
        participantRepository.deleteByActivityIdAndUserId(activityId, userId);
        return participantRepository.countByActivityId(activityId);
    }

    public List<ActivityVO> listJoinedByUserId(Long userId) {
        List<ActivityParticipant> participants = participantRepository.findByUserIdOrderByJoinTimeDesc(userId);
        List<ActivityVO> result = new ArrayList<>();
        for (ActivityParticipant p : participants) {
            activityRepository.findById(p.getActivityId()).ifPresent(a -> {
                long count = participantRepository.countByActivityId(a.getId());
                boolean joined = true;
                ActivityVO vo = ActivityVO.from(a, count, joined);
                userRepository.findById(a.getCreatorId()).ifPresent(u -> vo.setCreatorName(u.getName()));
                result.add(vo);
            });
        }
        return result;
    }

    /**
     * 删除活动：仅管理员可删
     */
    @Transactional
    public void deleteActivity(Long activityId, Long operatorUserId) {
        User operator = userRepository.findById(operatorUserId)
                .orElseThrow(() -> new RuntimeException("用户不存在"));
        if (operator.getRole() != User.Role.ADMIN) {
            throw new RuntimeException("仅管理员可删除活动");
        }
        Activity activity = activityRepository.findById(activityId)
                .orElseThrow(() -> new RuntimeException("活动不存在"));
        participantRepository.deleteByActivityId(activityId);
        activityRepository.delete(activity);
    }
}
