import router from '@ohos.router';
import { promptAction } from '@kit.ArkUI';
import { ApiService } from '../services/ApiService';
import type { ActivityInfo, ApiResponse } from '../common/types/ActivityTypes';
import type { ApiResponse as ApiRes } from '../common/types/UserTypes';
import type { UserInfo } from '../common/types/UserTypes';

/**
 * 校园活动列表页
 */
@Entry
@Component
export struct ActivityListPage {
  @State private activities: ActivityInfo[] = [];
  @State private isLoading: boolean = true;
  private user: UserInfo | null = null;

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, UserInfo>;
    this.user = params?.['user'] ?? null;
    this.loadActivities();
  }

  private async loadActivities(): Promise<void> {
    this.isLoading = true;
    try {
      const res: ApiRes<ActivityInfo[]> = await ApiService.getActivities(this.user?.id);
      if (res.code === 200 && res.data) {
        this.activities = res.data as ActivityInfo[];
      }
    } catch (err) {
      promptAction.showToast({ message: '加载失败', duration: 2000 });
    } finally {
      this.isLoading = false;
    }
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

        Text('校园活动')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1a1a2e')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
          .margin({ right: 16 })

        if (this.user?.role === 'ADMIN') {
          Text('发布')
            .fontSize(14)
            .fontColor('#4a90d9')
            .onClick(() => {
              router.pushUrl({ url: 'pages/CreateActivityPage', params: { user: this.user } });
            })
            .margin({ right: 16 })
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
      } else if (this.activities.length === 0) {
        Column() {
          Text('暂无活动')
            .fontSize(14)
            .fontColor('#6c757d')
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        List() {
          ForEach(this.activities, (item: ActivityInfo) => {
            ListItem() {
              Row() {
                if (item.imageUrl && item.imageUrl.length > 0) {
                  Image(item.imageUrl)
                    .width(80)
                    .height(80)
                    .borderRadius(8)
                    .objectFit(ImageFit.Cover)
                    .alt($r('app.media.layered_image'))
                    .margin({ right: 12 })
                }
                Column() {
                  Text(item.title)
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#1a1a2e')
                    .maxLines(2)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                  Text(`${item.participantCount} 人参加`)
                    .fontSize(12)
                    .fontColor('#6c757d')
                    .margin({ top: 4 })
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
              }
              .width('100%')
              .padding(16)
              .backgroundColor(Color.White)
              .borderRadius(8)
              .margin({ left: 16, right: 16, bottom: 12 })
              .onClick(() => {
                router.pushUrl({
                  url: 'pages/ActivityDetailPage',
                  params: { activityId: item.id, user: this.user }
                });
              })
            }
          }, (item: ActivityInfo) => item.id.toString())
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

  onPageShow(): void {
    this.loadActivities();
  }
}
