package com.superschool.dto;

import com.fasterxml.jackson.annotation.JsonFormat;
import com.superschool.entity.Help;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class HelpVO {

    private Long id;
    private String title;
    private String content;
    private String imageUrl;
    private Long creatorId;
    private String creatorName;
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private LocalDateTime createTime;
    private long commentCount;
    private long likeCount;
    private long favoriteCount;
    private long shareCount;
    private Boolean hasLiked;   // 当前用户是否已点赞（仅当请求带 userId 时有值）
    private Boolean hasFavorited; // 当前用户是否已收藏

    public static HelpVO from(Help help, long commentCount) {
        HelpVO vo = new HelpVO();
        vo.setId(help.getId());
        vo.setTitle(help.getTitle());
        vo.setContent(help.getContent());
        vo.setImageUrl(help.getImageUrl());
        vo.setCreatorId(help.getCreatorId());
        vo.setCreateTime(help.getCreateTime());
        vo.setCommentCount(commentCount);
        vo.setLikeCount(help.getLikeCount());
        vo.setFavoriteCount(help.getFavoriteCount());
        vo.setShareCount(help.getShareCount());
        return vo;
    }
}
