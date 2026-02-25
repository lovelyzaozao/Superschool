import { http } from '@kit.NetworkKit';
import { ApiConstants } from '../common/constants/ApiConstants';
import type { ApiResponse, LoginRequest, RegisterRequest, UserInfo, UpdateProfileRequest } from '../common/types/UserTypes';
import type { ActivityInfo, CreateActivityRequest, JoinCancelResult } from '../common/types/ActivityTypes';
import type { HelpInfo, CreateHelpRequest, HelpComment, CreateHelpCommentRequest, LikeResult, FavoriteResult } from '../common/types/HelpTypes';

/** 空请求体类型（ArkTS 要求对象字面量对应显式类型） */
interface EmptyRequestBody {
}

/** 添加求助评论请求体 */
interface HelpCommentRequestBody {
  userId: number;
  content: string;
}

/** 求助点赞/收藏请求体（需传当前用户 id） */
interface HelpUserIdRequestBody {
  userId: number;
}

const EMPTY_BODY: EmptyRequestBody = {} as EmptyRequestBody;

/**
 * API 服务 - 封装 HTTP 请求
 * 类似 Axios 风格接口
 */
export class ApiService {
  private static readonly BASE_URL: string = ApiConstants.BASE_URL;
  private static readonly TIMEOUT: number = ApiConstants.TIMEOUT;

  /**
   * 登录接口
   */
  static async login(req: LoginRequest): Promise<ApiResponse<UserInfo>> {
    const url: string = `${ApiService.BASE_URL}${ApiConstants.LOGIN_PATH}`;
    return ApiService.post<ApiResponse<UserInfo>>(url, req);
  }

  /**
   * 注册接口
   */
  static async register(req: RegisterRequest): Promise<ApiResponse<UserInfo>> {
    const requestUrl: string = `${ApiService.BASE_URL}${ApiConstants.REGISTER_PATH}`;
    return ApiService.post<ApiResponse<UserInfo>>(requestUrl, req);
  }

  /**
   * 获取活动列表（可选：仅我参加的 myJoined=true&userId=）
   */
  static async getActivities(userId?: number, myJoined?: boolean): Promise<ApiResponse<ActivityInfo[]>> {
    const base: string = `${ApiService.BASE_URL}${ApiConstants.ACTIVITIES_PATH}`;
    const params: string[] = [];
    if (userId != null) params.push(`userId=${userId}`);
    if (myJoined === true) params.push('myJoined=true');
    const requestUrl: string = params.length > 0 ? `${base}?${params.join('&')}` : base;
    return ApiService.get<ApiResponse<ActivityInfo[]>>(requestUrl);
  }

  /**
   * 获取活动详情
   */
  static async getActivity(id: number, userId?: number): Promise<ApiResponse<ActivityInfo>> {
    const base: string = `${ApiService.BASE_URL}${ApiConstants.ACTIVITIES_PATH}/${id}`;
    const requestUrl: string = userId != null ? `${base}?userId=${userId}` : base;
    return ApiService.get<ApiResponse<ActivityInfo>>(requestUrl);
  }

  /**
   * 发布活动（管理员）
   */
  static async createActivity(req: CreateActivityRequest): Promise<ApiResponse<ActivityInfo>> {
    const requestUrl: string = `${ApiService.BASE_URL}${ApiConstants.ACTIVITIES_PATH}`;
    return ApiService.post<ApiResponse<ActivityInfo>>(requestUrl, req);
  }

  /**
   * 参加活动（返回最新参与人数）
   */
  static async joinActivity(activityId: number, userId: number): Promise<ApiResponse<JoinCancelResult>> {
    const requestUrl: string = `${ApiService.BASE_URL}${ApiConstants.ACTIVITIES_PATH}/${activityId}/join?userId=${userId}`;
    return ApiService.post<ApiResponse<JoinCancelResult>>(requestUrl, EMPTY_BODY);
  }

  /**
   * 删除活动（仅管理员）
   */
  static async deleteActivity(activityId: number, userId: number): Promise<ApiResponse<null>> {
    const requestUrl: string = `${ApiService.BASE_URL}${ApiConstants.ACTIVITIES_PATH}/${activityId}?userId=${userId}`;
    return ApiService.delete<ApiResponse<null>>(requestUrl);
  }

  /**
   * 取消参加活动（返回最新参与人数）
   */
  static async cancelActivity(activityId: number, userId: number): Promise<ApiResponse<JoinCancelResult>> {
    const requestUrl: string = `${ApiService.BASE_URL}${ApiConstants.ACTIVITIES_PATH}/${activityId}/cancel?userId=${userId}`;
    return ApiService.post<ApiResponse<JoinCancelResult>>(requestUrl, EMPTY_BODY);
  }

  /**
   * 获取当前用户点赞过的求助列表
   */
  static async getLikedHelps(userId: number): Promise<ApiResponse<HelpInfo[]>> {
    const requestUrl: string = `${ApiService.BASE_URL}${ApiConstants.HELPS_PATH}/liked?userId=${userId}`;
    return ApiService.get<ApiResponse<HelpInfo[]>>(requestUrl);
  }

  /**
   * 获取当前用户收藏过的求助列表
   */
  static async getFavoritedHelps(userId: number): Promise<ApiResponse<HelpInfo[]>> {
    const requestUrl: string = `${ApiService.BASE_URL}${ApiConstants.HELPS_PATH}/favorited?userId=${userId}`;
    return ApiService.get<ApiResponse<HelpInfo[]>>(requestUrl);
  }

  /**
   * 获取求助信息列表（可选：creatorId= 仅某用户发布，userId= 用于返回 hasLiked/hasFavorited）
   */
  static async getHelps(creatorId?: number, userId?: number): Promise<ApiResponse<HelpInfo[]>> {
    const base: string = `${ApiService.BASE_URL}${ApiConstants.HELPS_PATH}`;
    const params: string[] = [];
    if (creatorId != null) params.push(`creatorId=${creatorId}`);
    if (userId != null) params.push(`userId=${userId}`);
    const requestUrl: string = params.length > 0 ? `${base}?${params.join('&')}` : base;
    return ApiService.get<ApiResponse<HelpInfo[]>>(requestUrl);
  }

  /**
   * 获取求助信息详情（可选 userId 用于返回 hasLiked/hasFavorited）
   */
  static async getHelp(id: number, userId?: number): Promise<ApiResponse<HelpInfo>> {
    const base: string = `${ApiService.BASE_URL}${ApiConstants.HELPS_PATH}/${id}`;
    const requestUrl: string = userId != null ? `${base}?userId=${userId}` : base;
    return ApiService.get<ApiResponse<HelpInfo>>(requestUrl);
  }

  /**
   * 发布求助信息（管理员和普通用户均可）
   */
  static async createHelp(req: CreateHelpRequest): Promise<ApiResponse<HelpInfo>> {
    const requestUrl: string = `${ApiService.BASE_URL}${ApiConstants.HELPS_PATH}`;
    return ApiService.post<ApiResponse<HelpInfo>>(requestUrl, req);
  }

  /**
   * 求助点赞/取消点赞（传入 userId；返回最新数量与当前是否已点赞）
   */
  static async likeHelp(helpId: number, userId: number): Promise<ApiResponse<LikeResult>> {
    const requestUrl: string = `${ApiService.BASE_URL}${ApiConstants.HELPS_PATH}/${helpId}/like`;
    const body: HelpUserIdRequestBody = { userId: userId };
    return ApiService.post<ApiResponse<LikeResult>>(requestUrl, body);
  }

  /**
   * 求助收藏/取消收藏（传入 userId；返回最新数量与当前是否已收藏）
   */
  static async favoriteHelp(helpId: number, userId: number): Promise<ApiResponse<FavoriteResult>> {
    const requestUrl: string = `${ApiService.BASE_URL}${ApiConstants.HELPS_PATH}/${helpId}/favorite`;
    const body: HelpUserIdRequestBody = { userId: userId };
    return ApiService.post<ApiResponse<FavoriteResult>>(requestUrl, body);
  }

  /**
   * 求助转发（返回最新转发数）
   */
  static async shareHelp(helpId: number): Promise<ApiResponse<number>> {
    const requestUrl: string = `${ApiService.BASE_URL}${ApiConstants.HELPS_PATH}/${helpId}/share`;
    return ApiService.post<ApiResponse<number>>(requestUrl, EMPTY_BODY);
  }

  /**
   * 获取求助信息评论列表
   */
  static async getHelpComments(helpId: number): Promise<ApiResponse<HelpComment[]>> {
    const requestUrl: string = `${ApiService.BASE_URL}${ApiConstants.HELPS_PATH}/${helpId}/comments`;
    return ApiService.get<ApiResponse<HelpComment[]>>(requestUrl);
  }

  /**
   * 获取用户资料
   */
  static async getProfile(userId: number): Promise<ApiResponse<UserInfo>> {
    const requestUrl: string = `${ApiService.BASE_URL}${ApiConstants.USERS_PATH}/${userId}`;
    return ApiService.get<ApiResponse<UserInfo>>(requestUrl);
  }

  /**
   * 更新用户资料（头像、姓名、个性签名）
   */
  static async updateProfile(userId: number, req: UpdateProfileRequest): Promise<ApiResponse<UserInfo>> {
    const requestUrl: string = `${ApiService.BASE_URL}${ApiConstants.USERS_PATH}/${userId}`;
    return ApiService.put<ApiResponse<UserInfo>>(requestUrl, req);
  }

  /**
   * 添加求助信息评论
   */
  static async addHelpComment(req: CreateHelpCommentRequest): Promise<ApiResponse<HelpComment>> {
    const requestUrl: string = `${ApiService.BASE_URL}${ApiConstants.HELPS_PATH}/${req.helpId}/comments`;
    const body: HelpCommentRequestBody = {
      userId: req.userId,
      content: req.content
    };
    return ApiService.post<ApiResponse<HelpComment>>(requestUrl, body);
  }

  /**
   * 删除评论（本人可删自己的，管理员可删任意）
   */
  static async deleteHelpComment(helpId: number, commentId: number, userId: number): Promise<ApiResponse<null>> {
    const requestUrl: string = `${ApiService.BASE_URL}${ApiConstants.HELPS_PATH}/${helpId}/comments/${commentId}?userId=${userId}`;
    return ApiService.delete<ApiResponse<null>>(requestUrl);
  }

  /**
   * 删除求助信息（仅管理员）
   */
  static async deleteHelp(helpId: number, userId: number): Promise<ApiResponse<null>> {
    const requestUrl: string = `${ApiService.BASE_URL}${ApiConstants.HELPS_PATH}/${helpId}?userId=${userId}`;
    return ApiService.delete<ApiResponse<null>>(requestUrl);
  }

  private static async get<T>(requestUrl: string): Promise<T> {
    const httpRequest = http.createHttp();
    try {
      const response = await httpRequest.request(requestUrl, {
        method: http.RequestMethod.GET,
        connectTimeout: ApiService.TIMEOUT,
        readTimeout: ApiService.TIMEOUT
      });
      const result: T = JSON.parse(response.result as string) as T;
      return result;
    } finally {
      httpRequest.destroy();
    }
  }

  private static async post<T>(requestUrl: string, body: object): Promise<T> {
    const httpRequest = http.createHttp();
    try {
      const response = await httpRequest.request(requestUrl, {
        method: http.RequestMethod.POST,
        header: {
          'Content-Type': 'application/json'
        },
        extraData: JSON.stringify(body),
        connectTimeout: ApiService.TIMEOUT,
        readTimeout: ApiService.TIMEOUT
      });

      const result: T = JSON.parse(response.result as string) as T;
      return result;
    } finally {
      httpRequest.destroy();
    }
  }

  private static async put<T>(requestUrl: string, body: object): Promise<T> {
    const httpRequest = http.createHttp();
    try {
      const response = await httpRequest.request(requestUrl, {
        method: http.RequestMethod.PUT,
        header: {
          'Content-Type': 'application/json'
        },
        extraData: JSON.stringify(body),
        connectTimeout: ApiService.TIMEOUT,
        readTimeout: ApiService.TIMEOUT
      });
      const result: T = JSON.parse(response.result as string) as T;
      return result;
    } finally {
      httpRequest.destroy();
    }
  }

  private static async delete<T>(requestUrl: string): Promise<T> {
    const httpRequest = http.createHttp();
    try {
      const response = await httpRequest.request(requestUrl, {
        method: http.RequestMethod.DELETE,
        connectTimeout: ApiService.TIMEOUT,
        readTimeout: ApiService.TIMEOUT
      });
      const result: T = JSON.parse(response.result as string) as T;
      return result;
    } finally {
      httpRequest.destroy();
    }
  }
}
