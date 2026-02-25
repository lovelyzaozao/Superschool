package com.superschool.controller;

import com.superschool.dto.ActivityVO;
import com.superschool.dto.ApiResponse;
import com.superschool.dto.CreateActivityRequest;
import com.superschool.dto.JoinCancelResult;
import com.superschool.service.ActivityService;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/activities")
public class ActivityController {

    private final ActivityService activityService;

    public ActivityController(ActivityService activityService) {
        this.activityService = activityService;
    }

    @GetMapping
    public ApiResponse<List<ActivityVO>> list(
            @RequestParam(required = false) Long userId,
            @RequestParam(required = false) Boolean myJoined) {
        if (Boolean.TRUE.equals(myJoined) && userId != null) {
            List<ActivityVO> list = activityService.listJoinedByUserId(userId);
            return ApiResponse.success(list);
        }
        List<ActivityVO> list = activityService.listAll(userId);
        return ApiResponse.success(list);
    }

    @GetMapping("/{id}")
    public ApiResponse<ActivityVO> getById(
            @PathVariable Long id,
            @RequestParam(required = false) Long userId) {
        return activityService.getById(id, userId)
                .map(ApiResponse::success)
                .orElse(ApiResponse.fail(404, "活动不存在"));
    }

    @PostMapping
    public ApiResponse<ActivityVO> create(@Valid @RequestBody CreateActivityRequest request) {
        try {
            ActivityVO vo = activityService.create(request);
            return ApiResponse.success("发布成功", vo);
        } catch (RuntimeException e) {
            return ApiResponse.fail(400, e.getMessage());
        }
    }

    @PostMapping("/{id}/join")
    public ApiResponse<JoinCancelResult> join(@PathVariable Long id, @RequestParam Long userId) {
        try {
            long count = activityService.join(id, userId);
            return ApiResponse.success("参加成功", new JoinCancelResult(count));
        } catch (RuntimeException e) {
            return ApiResponse.fail(400, e.getMessage());
        }
    }

    @PostMapping("/{id}/cancel")
    public ApiResponse<JoinCancelResult> cancel(@PathVariable Long id, @RequestParam Long userId) {
        long count = activityService.cancel(id, userId);
        return ApiResponse.success("已取消参加", new JoinCancelResult(count));
    }

    @DeleteMapping("/{id}")
    public ApiResponse<Void> delete(@PathVariable Long id, @RequestParam Long userId) {
        try {
            activityService.deleteActivity(id, userId);
            return ApiResponse.success("删除成功", null);
        } catch (RuntimeException e) {
            return ApiResponse.fail(400, e.getMessage());
        }
    }
}
