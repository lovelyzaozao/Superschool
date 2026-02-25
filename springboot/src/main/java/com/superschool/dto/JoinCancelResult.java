package com.superschool.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * 参加/取消参加活动接口返回的最新参与人数
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class JoinCancelResult {
    private long participantCount;
}
