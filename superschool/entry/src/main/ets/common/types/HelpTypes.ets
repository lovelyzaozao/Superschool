/**
 * 求助信息相关类型定义
 */
export interface HelpInfo {
  id: number;
  title: string;
  content?: string;
  imageUrl?: string;
  creatorId: number;
  creatorName?: string;
  createTime?: string;
  commentCount: number;
  likeCount?: number;
  favoriteCount?: number;
  shareCount?: number;
  hasLiked?: boolean;
  hasFavorited?: boolean;
}

export interface CreateHelpRequest {
  title: string;
  content?: string;
  imageBase64?: string;
  creatorId: number;
}

export interface HelpComment {
  id: number;
  helpId: number;
  userId: number;
  userName?: string;
  content: string;
  createTime?: string;
}

export interface CreateHelpCommentRequest {
  helpId: number;
  userId: number;
  content: string;
}

/** 点赞接口返回：最新数量与当前是否已点赞 */
export interface LikeResult {
  count: number;
  liked: boolean;
}

/** 收藏接口返回：最新数量与当前是否已收藏 */
export interface FavoriteResult {
  count: number;
  favored: boolean;
}
