import router from '@ohos.router';
import { promptAction } from '@kit.ArkUI';
import type { UserInfo } from '../common/types/UserTypes';
import { ActivityListTab } from '../components/ActivityListTab';
import { HelpListTab } from '../components/HelpListTab';
import { ProfileTab } from '../components/ProfileTab';

/**
 * 首页 - 登录成功后展示，Tab 切换校园活动与求助信息
 */
@Entry
@Component
struct Index {
  @State userName: string = '';
  @State userRole: string = '';
  @State user: UserInfo | null = null;
  @State currentTabIndex: number = 0;
  @State listRefreshKey: number = 0;
  private refreshTimer: number = -1;

  aboutToAppear(): void {
    AppStorage.setOrCreate('activityListVersion', 0);
    const params = router.getParams() as Record<string, UserInfo>;
    const u = params?.['user'];
    if (u) {
      this.userName = u.name;
      this.userRole = u.role === 'ADMIN' ? '管理员' : '普通用户';
      this.user = u;
    }
    this.refreshTimer = setInterval((): void => {
      const need = AppStorage.get<boolean>('needRefreshActivities');
      if (need === true) {
        AppStorage.setOrCreate('needRefreshActivities', false);
        this.listRefreshKey++;
      }
    }, 100);
  }

  aboutToDisappear(): void {
    if (this.refreshTimer >= 0) {
      clearInterval(this.refreshTimer);
      this.refreshTimer = -1;
    }
  }

  private showExitConfirm(): void {
    promptAction.showDialog({
      title: '退出登录',
      message: '是否退出应用？',
      buttons: [
        { text: '取消', color: '#6c757d' },
        { text: '确定', color: '#4a90d9' }
      ]
    }).then((result) => {
      if (result.index === 1) {
        router.replaceUrl({ url: 'pages/WelcomePage' });
      }
    });
  }

  build() {
    Column() {
      Row() {
        Text('智慧校园微平台')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1a1a2e')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text('退出')
          .fontSize(14)
          .fontColor('#4a90d9')
          .onClick(() => {
            this.showExitConfirm();
          })
          .margin({ right: 16 })
      }
      .width('100%')
      .height(56)
      .backgroundColor(Color.White)

      Row() {
        Text(`欢迎，${this.userName || '用户'}`)
          .fontSize(14)
          .fontColor('#6c757d')
        Text(` · ${this.userRole || '普通用户'}`)
          .fontSize(14)
          .fontColor('#6c757d')
      }
      .width('100%')
      .padding({ left: 16, top: 8, bottom: 4 })
      .backgroundColor('#f8f9fa')

      Tabs({ barPosition: BarPosition.End, index: this.currentTabIndex }) {
        TabContent() {
          ActivityListTab({ user: this.user, refreshKey: this.listRefreshKey })
        }
        .key(`activity_${this.listRefreshKey}`)
        .tabBar('校园活动')

        TabContent() {
          HelpListTab({ user: this.user })
        }
        .key(`help_${this.listRefreshKey}`)
        .tabBar('求助信息')

        TabContent() {
          ProfileTab({ user: this.user })
        }
        .key(`profile_${this.listRefreshKey}`)
        .tabBar('个人主页')
      }
      .width('100%')
      .layoutWeight(1)
      .barMode(BarMode.Fixed)
      .barHeight(52)
      .barBackgroundColor('#e8ecf0')
      .borderRadius({ topLeft: 24, topRight: 24 })
      .animationDuration(200)
      .onChange((index: number) => {
        this.currentTabIndex = index;
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f8f9fa')
  }

  onPageShow(): void {
    this.listRefreshKey++;
  }
}
