/**
 * 用户相关类型定义
 */
export interface UserInfo {
  id: number;
  name: string;
  age?: number;
  birthDate?: string;
  phone: string;
  email: string;
  avatar?: string;
  signature?: string;
  role: string;
  createTime?: string;
  token?: string;
}

export interface LoginRequest {
  account: string;
  password: string;
}

export interface RegisterRequest {
  name: string;
  age?: number;
  birthDate?: string;
  phone: string;
  email: string;
  password: string;
  role?: string;
}

export interface UpdateProfileRequest {
  name?: string;
  avatar?: string;
  signature?: string;
}

export interface ApiResponse<T> {
  code: number;
  message: string;
  data?: T;
  timestamp: number;
}
