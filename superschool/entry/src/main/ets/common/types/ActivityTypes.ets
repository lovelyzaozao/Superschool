/**
 * 活动相关类型定义
 */
export interface ActivityInfo {
  id: number;
  title: string;
  content?: string;
  imageUrl?: string;
  creatorId: number;
  creatorName?: string;
  createTime?: string;
  participantCount: number;
  joined?: boolean;
}

export interface CreateActivityRequest {
  title: string;
  content?: string;
  imageBase64?: string;
  creatorId: number;
}

/** 参加/取消参加接口返回的最新参与人数 */
export interface JoinCancelResult {
  participantCount: number;
}

export interface ApiResponse<T> {
  code: number;
  message: string;
  data?: T;
  timestamp: number;
}
