package com.superschool.dto;

import com.superschool.entity.Activity;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class ActivityVO {

    private Long id;
    private String title;
    private String content;
    private String imageUrl;
    private Long creatorId;
    private String creatorName;
    private LocalDateTime createTime;
    private long participantCount;
    private Boolean joined;  // 当前用户是否已参加

    public static ActivityVO from(Activity activity, long participantCount, Boolean joined) {
        ActivityVO vo = new ActivityVO();
        vo.setId(activity.getId());
        vo.setTitle(activity.getTitle());
        vo.setContent(activity.getContent());
        vo.setImageUrl(activity.getImageUrl());
        vo.setCreatorId(activity.getCreatorId());
        vo.setCreateTime(activity.getCreateTime());
        vo.setParticipantCount(participantCount);
        vo.setJoined(joined);
        return vo;
    }
}
