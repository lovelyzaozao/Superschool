import router from '@ohos.router';
import { promptAction } from '@kit.ArkUI';
import { ApiService } from '../services/ApiService';
import type { ActivityInfo } from '../common/types/ActivityTypes';
import type { ApiResponse } from '../common/types/UserTypes';
import type { UserInfo } from '../common/types/UserTypes';

/** 轮播图索引数组（五张） */
const BANNER_INDEXES: number[] = [0, 1, 2, 3, 4];

/**
 * 校园活动列表 Tab 内容组件
 */
@Component
export struct ActivityListTab {
  @Prop user: UserInfo | null = null;
  @Prop refreshKey: number = 0;
  @StorageLink('needRefreshActivities') needRefreshActivities: boolean = false;
  @StorageLink('activityListVersion') activityListVersion: number = 0;
  @State private activities: ActivityInfo[] = [];
  @State private isLoading: boolean = true;
  @State private isRefreshing: boolean = false;
  @State private currentBannerIndex: number = 0;
  private lastRefreshKey: number = -1;
  private lastActivityListVersion: number = -1;

  aboutToAppear(): void {
    this.loadActivities();
    this.lastRefreshKey = this.refreshKey;
    this.lastActivityListVersion = this.activityListVersion;
    if (this.needRefreshActivities) {
      this.needRefreshActivities = false;
      this.loadActivities();
    }
  }

  aboutToUpdate(): void {
    if (this.needRefreshActivities) {
      this.needRefreshActivities = false;
      this.loadActivities();
    }
    if (this.activityListVersion !== this.lastActivityListVersion) {
      this.lastActivityListVersion = this.activityListVersion;
      this.loadActivities();
    }
    if (this.refreshKey !== this.lastRefreshKey) {
      this.lastRefreshKey = this.refreshKey;
      this.loadActivities();
    }
  }

  async loadActivities(isPullRefresh: boolean = false): Promise<void> {
    if (!isPullRefresh) {
      this.isLoading = true;
    }
    try {
      const res: ApiResponse<ActivityInfo[]> = await ApiService.getActivities(this.user?.id);
      if (res.code === 200 && res.data) {
        this.activities = res.data as ActivityInfo[];
      }
    } catch (_err) {
      promptAction.showToast({ message: '加载失败', duration: 2000 });
    } finally {
      this.isLoading = false;
      if (isPullRefresh) {
        this.isRefreshing = false;
      }
    }
  }

  @Builder
  buildBannerSlide(_index: number) {
    Image($r('app.media.background'))
      .width('100%')
      .height('100%')
      .objectFit(ImageFit.Cover)
      .borderRadius(8)
  }

  build() {
    Column() {
      Column() {
        Swiper() {
          ForEach(BANNER_INDEXES, (index: number) => {
            this.buildBannerSlide(index);
          }, (index: number) => index.toString())
        }
        .width('100%')
        .height('100%')
        .itemSpace(0)
        .displayCount(1)
        .curve(Curve.Linear)
        .indicator(false)
        .loop(true)
        .duration(300)
        .vertical(false)
        .autoPlay(true)
        .interval(3000)
        .onChange((index: number) => {
          this.currentBannerIndex = index;
        })

        Row() {
          ForEach(BANNER_INDEXES, (index: number) => {
            Circle()
              .width(index === this.currentBannerIndex ? 8 : 6)
              .height(index === this.currentBannerIndex ? 8 : 6)
              .fill(index === this.currentBannerIndex ? '#4a90d9' : '#c0c0c0')
              .margin({ left: 4, right: 4 })
          }, (index: number) => index.toString())
        }
        .margin({ top: 8 })
      }
      .width('100%')
      .height('25%')
      .margin({ left: 16, right: 16, top: 12, bottom: 8 })

      Row() {
        Text('校园活动')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#1a1a2e')
          .layoutWeight(1)

        if (this.user?.role === 'ADMIN') {
          Text('发布')
            .fontSize(14)
            .fontColor('#4a90d9')
            .onClick(() => {
              router.pushUrl({ url: 'pages/CreateActivityPage', params: { user: this.user } });
            })
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 12 })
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
        Refresh({ refreshing: this.isRefreshing }) {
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
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
              }
              .width('100%')
              .padding(16)
              .backgroundImage((item.imageUrl != null && item.imageUrl.length > 0) ? item.imageUrl : $r('app.media.background'))
              .backgroundImageSize(ImageSize.Cover)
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
        .scrollBar(BarState.Auto)
        .scrollBarWidth(6)
        .edgeEffect(EdgeEffect.Spring)
        }
        .layoutWeight(1)
        .onRefreshing(() => {
          this.isRefreshing = true;
          this.loadActivities(true);
        })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f8f9fa')
  }
}
