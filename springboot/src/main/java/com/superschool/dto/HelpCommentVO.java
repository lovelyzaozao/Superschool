package com.superschool.dto;

import com.fasterxml.jackson.annotation.JsonFormat;
import com.superschool.entity.HelpComment;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class HelpCommentVO {

    private Long id;
    private Long helpId;
    private Long userId;
    private String userName;
    private String content;
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private LocalDateTime createTime;

    public static HelpCommentVO from(HelpComment c, String userName) {
        HelpCommentVO vo = new HelpCommentVO();
        vo.setId(c.getId());
        vo.setHelpId(c.getHelpId());
        vo.setUserId(c.getUserId());
        vo.setUserName(userName);
        vo.setContent(c.getContent());
        vo.setCreateTime(c.getCreateTime());
        return vo;
    }
}
