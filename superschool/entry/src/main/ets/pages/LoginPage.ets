import router from '@ohos.router';
import { promptAction } from '@kit.ArkUI';
import { ApiService } from '../services/ApiService';
import type { ApiResponse, LoginRequest, UserInfo } from '../common/types/UserTypes';

/**
 * 登录页 - 支持手机号/邮箱 + 密码登录
 */
@Entry
@Component
export struct LoginPage {
  @State private account: string = '';
  @State private password: string = '';
  @State private isLoading: boolean = false;
  private isAdmin: boolean = false;

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, boolean>;
    this.isAdmin = params?.['isAdmin'] ?? false;
  }

  build() {
    Column() {
      Row() {
        Text('←')
          .fontSize(24)
          .fontColor('#333333')
          .onClick(() => {
            router.back();
          })
          .margin({ left: 16 })

        Text(this.isAdmin ? '管理员登录' : '用户登录')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1a1a2e')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
          .margin({ right: 40 })
      }
      .width('100%')
      .height(56)
      . backgroundColor(Color.White)

      Column() {
        TextInput({ placeholder: '手机号或邮箱', text: this.account })
          .width('100%')
          .height(48)
          .fontSize(16)
          .backgroundColor('#f5f5f5')
          .borderRadius(8)
          .margin({ bottom: 16 })
          .onChange((value: string) => {
            this.account = value;
          })

        TextInput({ placeholder: '密码', text: this.password })
          .width('100%')
          .height(48)
          .fontSize(16)
          .type(InputType.Password)
          .backgroundColor('#f5f5f5')
          .borderRadius(8)
          .margin({ bottom: 24 })
          .onChange((value: string) => {
            this.password = value;
          })

        Button(this.isLoading ? '登录中...' : '登录')
          .width('100%')
          .height(48)
          .fontSize(16)
          .fontColor(Color.White)
          .backgroundColor('#4a90d9')
          .borderRadius(24)
          .enabled(!this.isLoading)
          .onClick(() => {
            this.handleLogin();
          })
      }
      .width('90%')
      .padding(24)
      .margin({ top: 40 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f8f9fa')
  }

  private async handleLogin(): Promise<void> {
    if (!this.account.trim()) {
      promptAction.showToast({ message: '请输入手机号或邮箱', duration: 2000 });
      return;
    }
    if (!this.password) {
      promptAction.showToast({ message: '请输入密码', duration: 2000 });
      return;
    }

    this.isLoading = true;
    const req: LoginRequest = { account: this.account.trim(), password: this.password };

    try {
      const res: ApiResponse<UserInfo> = await ApiService.login(req);
      if (res.code === 200 && res.data) {
        const user = res.data as UserInfo;
        if (this.isAdmin && user.role !== 'ADMIN') {
          promptAction.showToast({ message: '请使用普通用户入口登录', duration: 2000 });
          return;
        }
        if (!this.isAdmin && user.role === 'ADMIN') {
          promptAction.showToast({ message: '请使用管理员账号登录', duration: 2000 });
          return;
        }
        promptAction.showToast({ message: '登录成功', duration: 2000 });
        router.replaceUrl({ url: 'pages/Index', params: { user: user } });
      } else {
        promptAction.showToast({ message: res.message ?? '登录失败', duration: 2000 });
      }
    } catch (err) {
      promptAction.showToast({ message: '网络异常，请检查连接', duration: 2000 });
    } finally {
      this.isLoading = false;
    }
  }
}
