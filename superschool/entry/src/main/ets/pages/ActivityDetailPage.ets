import router from '@ohos.router';
import { promptAction } from '@kit.ArkUI';
import { ApiService } from '../services/ApiService';
import type { ActivityInfo, JoinCancelResult } from '../common/types/ActivityTypes';
import type { ApiResponse } from '../common/types/UserTypes';
import type { UserInfo } from '../common/types/UserTypes';

/**
 * 活动详情页 - 可参加/取消参加，显示人数
 */
@Entry
@Component
struct ActivityDetailPage {
  @State private activity: ActivityInfo | null = null;
  @State private isLoading: boolean = true;
  @State private isActioning: boolean = false;
  private activityId: number = 0;
  private user: UserInfo | null = null;

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, number | UserInfo>;
    this.activityId = (params?.['activityId'] as number) ?? 0;
    this.user = params?.['user'] as UserInfo ?? null;
    this.loadActivity();
  }

  onPageShow(): void {
    this.loadActivity();
  }

  private async loadActivity(): Promise<void> {
    this.isLoading = true;
    try {
      const res: ApiResponse<ActivityInfo> = await ApiService.getActivity(this.activityId, this.user?.id);
      if (res.code === 200 && res.data) {
        this.activity = res.data as ActivityInfo;
      }
    } catch (err) {
      promptAction.showToast({ message: '加载失败', duration: 2000 });
    } finally {
      this.isLoading = false;
    }
  }

  private async handleJoin(): Promise<void> {
    if (!this.user?.id) {
      promptAction.showToast({ message: '请先登录', duration: 2000 });
      return;
    }
    this.isActioning = true;
    try {
      const res = await ApiService.joinActivity(this.activityId, this.user.id);
      if (res.code === 200) {
        promptAction.showToast({ message: '参加成功', duration: 2000 });
        AppStorage.setOrCreate('needRefreshActivities', true);
        const ver = (AppStorage.get('activityListVersion') as number) ?? 0;
        AppStorage.setOrCreate('activityListVersion', ver + 1);
        const data = res.data as JoinCancelResult | undefined;
        const newCount = data?.participantCount;
        if (this.activity != null && typeof newCount === 'number') {
          const a = this.activity;
          this.activity = {
            id: a.id,
            title: a.title,
            content: a.content,
            imageUrl: a.imageUrl,
            creatorId: a.creatorId,
            creatorName: a.creatorName,
            createTime: a.createTime,
            participantCount: newCount,
            joined: true
          };
        } else {
          this.loadActivity();
        }
      } else {
        promptAction.showToast({ message: res.message ?? '操作失败', duration: 2000 });
      }
    } catch (err) {
      promptAction.showToast({ message: '网络异常', duration: 2000 });
    } finally {
      this.isActioning = false;
    }
  }

  private async handleCancel(): Promise<void> {
    if (!this.user?.id) return;
    this.isActioning = true;
    try {
      const res = await ApiService.cancelActivity(this.activityId, this.user.id);
      if (res.code === 200) {
        promptAction.showToast({ message: '已取消参加', duration: 2000 });
        AppStorage.setOrCreate('needRefreshActivities', true);
        const ver = (AppStorage.get('activityListVersion') as number) ?? 0;
        AppStorage.setOrCreate('activityListVersion', ver + 1);
        const data = res.data as JoinCancelResult | undefined;
        const newCount = data?.participantCount;
        if (this.activity != null && typeof newCount === 'number') {
          const a = this.activity;
          this.activity = {
            id: a.id,
            title: a.title,
            content: a.content,
            imageUrl: a.imageUrl,
            creatorId: a.creatorId,
            creatorName: a.creatorName,
            createTime: a.createTime,
            participantCount: newCount,
            joined: false
          };
        } else {
          this.loadActivity();
        }
      }
    } catch (err) {
      promptAction.showToast({ message: '网络异常', duration: 2000 });
    } finally {
      this.isActioning = false;
    }
  }

  private showDeleteActivityDialog(): void {
    promptAction.showDialog({
      title: '确认删除',
      message: '确定要删除该活动吗？删除后无法恢复。',
      buttons: [
        { text: '取消', color: '#6c757d' },
        { text: '删除', color: '#dc3545' }
      ]
    }).then((result) => {
      if (result.index === 1) {
        this.handleDeleteActivity();
      }
    });
  }

  private async handleDeleteActivity(): Promise<void> {
    if (!this.user?.id || this.user.role !== 'ADMIN') return;
    try {
      const res = await ApiService.deleteActivity(this.activityId, this.user.id);
      if (res.code === 200) {
        promptAction.showToast({ message: '已删除', duration: 2000 });
        AppStorage.setOrCreate('needRefreshActivities', true);
        const ver = (AppStorage.get('activityListVersion') as number) ?? 0;
        AppStorage.setOrCreate('activityListVersion', ver + 1);
        router.back();
      } else {
        promptAction.showToast({ message: res.message ?? '删除失败', duration: 2000 });
      }
    } catch (_err) {
      promptAction.showToast({ message: '网络异常', duration: 2000 });
    }
  }

  @Builder
  deleteActivityMenuBuilder(): void {
    Menu() {
      MenuItem({ content: '删除活动' })
        .onClick(() => {
          this.showDeleteActivityDialog();
        })
    }
    .backgroundImage($r('app.media.background'))
    .backgroundImageSize(ImageSize.Cover)
  }

  build() {
    Column() {
      Row() {
        Text('←')
          .fontSize(24)
          .fontColor('#333333')
          .onClick((): void => {
            AppStorage.setOrCreate('needRefreshActivities', true);
            const ver = (AppStorage.get('activityListVersion') as number) ?? 0;
            AppStorage.setOrCreate('activityListVersion', ver + 1);
            router.back();
          })
          .margin({ left: 16 })

        Text('活动详情')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1a1a2e')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
          .margin({ right: 40 })

        if (this.user?.role === 'ADMIN') {
          Button('⋯')
            .fontSize(18)
            .fontColor('#333333')
            .backgroundColor(Color.Transparent)
            .width(40)
            .height(40)
            .bindMenu(this.deleteActivityMenuBuilder)
            .margin({ right: 8 })
        }
      }
      .width('100%')
      .height(56)
      .backgroundColor(Color.White)

      if (this.isLoading) {
        Column() {
          Text('加载中...')
            .fontSize(14)
            .fontColor('#6c757d')
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else if (this.activity) {
        Scroll() {
          Column() {
            if (this.activity.imageUrl && this.activity.imageUrl.length > 0) {
              Image(this.activity.imageUrl)
                .width('100%')
                .height(200)
                .objectFit(ImageFit.Cover)
                .alt($r('app.media.layered_image'))
                .borderRadius({ topLeft: 0, topRight: 0, bottomLeft: 12, bottomRight: 12 })
            }
            Column() {
              Text(this.activity.title)
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor('#1a1a2e')
                .width('100%')
                .margin({ top: 16, bottom: 8 })

              Row() {
                Text(`发布人：${this.activity.creatorName ?? ''}`)
                  .fontSize(12)
                  .fontColor('#6c757d')
                Text(`  ·  ${this.activity.participantCount} 人参加`)
                  .fontSize(12)
                  .fontColor('#6c757d')
              }
              .width('100%')
              .margin({ bottom: 16 })

              if (this.activity.content && this.activity.content.length > 0) {
                Text(this.activity.content)
                  .fontSize(14)
                  .fontColor('#333333')
                  .width('100%')
                  .lineHeight(22)
              }

              if (this.user && this.user.role === 'USER') {
                Button(this.activity.joined ? '取消参加' : '参加活动')
                  .width('100%')
                  .height(44)
                  .fontSize(16)
                  .fontColor(this.activity.joined ? '#6c757d' : Color.White)
                  .backgroundColor(this.activity.joined ? '#e9ecef' : '#4a90d9')
                  .borderRadius(22)
                  .margin({ top: 24 })
                  .enabled(!this.isActioning)
                  .onClick(() => {
                    if (this.activity?.joined) {
                      this.handleCancel();
                    } else {
                      this.handleJoin();
                    }
                  })
              }
            }
            .width('100%')
            .padding(16)
            .backgroundColor(Color.White)
            .borderRadius(12)
            .margin(16)
          }
        }
        .width('100%')
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f8f9fa')
  }
}
