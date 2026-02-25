import router from '@ohos.router';
import { promptAction } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { picker } from '@kit.CoreFileKit';
import fs from '@ohos.file.fs';
import { util } from '@kit.ArkTS';
import { ApiService } from '../services/ApiService';
import type { UserInfo, UpdateProfileRequest } from '../common/types/UserTypes';
import type { ApiResponse } from '../common/types/UserTypes';

const DEFAULT_AVATAR: string = 'data:image/svg+xml,' +
  encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><circle cx="50" cy="50" r="50" fill="#e0e0e0"/><circle cx="50" cy="38" r="18" fill="#9e9e9e"/><path d="M20 92 Q20 60 50 60 Q80 60 80 92" fill="#9e9e9e"/></svg>');

/**
 * 个人主页 Tab 内容：头像、姓名、个性签名、我的求助/参加的活动
 */
@Component
export struct ProfileTab {
  @Prop @Watch('onUserChange') user: UserInfo | null = null;
  @State private profile: UserInfo | null = null;
  @State private displayName: string = '';
  @State private displaySignature: string = '';
  @State private isEditingName: boolean = false;
  @State private isEditingSignature: boolean = false;
  @State private isSaving: boolean = false;
  @State private isRefreshing: boolean = false;

  aboutToAppear(): void {
    this.syncFromUser();
    if (this.user?.id != null) {
      this.loadProfile();
    }
  }

  onUserChange(): void {
    this.syncFromUser();
  }

  private syncFromUser(): void {
    if (this.user) {
      this.profile = this.user;
      this.displayName = this.user.name;
      this.displaySignature = this.user.signature ?? '';
    }
  }

  private async loadProfile(): Promise<void> {
    if (this.user?.id == null) return;
    try {
      const res: ApiResponse<UserInfo> = await ApiService.getProfile(this.user.id);
      if (res.code === 200 && res.data) {
        this.profile = res.data as UserInfo;
        this.displayName = this.profile.name;
        this.displaySignature = this.profile.signature ?? '';
      }
    } catch (_err) {
      this.syncFromUser();
    }
  }

  private async handleRefresh(): Promise<void> {
    this.isRefreshing = true;
    try {
      await this.loadProfile();
    } catch (_e) {
      // ignore
    }
    this.isRefreshing = false;
  }

  @Builder
  buildRefreshScroll(): void {
    Refresh({ refreshing: this.isRefreshing }) {
      Scroll() {
        Column() {
          Row() {
            Column() {
              Image(this.getAvatarUri())
                .width(72)
                .height(72)
                .borderRadius(36)
                .objectFit(ImageFit.Cover)
                .onClick((): void => {
                  this.pickAvatar();
                })
              Text('从文件选择')
                .fontSize(12)
                .fontColor('#4a90d9')
                .margin({ top: 4 })
                .onClick((): void => {
                  this.pickAvatarFromDocument();
                })
            }
            .margin({ right: 16 })

            Column() {
              if (this.isEditingName) {
                TextInput({ text: this.displayName, placeholder: '请输入姓名' })
                  .width('100%')
                  .height(40)
                  .fontSize(16)
                  .onChange((value: string): void => {
                    this.displayName = value;
                  })
                  .onBlur((): void => {
                    this.saveName();
                  })
              } else {
                Text(this.displayName || '未设置姓名')
                  .fontSize(18)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#1a1a2e')
                  .onClick((): void => {
                    this.isEditingName = true;
                  })
              }

              if (this.isEditingSignature) {
                TextInput({ text: this.displaySignature, placeholder: '请输入个性签名' })
                  .width('100%')
                  .height(36)
                  .fontSize(14)
                  .margin({ top: 6 })
                  .onChange((value: string): void => {
                    this.displaySignature = value;
                  })
                  .onBlur((): void => {
                    this.saveSignature();
                  })
              } else {
                Text(this.displaySignature || '点击编辑个性签名')
                  .fontSize(14)
                  .fontColor('#6c757d')
                  .maxLines(2)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                  .margin({ top: 6 })
                  .onClick((): void => {
                    this.isEditingSignature = true;
                  })
              }
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
          }
          .width('100%')
          .padding(20)
          .backgroundColor(Color.White)
          .borderRadius(12)
          .margin({ left: 16, right: 16, top: 16 })

          Button('查看个人发布的求助信息')
            .width('90%')
            .height(48)
            .fontSize(16)
            .fontColor('#4a90d9')
            .backgroundColor('#e8f4fd')
            .borderRadius(24)
            .margin({ top: 24 })
            .onClick((): void => {
              router.pushUrl({ url: 'pages/MyHelpListPage', params: { user: this.user } });
            })

          Button('参加的活动')
            .width('90%')
            .height(48)
            .fontSize(16)
            .fontColor('#4a90d9')
            .backgroundColor('#e8f4fd')
            .borderRadius(24)
            .margin({ top: 12 })
            .onClick((): void => {
              router.pushUrl({ url: 'pages/MyActivityListPage', params: { user: this.user } });
            })

          Button('我的点赞')
            .width('90%')
            .height(48)
            .fontSize(16)
            .fontColor('#4a90d9')
            .backgroundColor('#e8f4fd')
            .borderRadius(24)
            .margin({ top: 12 })
            .onClick((): void => {
              router.pushUrl({ url: 'pages/MyLikedListPage', params: { user: this.user } });
            })

          Button('我的收藏')
            .width('90%')
            .height(48)
            .fontSize(16)
            .fontColor('#4a90d9')
            .backgroundColor('#e8f4fd')
            .borderRadius(24)
            .margin({ top: 12 })
            .onClick((): void => {
              router.pushUrl({ url: 'pages/MyFavoritedListPage', params: { user: this.user } });
            })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
      }
      .layoutWeight(1)
      .scrollBar(BarState.Auto)
      .scrollBarWidth(6)
      .align(Alignment.Top)
    }
    .onRefreshing((): void => {
      this.handleRefresh();
    })
  }

  private getAvatarUri(): string {
    if (this.profile?.avatar && this.profile.avatar.length > 0) {
      return this.profile.avatar;
    }
    return DEFAULT_AVATAR;
  }

  private async pickAvatar(): Promise<void> {
    try {
      const photoSelectOptions = new photoAccessHelper.PhotoSelectOptions();
      photoSelectOptions.MIMEType = photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE;
      photoSelectOptions.maxSelectNumber = 1;
      const photoViewPicker = new photoAccessHelper.PhotoViewPicker();
      const result = await photoViewPicker.select(photoSelectOptions);
      const uris = result.photoUris;
      if (uris && uris.length > 0) {
        await this.applyAvatarFromUri(uris[0]);
      }
    } catch (_err) {
      promptAction.showToast({ message: '选择图片失败', duration: 2000 });
    }
  }

  /** 从文件选择头像（可选中已拖入模拟器的本地图片） */
  private async pickAvatarFromDocument(): Promise<void> {
    try {
      const context = getContext(this) as common.UIAbilityContext;
      const documentSelectOptions = new picker.DocumentSelectOptions();
      documentSelectOptions.maxSelectNumber = 1;
      documentSelectOptions.fileSuffixFilters = ['.png', '.jpg', '.jpeg', '.webp', '.gif', '.bmp'];
      const documentViewPicker = new picker.DocumentViewPicker(context);
      const result: string[] = await documentViewPicker.select(documentSelectOptions);
      if (result && result.length > 0) {
        await this.applyAvatarFromUri(result[0]);
      }
    } catch (_err) {
      promptAction.showToast({ message: '选择文件失败', duration: 2000 });
    }
  }

  private async applyAvatarFromUri(uri: string): Promise<void> {
    const base64Str = await this.readFileToBase64(uri);
    if (base64Str.length > 0 && this.user?.id != null) {
      const req: UpdateProfileRequest = { avatar: `data:image/jpeg;base64,${base64Str}` };
      const res: ApiResponse<UserInfo> = await ApiService.updateProfile(this.user.id, req);
      if (res.code === 200 && res.data) {
        this.profile = res.data as UserInfo;
        promptAction.showToast({ message: '头像已更新', duration: 2000 });
      }
    }
  }

  private async readFileToBase64(uri: string): Promise<string> {
    try {
      const context = getContext(this) as common.UIAbilityContext;
      const cacheDir = context.cacheDir;
      const tempPath = `${cacheDir}/temp_avatar_${Date.now()}.jpg`;
      const srcFile: fs.File = fs.openSync(uri, fs.OpenMode.READ_ONLY);
      const destFile: fs.File = fs.openSync(tempPath, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE);
      fs.copyFileSync(srcFile.fd, destFile.fd);
      fs.closeSync(srcFile);
      fs.closeSync(destFile);
      const file: fs.File = fs.openSync(tempPath, fs.OpenMode.READ_ONLY);
      const stat: fs.Stat = fs.statSync(tempPath);
      const buffer = new ArrayBuffer(stat.size);
      fs.readSync(file.fd, buffer);
      fs.closeSync(file);
      fs.unlinkSync(tempPath);
      const base64Helper = new util.Base64Helper();
      return base64Helper.encodeToStringSync(new Uint8Array(buffer));
    } catch (_err) {
      return '';
    }
  }

  private async saveName(): Promise<void> {
    if (this.user?.id == null) return;
    this.isEditingName = false;
    const name = this.displayName.trim();
    if (name.length === 0) {
      this.displayName = this.profile?.name ?? '';
      return;
    }
    this.isSaving = true;
    try {
      const req: UpdateProfileRequest = { name: name };
      const res: ApiResponse<UserInfo> = await ApiService.updateProfile(this.user.id, req);
      if (res.code === 200 && res.data) {
        this.profile = res.data as UserInfo;
        promptAction.showToast({ message: '姓名已保存', duration: 2000 });
      }
    } catch (_err) {
      promptAction.showToast({ message: '保存失败', duration: 2000 });
    } finally {
      this.isSaving = false;
    }
  }

  private async saveSignature(): Promise<void> {
    if (this.user?.id == null) return;
    this.isEditingSignature = false;
    this.isSaving = true;
    try {
      const req: UpdateProfileRequest = { signature: this.displaySignature.trim() };
      const res: ApiResponse<UserInfo> = await ApiService.updateProfile(this.user.id, req);
      if (res.code === 200 && res.data) {
        this.profile = res.data as UserInfo;
        promptAction.showToast({ message: '个性签名已保存', duration: 2000 });
      }
    } catch (_err) {
      promptAction.showToast({ message: '保存失败', duration: 2000 });
    } finally {
      this.isSaving = false;
    }
  }

  build() {
    Column() {
      this.buildRefreshScroll()
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f8f9fa')
    .justifyContent(FlexAlign.Start)
    .alignItems(HorizontalAlign.Start)
  }
}
