/**
 * API 基础配置常量
 * 开发环境：将 BASE_URL 改为电脑实际 IP，模拟器可用 10.0.2.2 访问宿主机 localhost
 */
export class ApiConstants {
  static readonly BASE_URL: string = 'http://10.0.2.2:8080/api';
  static readonly LOGIN_PATH: string = '/auth/login';
  static readonly REGISTER_PATH: string = '/auth/register';
  static readonly ACTIVITIES_PATH: string = '/activities';
  static readonly HELPS_PATH: string = '/helps';
  static readonly USERS_PATH: string = '/users';
  static readonly TIMEOUT: number = 10000;
}
