import router from '@ohos.router';
import { promptAction } from '@kit.ArkUI';
import { ApiService } from '../services/ApiService';
import type { ApiResponse, RegisterRequest, UserInfo } from '../common/types/UserTypes';

/**
 * 注册页 - 姓名、年龄、出生年月、手机号、邮箱、密码
 */
@Entry
@Component
export struct RegisterPage {
  @State private name: string = '';
  @State private age: string = '';
  @State private birthDate: string = '';
  @State private phone: string = '';
  @State private email: string = '';
  @State private password: string = '';
  @State private confirmPassword: string = '';
  @State private isLoading: boolean = false;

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

        Text('用户注册')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1a1a2e')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
          .margin({ right: 40 })
      }
      .width('100%')
      .height(56)
      .backgroundColor(Color.White)

      Scroll() {
        Column() {
          this.buildInput('姓名', this.name, (v: string) => { this.name = v; });
          this.buildInput('年龄', this.age, (v: string) => { this.age = v; }, InputType.Number);
          this.buildBirthDatePicker();
          this.buildInput('手机号', this.phone, (v: string) => { this.phone = v; });
          this.buildInput('邮箱', this.email, (v: string) => { this.email = v; });
          this.buildInput('密码', this.password, (v: string) => { this.password = v; }, InputType.Password);
          this.buildInput('确认密码', this.confirmPassword, (v: string) => { this.confirmPassword = v; }, InputType.Password);

          Button(this.isLoading ? '注册中...' : '注册')
            .width('100%')
            .height(48)
            .fontSize(16)
            .fontColor(Color.White)
            .backgroundColor('#4a90d9')
            .borderRadius(24)
            .margin({ top: 24 })
            .enabled(!this.isLoading)
            .onClick(() => {
              this.handleRegister();
            })
        }
        .width('90%')
        .padding(24)
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f8f9fa')
  }

  @Builder
  buildBirthDatePicker() {
    Column() {
      Text('出生年月')
        .fontSize(14)
        .fontColor('#6c757d')
        .margin({ bottom: 4 })

      Row() {
        Text(this.birthDate || '请选择出生日期')
          .fontSize(16)
          .fontColor(this.birthDate ? '#1a1a2e' : '#999999')
          .layoutWeight(1)
        Text('选择')
          .fontSize(14)
          .fontColor('#4a90d9')
      }
      .width('100%')
      .height(44)
      .padding({ left: 12, right: 12 })
      .backgroundColor('#f5f5f5')
      .borderRadius(8)
      .margin({ bottom: 16 })
      .onClick(() => {
        this.showDatePicker();
      })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  private getSelectedDate(): Date {
    if (!this.birthDate.trim()) {
      const d = new Date();
      d.setFullYear(d.getFullYear() - 18);
      return d;
    }
    const parts = this.birthDate.split('-').map((s: string) => parseInt(s, 10));
    if (parts.length >= 3 && !isNaN(parts[0]) && !isNaN(parts[1]) && !isNaN(parts[2])) {
      return new Date(parts[0], parts[1] - 1, parts[2]);
    }
    const d = new Date();
    d.setFullYear(d.getFullYear() - 18);
    return d;
  }

  private showDatePicker(): void {
    DatePickerDialog.show({
      start: new Date(1950, 0, 1),
      end: new Date(),
      selected: this.getSelectedDate(),
      lunar: false,
      onAccept: (value: DatePickerResult) => {
        const year = value.year ?? new Date().getFullYear();
        const month = ((value.month ?? 0) + 1).toString().padStart(2, '0');
        const day = (value.day ?? 1).toString().padStart(2, '0');
        this.birthDate = `${year}-${month}-${day}`;
      }
    });
  }

  @Builder
  buildInput(label: string, value: string, onChange: (v: string) => void, type: InputType = InputType.Normal) {
    Column() {
      Text(label)
        .fontSize(14)
        .fontColor('#6c757d')
        .margin({ bottom: 4 })

      TextInput({ placeholder: label, text: value })
        .width('100%')
        .height(44)
        .fontSize(16)
        .type(type)
        .backgroundColor('#f5f5f5')
        .borderRadius(8)
        .margin({ bottom: 16 })
        .onChange(onChange)
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  private async handleRegister(): Promise<void> {
    if (!this.name.trim()) {
      promptAction.showToast({ message: '请输入姓名', duration: 2000 });
      return;
    }
    if (!this.phone.trim()) {
      promptAction.showToast({ message: '请输入手机号', duration: 2000 });
      return;
    }
    if (!/^1[3-9]\d{9}$/.test(this.phone)) {
      promptAction.showToast({ message: '手机号格式不正确', duration: 2000 });
      return;
    }
    if (!this.email.trim()) {
      promptAction.showToast({ message: '请输入邮箱', duration: 2000 });
      return;
    }
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(this.email)) {
      promptAction.showToast({ message: '邮箱格式不正确', duration: 2000 });
      return;
    }
    if (!this.password || this.password.length < 6) {
      promptAction.showToast({ message: '密码至少6位', duration: 2000 });
      return;
    }
    if (this.password !== this.confirmPassword) {
      promptAction.showToast({ message: '两次密码不一致', duration: 2000 });
      return;
    }

    this.isLoading = true;
    const req: RegisterRequest = {
      name: this.name.trim(),
      phone: this.phone.trim(),
      email: this.email.trim(),
      password: this.password,
      role: 'USER'
    };
    if (this.age.trim()) {
      const ageNum = parseInt(this.age, 10);
      if (!isNaN(ageNum) && ageNum > 0) {
        req.age = ageNum;
      }
    }
    if (this.birthDate.trim()) {
      req.birthDate = this.birthDate.trim();
    }

    try {
      const res: ApiResponse<UserInfo> = await ApiService.register(req);
      if (res.code === 200) {
        promptAction.showToast({ message: '注册成功', duration: 2000 });
        router.replaceUrl({ url: 'pages/Index', params: { user: res.data } });
      } else {
        promptAction.showToast({ message: res.message ?? '注册失败', duration: 2000 });
      }
    } catch (err) {
      promptAction.showToast({ message: '网络异常，请检查连接', duration: 2000 });
    } finally {
      this.isLoading = false;
    }
  }
}
