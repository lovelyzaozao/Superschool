import router from '@ohos.router';
import { promptAction } from '@kit.ArkUI';
import { ApiService } from '../services/ApiService';
import type { HelpInfo } from '../common/types/HelpTypes';
import type { ApiResponse } from '../common/types/UserTypes';
import type { UserInfo } from '../common/types/UserTypes';

/**
 * 求助信息列表 Tab 内容组件
 */
@Component
export struct HelpListTab {
  @Prop user: UserInfo | null = null;
  @State private helps: HelpInfo[] = [];
  @State private searchKeyword: string = '';
  @State private isLoading: boolean = true;
  @State private isRefreshing: boolean = false;

  /** 根据搜索关键词过滤列表（按标题匹配） */
  private getDisplayHelps(): HelpInfo[] {
    const kw = this.searchKeyword.trim().toLowerCase();
    if (kw.length === 0) {
      return this.helps;
    }
    return this.helps.filter((item: HelpInfo) =>
      (item.title ?? '').toLowerCase().includes(kw)
    );
  }

  aboutToAppear(): void {
    this.loadHelps();
  }

  async loadHelps(isPullRefresh: boolean = false): Promise<void> {
    if (!isPullRefresh) {
      this.isLoading = true;
    }
    try {
      const userId: number | undefined = this.user?.id;
      const res: ApiResponse<HelpInfo[]> = await ApiService.getHelps(undefined, userId);
      if (res.code === 200 && res.data) {
        this.helps = res.data as HelpInfo[];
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

  build() {
    Column() {
      Row() {
        Text('求助信息')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#1a1a2e')
          .layoutWeight(1)

        Text('发布')
          .fontSize(14)
          .fontColor('#4a90d9')
          .onClick(() => {
            router.pushUrl({ url: 'pages/CreateHelpPage', params: { user: this.user } });
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 8 })
      .backgroundColor(Color.White)

      TextInput({ placeholder: '搜索求助标题', text: this.searchKeyword })
        .width('100%')
        .height(40)
        .fontSize(14)
        .backgroundColor('#f0f0f0')
        .borderRadius(20)
        .padding({ left: 16, right: 16 })
        .margin({ left: 16, right: 16, top: 0, bottom: 12 })
        .placeholderColor('#999999')
        .onChange((value: string) => {
          this.searchKeyword = value;
        })

      if (this.isLoading) {
        Column() {
          Text('加载中...')
            .fontSize(14)
            .fontColor('#6c757d')
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else if (this.helps.length === 0) {
        Column() {
          Text('暂无求助信息')
            .fontSize(14)
            .fontColor('#6c757d')
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else if (this.getDisplayHelps().length === 0) {
        Column() {
          Text(this.searchKeyword.trim().length > 0 ? ('未找到与 ' + this.searchKeyword + ' 相关的求助') : '暂无求助信息')
            .fontSize(14)
            .fontColor('#6c757d')
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Refresh({ refreshing: this.isRefreshing }) {
          List() {
            ForEach(this.getDisplayHelps(), (item: HelpInfo) => {
              ListItem() {
                Column() {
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
                      Text(`${item.commentCount} 条留言`)
                        .fontSize(12)
                        .fontColor('#6c757d')
                        .margin({ top: 4 })
                    }
                    .alignItems(HorizontalAlign.Start)
                    .layoutWeight(1)
                  }
                  .width('100%')
                  .padding({ left: 16, right: 16, top: 16, bottom: 8 })
                  .onClick(() => {
                    router.pushUrl({
                      url: 'pages/HelpDetailPage',
                      params: { helpId: item.id, user: this.user }
                    });
                  })
                }
                .width('100%')
                .alignItems(HorizontalAlign.Start)
                .backgroundColor(Color.White)
                .borderRadius(8)
                .margin({ left: 16, right: 16, bottom: 12 })
              }
            }, (item: HelpInfo) => item.id.toString())
          }
          .width('100%')
          .layoutWeight(1)
          .scrollBar(BarState.Auto)
          .scrollBarWidth(6)
          .edgeEffect(EdgeEffect.Spring)
        }
        .onRefreshing(() => {
          this.isRefreshing = true;
          this.loadHelps(true);
        })
        .layoutWeight(1)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f8f9fa')
  }
}
