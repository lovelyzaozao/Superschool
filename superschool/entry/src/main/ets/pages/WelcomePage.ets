import router from '@ohos.router';

/**
 * 欢迎页 - 选择登录或注册
 */
@Entry
@Component
export struct WelcomePage {
  build() {
    Column() {
      Text('智慧校园')
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1a1a2e')
        .margin({ top: 80, bottom: 8 })

      Text('Super School')
        .fontSize(14)
        .fontColor('#6c757d')
        .margin({ bottom: 60 })

      Image($r('app.media.layered_image'))
        .width(120)
        .height(120)
        .margin({ bottom: 80 })
        .opacity(0.9)

      Column() {
        Button('用户登录')
          .width('80%')
          .height(48)
          .fontSize(16)
          .fontColor(Color.White)
          .backgroundColor('#4a90d9')
          .borderRadius(24)
          .margin({ bottom: 16 })
          .onClick(() => {
            router.pushUrl({ url: 'pages/LoginPage', params: { isAdmin: false } });
          })

        Button('管理员登录')
          .width('80%')
          .height(48)
          .fontSize(16)
          .fontColor('#4a90d9')
          .backgroundColor(Color.Transparent)
          .border({ width: 1, color: '#4a90d9', radius: 24 })
          .borderRadius(24)
          .margin({ bottom: 24 })
          .onClick(() => {
            router.pushUrl({ url: 'pages/LoginPage', params: { isAdmin: true } });
          })

        Row() {
          Text('还没有账号？')
            .fontSize(14)
            .fontColor('#6c757d')
          Text('立即注册')
            .fontSize(14)
            .fontColor('#4a90d9')
            .fontWeight(FontWeight.Medium)
            .onClick(() => {
              router.pushUrl({ url: 'pages/RegisterPage' });
            })
        }
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f8f9fa')
  }
}
