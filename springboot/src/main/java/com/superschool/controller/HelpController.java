package com.superschool.controller;

import com.superschool.dto.*;
import com.superschool.service.HelpService;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/helps")
public class HelpController {

    private final HelpService helpService;

    public HelpController(HelpService helpService) {
        this.helpService = helpService;
    }

    @GetMapping
    public ApiResponse<List<HelpVO>> list(
            @RequestParam(required = false) Long creatorId,
            @RequestParam(required = false) Long userId) {
        List<HelpVO> list = (creatorId != null)
                ? helpService.listByCreatorId(creatorId, userId)
                : helpService.listAll(userId);
        return ApiResponse.success(list);
    }

    @GetMapping("/liked")
    public ApiResponse<List<HelpVO>> listLiked(@RequestParam Long userId) {
        List<HelpVO> list = helpService.listLikedByUserId(userId);
        return ApiResponse.success(list);
    }

    @GetMapping("/favorited")
    public ApiResponse<List<HelpVO>> listFavorited(@RequestParam Long userId) {
        List<HelpVO> list = helpService.listFavoritedByUserId(userId);
        return ApiResponse.success(list);
    }

    @GetMapping("/{id}")
    public ApiResponse<HelpVO> getById(
            @PathVariable Long id,
            @RequestParam(required = false) Long userId) {
        return helpService.getById(id, userId)
                .map(ApiResponse::success)
                .orElse(ApiResponse.fail(404, "求助信息不存在"));
    }

    @PostMapping
    public ApiResponse<HelpVO> create(@Valid @RequestBody CreateHelpRequest request) {
        try {
            HelpVO vo = helpService.create(request);
            return ApiResponse.success("发布成功", vo);
        } catch (RuntimeException e) {
            return ApiResponse.fail(400, e.getMessage());
        }
    }

    @GetMapping("/{id}/comments")
    public ApiResponse<List<HelpCommentVO>> getComments(@PathVariable Long id) {
        List<HelpCommentVO> list = helpService.getComments(id);
        return ApiResponse.success(list);
    }

    @PostMapping("/{id}/comments")
    public ApiResponse<HelpCommentVO> addComment(
            @PathVariable Long id,
            @Valid @RequestBody AddHelpCommentRequest request) {
        try {
            HelpCommentVO vo = helpService.addComment(id, request);
            return ApiResponse.success("留言成功", vo);
        } catch (RuntimeException e) {
            return ApiResponse.fail(400, e.getMessage());
        }
    }

    @DeleteMapping("/{helpId}/comments/{commentId}")
    public ApiResponse<Void> deleteComment(
            @PathVariable Long helpId,
            @PathVariable Long commentId,
            @RequestParam Long userId) {
        try {
            helpService.deleteComment(helpId, commentId, userId);
            return ApiResponse.success("删除成功", null);
        } catch (RuntimeException e) {
            return ApiResponse.fail(400, e.getMessage());
        }
    }

    @PostMapping("/{id}/like")
    public ApiResponse<LikeResult> like(
            @PathVariable Long id,
            @RequestBody(required = false) HelpUserIdRequest body) {
        try {
            Long userId = (body != null && body.getUserId() != null) ? body.getUserId() : null;
            LikeResult result = helpService.toggleLike(id, userId);
            return ApiResponse.success(result.isLiked() ? "已点赞" : "已取消点赞", result);
        } catch (RuntimeException e) {
            return ApiResponse.fail(400, e.getMessage());
        }
    }

    @PostMapping("/{id}/favorite")
    public ApiResponse<FavoriteResult> favorite(
            @PathVariable Long id,
            @RequestBody(required = false) HelpUserIdRequest body) {
        try {
            Long userId = (body != null && body.getUserId() != null) ? body.getUserId() : null;
            FavoriteResult result = helpService.toggleFavorite(id, userId);
            return ApiResponse.success(result.isFavored() ? "已收藏" : "已取消收藏", result);
        } catch (RuntimeException e) {
            return ApiResponse.fail(400, e.getMessage());
        }
    }

    @PostMapping("/{id}/share")
    public ApiResponse<Long> share(@PathVariable Long id) {
        try {
            long count = helpService.incrementShare(id);
            return ApiResponse.success("已转发", count);
        } catch (RuntimeException e) {
            return ApiResponse.fail(400, e.getMessage());
        }
    }

    @DeleteMapping("/{id}")
    public ApiResponse<Void> deleteHelp(
            @PathVariable Long id,
            @RequestParam Long userId) {
        try {
            helpService.deleteHelp(id, userId);
            return ApiResponse.success("删除成功", null);
        } catch (RuntimeException e) {
            return ApiResponse.fail(400, e.getMessage());
        }
    }
}
