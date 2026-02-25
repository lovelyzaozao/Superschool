import router from '@ohos.router';
import { promptAction } from '@kit.ArkUI';
import { ApiService } from '../services/ApiService';
import type { HelpInfo, HelpComment } from '../common/types/HelpTypes';
import type { ApiResponse } from '../common/types/UserTypes';
import type { UserInfo } from '../common/types/UserTypes';

/**
 * 求助信息详情页 - 含评论区
 */
@Entry
@Component
export struct HelpDetailPage {
  @State private help: HelpInfo | null = null;
  @State private comments: HelpComment[] = [];
  @State private isLoading: boolean = true;
  @State private commentInput: string = '';
  @State private isSubmitting: boolean = false;
  @State private menuCommentId: number = 0;
  private helpId: number = 0;
  private user: UserInfo | null = null;

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, number | UserInfo>;
    this.helpId = (params?.['helpId'] as number) ?? 0;
    this.user = params?.['user'] as UserInfo ?? null;
    this.loadHelp();
    this.loadComments();
  }

  private async loadHelp(): Promise<void> {
    try {
      const userId: number | undefined = this.user?.id;
      const res: ApiResponse<HelpInfo> = await ApiService.getHelp(this.helpId, userId);
      if (res.code === 200 && res.data) {
        this.help = res.data as HelpInfo;
      }
    } catch (_err) {
      promptAction.showToast({ message: '加载失败', duration: 2000 });
    } finally {
      this.isLoading = false;
    }
  }

  private async loadComments(): Promise<void> {
    try {
      const res: ApiResponse<HelpComment[]> = await ApiService.getHelpComments(this.helpId);
      if (res.code === 200 && res.data) {
        this.comments = res.data as HelpComment[];
      }
    } catch (_err) {
      this.comments = [];
    }
  }

  private canDeleteComment(item: HelpComment): boolean {
    if (!this.user?.id) return false;
    if (this.user.role === 'ADMIN') return true;
    return item.userId === this.user.id;
  }

  private async handleDeleteComment(commentId: number): Promise<void> {
    if (!this.user?.id) return;
    try {
      const res = await ApiService.deleteHelpComment(this.helpId, commentId, this.user.id);
      if (res.code === 200) {
        promptAction.showToast({ message: '已删除', duration: 2000 });
        this.loadComments();
        this.loadHelp();
      } else {
        promptAction.showToast({ message: res.message ?? '删除失败', duration: 2000 });
      }
    } catch (_err) {
      promptAction.showToast({ message: '网络异常', duration: 2000 });
    }
  }

  private async handleDeleteHelp(): Promise<void> {
    if (!this.user?.id || this.user.role !== 'ADMIN') return;
    try {
      const res = await ApiService.deleteHelp(this.helpId, this.user.id);
      if (res.code === 200) {
        promptAction.showToast({ message: '已删除', duration: 2000 });
        router.back();
      } else {
        promptAction.showToast({ message: res.message ?? '删除失败', duration: 2000 });
      }
    } catch (_err) {
      promptAction.showToast({ message: '网络异常', duration: 2000 });
    }
  }

  @Builder
  deleteHelpMenuBuilder(): void {
    Menu() {
      MenuItem({ content: '删除求助' })
        .onClick(() => {
          promptAction.showDialog({
            title: '确认删除',
            message: '确定要删除这条求助信息吗？删除后无法恢复。',
            buttons: [
              { text: '取消', color: '#6c757d' },
              { text: '删除', color: '#dc3545' }
            ]
          }).then((result) => {
            if (result.index === 1) {
              this.handleDeleteHelp();
            }
          });
        })
    }
    .backgroundImage($r('app.media.background'))
    .backgroundImageSize(ImageSize.Cover)
  }

  @Builder
  deleteCommentMenuBuilder(): void {
    Menu() {
      MenuItem({ content: '删除评论' })
        .onClick(() => {
          const commentId = this.menuCommentId;
          promptAction.showDialog({
            title: '确认删除',
            message: '确定要删除这条评论吗？',
            buttons: [
              { text: '取消', color: '#6c757d' },
              { text: '删除', color: '#dc3545' }
            ]
          }).then((result) => {
            if (result.index === 1) {
              this.handleDeleteComment(commentId);
            }
          });
        })
    }
    .backgroundImage($r('app.media.background'))
    .backgroundImageSize(ImageSize.Cover)
  }

  private async handleSubmitComment(): Promise<void> {
    const content = this.commentInput.trim();
    if (content.length === 0) {
      promptAction.showToast({ message: '请输入留言内容', duration: 2000 });
      return;
    }
    if (!this.user?.id) {
      promptAction.showToast({ message: '请先登录', duration: 2000 });
      return;
    }
    this.isSubmitting = true;
    try {
      const res = await ApiService.addHelpComment({
        helpId: this.helpId,
        userId: this.user.id,
        content: content
      });
      if (res.code === 200) {
        this.commentInput = '';
        promptAction.showToast({ message: '留言成功', duration: 2000 });
        this.loadComments();
        this.loadHelp();
      } else {
        promptAction.showToast({ message: res.message ?? '留言失败', duration: 2000 });
      }
    } catch (_err) {
      promptAction.showToast({ message: '网络异常', duration: 2000 });
    } finally {
      this.isSubmitting = false;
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

        Text('求助详情')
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
            .bindMenu(this.deleteHelpMenuBuilder)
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
      } else if (this.help) {
        Column() {
          Scroll() {
            Column() {
              if (this.help.imageUrl && this.help.imageUrl.length > 0) {
                Image(this.help.imageUrl)
                  .width('100%')
                  .height(200)
                  .objectFit(ImageFit.Cover)
                  .alt($r('app.media.layered_image'))
                  .borderRadius({ topLeft: 0, topRight: 0, bottomLeft: 12, bottomRight: 12 })
              }
              Column() {
                Text(this.help.title)
                  .fontSize(20)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#1a1a2e')
                  .width('100%')
                  .margin({ top: 16, bottom: 8 })

                Row() {
                  Text(`发布人：${this.help.creatorName ?? ''}`)
                    .fontSize(12)
                    .fontColor('#6c757d')
                  Text(`  ·  ${this.help.commentCount} 条留言`)
                    .fontSize(12)
                    .fontColor('#6c757d')
                }
                .width('100%')
                .margin({ bottom: 16 })

                if (this.help.content && this.help.content.length > 0) {
                  Text(this.help.content)
                    .fontSize(14)
                    .fontColor('#333333')
                    .width('100%')
                    .lineHeight(22)
                }

                Row() {
                  Button(this.help.hasLiked ? `已点赞 ${this.help.likeCount ?? 0}` : `点赞 ${this.help.likeCount ?? 0}`)
                    .fontSize(14)
                    .fontColor('#333333')
                    .backgroundImage($r('app.media.background'))
                    .backgroundImageSize(ImageSize.Cover)
                    .padding({ left: 20, right: 20, top: 12, bottom: 12 })
                    .margin({ left: 16, right: 12, top: 20, bottom: 16 })
                    .onClick((): void => {
                      if (this.user == null) {
                        promptAction.showToast({ message: '请先登录', duration: 1500 });
                        return;
                      }
                      ApiService.likeHelp(this.helpId, this.user.id).then((res): void => {
                        if (res.code === 200 && res.data != null && this.help != null) {
                          const h = this.help;
                          this.help = {
                            id: h.id,
                            title: h.title,
                            content: h.content,
                            imageUrl: h.imageUrl,
                            creatorId: h.creatorId,
                            creatorName: h.creatorName,
                            createTime: h.createTime,
                            commentCount: h.commentCount,
                            likeCount: res.data.count,
                            favoriteCount: h.favoriteCount ?? 0,
                            shareCount: h.shareCount ?? 0,
                            hasLiked: res.data.liked,
                            hasFavorited: h.hasFavorited ?? false
                          };
                          promptAction.showToast({
                            message: res.data.liked ? '已点赞' : '已取消点赞',
                            duration: 1500
                          });
                        }
                      });
                    })
                  Button(this.help.hasFavorited ? `已收藏 ${this.help.favoriteCount ?? 0}` : `收藏 ${this.help.favoriteCount ?? 0}`)
                    .fontSize(14)
                    .fontColor('#333333')
                    .backgroundImage($r('app.media.background'))
                    .backgroundImageSize(ImageSize.Cover)
                    .padding({ left: 20, right: 20, top: 12, bottom: 12 })
                    .margin({ left: 12, right: 12, top: 20, bottom: 16 })
                    .onClick((): void => {
                      if (this.user == null) {
                        promptAction.showToast({ message: '请先登录', duration: 1500 });
                        return;
                      }
                      ApiService.favoriteHelp(this.helpId, this.user.id).then((res): void => {
                        if (res.code === 200 && res.data != null && this.help != null) {
                          const h = this.help;
                          this.help = {
                            id: h.id,
                            title: h.title,
                            content: h.content,
                            imageUrl: h.imageUrl,
                            creatorId: h.creatorId,
                            creatorName: h.creatorName,
                            createTime: h.createTime,
                            commentCount: h.commentCount,
                            likeCount: h.likeCount ?? 0,
                            favoriteCount: res.data.count,
                            shareCount: h.shareCount ?? 0,
                            hasLiked: h.hasLiked ?? false,
                            hasFavorited: res.data.favored
                          };
                          promptAction.showToast({
                            message: res.data.favored ? '已收藏' : '已取消收藏',
                            duration: 1500
                          });
                        }
                      });
                    })
                  Button(`转发 ${this.help.shareCount ?? 0}`)
                    .fontSize(14)
                    .fontColor('#333333')
                    .backgroundImage($r('app.media.background'))
                    .backgroundImageSize(ImageSize.Cover)
                    .padding({ left: 20, right: 20, top: 12, bottom: 12 })
                    .margin({ left: 12, right: 16, top: 20, bottom: 16 })
                    .onClick((): void => {
                      ApiService.shareHelp(this.helpId).then((res: ApiResponse<number>): void => {
                        if (res.code === 200 && typeof res.data === 'number' && this.help != null) {
                          const h = this.help;
                          this.help = {
                            id: h.id,
                            title: h.title,
                            content: h.content,
                            imageUrl: h.imageUrl,
                            creatorId: h.creatorId,
                            creatorName: h.creatorName,
                            createTime: h.createTime,
                            commentCount: h.commentCount,
                            likeCount: h.likeCount ?? 0,
                            favoriteCount: h.favoriteCount ?? 0,
                            shareCount: res.data
                          };
                          promptAction.showToast({ message: '已转发', duration: 1500 });
                        }
                      });
                    })
                }
                .width('100%')
                .justifyContent(FlexAlign.SpaceAround)
              }
              .width('100%')
              .padding(16)
              .backgroundColor(Color.White)
              .borderRadius(12)
              .margin({ left: 16, right: 16, top: 16 })

              Column() {
                Row() {
                  Text('评论区')
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#1a1a2e')
                  Text(`（${this.comments.length}）`)
                    .fontSize(14)
                    .fontColor('#6c757d')
                }
                .width('100%')
                .margin({ bottom: 12 })

                if (this.comments.length === 0) {
                  Text('暂无留言，快来抢沙发吧~')
                    .fontSize(14)
                    .fontColor('#adb5bd')
                    .width('100%')
                    .textAlign(TextAlign.Center)
                    .padding(24)
                } else {
                  ForEach(this.comments, (item: HelpComment) => {
                    Column() {
                      Row() {
                        Column() {
                          Row() {
                            Text(item.userName ?? '匿名')
                              .fontSize(14)
                              .fontWeight(FontWeight.Medium)
                              .fontColor('#4a90d9')
                            Text(` · ${item.createTime ?? ''}`)
                              .fontSize(12)
                              .fontColor('#adb5bd')
                          }
                          .width('100%')
                          .margin({ bottom: 4 })
                          Text(item.content)
                            .fontSize(14)
                            .fontColor('#333333')
                            .width('100%')
                            .lineHeight(20)
                        }
                        .alignItems(HorizontalAlign.Start)
                        .layoutWeight(1)

                        if (this.canDeleteComment(item)) {
                          Button('⋯')
                            .fontSize(14)
                            .fontColor('#333333')
                            .backgroundColor(Color.Transparent)
                            .width(32)
                            .height(32)
                            .onClick(() => {
                              this.menuCommentId = item.id;
                            })
                            .bindMenu(this.deleteCommentMenuBuilder)
                        }
                      }
                      .width('100%')
                    }
                    .width('100%')
                    .padding(12)
                    .backgroundColor('#f8f9fa')
                    .borderRadius(8)
                    .alignItems(HorizontalAlign.Start)
                    .margin({ bottom: 8 })
                  }, (item: HelpComment) => item.id.toString())
                }
              }
              .width('100%')
              .padding(16)
              .backgroundColor(Color.White)
              .borderRadius(12)
              .alignItems(HorizontalAlign.Start)
              .margin({ left: 16, right: 16, top: 12, bottom: 100 })
            }
          }
          .layoutWeight(1)
          .scrollBar(BarState.Off)
          .edgeEffect(EdgeEffect.Spring)

          Column() {
            Row() {
              TextInput({ placeholder: '写下你的留言...', text: this.commentInput })
                .layoutWeight(1)
                .height(40)
                .fontSize(14)
                .backgroundColor('#f5f5f5')
                .borderRadius(20)
                .onChange((value: string) => {
                  this.commentInput = value;
                })
              Button('发送')
                .height(40)
                .fontSize(14)
                .fontColor(Color.White)
                .backgroundColor('#4a90d9')
                .borderRadius(20)
                .margin({ left: 8 })
                .enabled(!this.isSubmitting)
                .onClick(() => {
                  this.handleSubmitComment();
                })
            }
            .width('100%')
            .padding(12)
            .backgroundColor(Color.White)
          }
          .width('100%')
        }
        .layoutWeight(1)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f8f9fa')
  }
}
