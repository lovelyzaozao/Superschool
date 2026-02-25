import router from '@ohos.router';
import { promptAction } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { picker } from '@kit.CoreFileKit';
import { uniformTypeDescriptor, unifiedDataChannel } from '@kit.ArkData';
import fs from '@ohos.file.fs';
import { util } from '@kit.ArkTS';
import { ApiService } from '../services/ApiService';
import type { CreateActivityRequest } from '../common/types/ActivityTypes';
import type { ApiResponse } from '../common/types/UserTypes';
import type { ActivityInfo } from '../common/types/ActivityTypes';
import type { UserInfo } from '../common/types/UserTypes';

/**
 * 发布活动页（管理员）- 从相册或本地文件选择图片，支持从外部拖入模拟器的图片
 */
@Entry
@Component
export struct CreateActivityPage {
  @State private title: string = '';
  @State private content: string = '';
  @State private imageBase64: string = '';
  @State private isLoading: boolean = false;
  private user: UserInfo | null = null;

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, UserInfo>;
    this.user = params?.['user'] ?? null;
    if (this.user?.role !== 'ADMIN') {
      promptAction.showToast({ message: '只有管理员可以发布活动', duration: 2000 });
      router.back();
    }
  }

  private async pickImageFromGallery(): Promise<void> {
    try {
      const photoSelectOptions = new photoAccessHelper.PhotoSelectOptions();
      photoSelectOptions.MIMEType = photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE;
      photoSelectOptions.maxSelectNumber = 1;

      const photoViewPicker = new photoAccessHelper.PhotoViewPicker();
      const result = await photoViewPicker.select(photoSelectOptions);
      const uris = result.photoUris;
      if (uris && uris.length > 0) {
        const uri = uris[0];
        const base64Str = await this.readFileToBase64(uri);
        if (base64Str.length > 0) {
          this.imageBase64 = `data:image/jpeg;base64,${base64Str}`;
          promptAction.showToast({ message: '已选择图片', duration: 2000 });
        } else {
          promptAction.showToast({ message: '读取图片失败', duration: 2000 });
        }
      }
    } catch (err) {
      promptAction.showToast({ message: '选择图片失败', duration: 2000 });
    }
  }

  /** 从文件选择图片（可选中已拖入模拟器的本地图片，如文件管理、下载目录中的图片） */
  private async pickImageFromDocument(): Promise<void> {
    try {
      const context = getContext(this) as common.UIAbilityContext;
      const documentSelectOptions = new picker.DocumentSelectOptions();
      documentSelectOptions.maxSelectNumber = 1;
      documentSelectOptions.fileSuffixFilters = ['.png', '.jpg', '.jpeg', '.webp', '.gif', '.bmp'];

      const documentViewPicker = new picker.DocumentViewPicker(context);
      const result: string[] = await documentViewPicker.select(documentSelectOptions);
      if (result && result.length > 0) {
        const uri: string = result[0];
        const base64Str = await this.readFileToBase64(uri);
        if (base64Str.length > 0) {
          this.imageBase64 = `data:image/jpeg;base64,${base64Str}`;
          promptAction.showToast({ message: '已选择图片', duration: 2000 });
        } else {
          promptAction.showToast({ message: '读取图片失败', duration: 2000 });
        }
      }
    } catch (err) {
      promptAction.showToast({ message: '选择文件失败', duration: 2000 });
    }
  }

  /** 处理从外部拖入的图片（模拟器支持时将文件拖到本区域即可使用） */
  private async handleImageDrop(event: DragEvent): Promise<void> {
    const dragData = event.getData() as unifiedDataChannel.UnifiedData | undefined;
    if (!dragData) return;
    try {
      const records = dragData.getRecords() as unifiedDataChannel.UnifiedRecord[];
      for (let i = 0; i < records.length; i++) {
        const record = records[i];
        const file = record.getEntry(uniformTypeDescriptor.UniformDataType.FILE) as Record<string, string> | undefined;
        if (file && typeof file['uri'] === 'string') {
          const uri = file['uri'];
          const base64Str = await this.readFileToBase64(uri);
          if (base64Str.length > 0) {
            this.imageBase64 = `data:image/jpeg;base64,${base64Str}`;
            promptAction.showToast({ message: '已使用拖入的图片', duration: 2000 });
            return;
          }
        }
      }
      promptAction.showToast({ message: '无法解析拖入的内容', duration: 2000 });
    } catch (_err) {
      promptAction.showToast({ message: '拖入图片失败', duration: 2000 });
    }
  }

  private async readFileToBase64(uri: string): Promise<string> {
    try {
      const context = getContext(this) as common.UIAbilityContext;
      const cacheDir = context.cacheDir;
      const tempPath = `${cacheDir}/temp_activity_img_${Date.now()}.jpg`;

      const srcFile: fs.File = fs.openSync(uri, fs.OpenMode.READ_ONLY);
      const destFile: fs.File = fs.openSync(tempPath, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE);
      fs.copyFileSync(srcFile.fd, destFile.fd);
      fs.closeSync(srcFile);
      fs.closeSync(destFile);

      const file: fs.File = fs.openSync(tempPath, fs.OpenMode.READ_ONLY);
      const stat: fs.Stat = fs.statSync(tempPath);
      const size: number = stat.size;
      const buffer = new ArrayBuffer(size);
      fs.readSync(file.fd, buffer);
      fs.closeSync(file);
      fs.unlinkSync(tempPath);

      const uint8Array = new Uint8Array(buffer);
      const base64Helper = new util.Base64Helper();
      const base64Str = base64Helper.encodeToStringSync(uint8Array);
      return base64Str;
    } catch (_err) {
      return '';
    }
  }

  private clearImage(): void {
    this.imageBase64 = '';
  }

  private async handleSubmit(): Promise<void> {
    if (!this.title.trim()) {
      promptAction.showToast({ message: '请输入活动标题', duration: 2000 });
      return;
    }
    if (!this.user?.id) return;
    this.isLoading = true;
    const req: CreateActivityRequest = {
      title: this.title.trim(),
      content: this.content.trim().length > 0 ? this.content.trim() : undefined,
      imageBase64: this.imageBase64.length > 0 ? this.imageBase64 : undefined,
      creatorId: this.user.id
    };
    try {
      const res: ApiResponse<ActivityInfo> = await ApiService.createActivity(req);
      if (res.code === 200) {
        promptAction.showToast({ message: '发布成功', duration: 2000 });
        AppStorage.setOrCreate('needRefreshActivities', true);
        const ver = (AppStorage.get('activityListVersion') as number) ?? 0;
        AppStorage.setOrCreate('activityListVersion', ver + 1);
        router.back();
      } else {
        promptAction.showToast({ message: res.message ?? '发布失败', duration: 2000 });
      }
    } catch (err) {
      promptAction.showToast({ message: '网络异常', duration: 2000 });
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

        Text('发布活动')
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
          Column() {
            Text('活动标题')
              .fontSize(14)
              .fontColor('#6c757d')
              .width('100%')
              .margin({ bottom: 4 })
            TextInput({ placeholder: '请输入活动标题', text: this.title })
              .width('100%')
              .height(44)
              .fontSize(16)
              .backgroundColor('#f5f5f5')
              .borderRadius(8)
              .onChange((value: string) => {
                this.title = value;
              })
          }
          .width('90%')
          .alignItems(HorizontalAlign.Start)
          .margin({ top: 16 })

          Column() {
            Text('活动内容')
              .fontSize(14)
              .fontColor('#6c757d')
              .width('100%')
              .margin({ bottom: 4 })
            TextArea({ placeholder: '请输入活动内容', text: this.content })
              .width('100%')
              .height(120)
              .fontSize(16)
              .backgroundColor('#f5f5f5')
              .borderRadius(8)
              .onChange((value: string) => {
                this.content = value;
              })
          }
          .width('90%')
          .alignItems(HorizontalAlign.Start)
          .margin({ top: 16 })

          Column() {
            Text('活动图片（选填）')
              .fontSize(14)
              .fontColor('#6c757d')
              .width('100%')
              .margin({ bottom: 4 })

            if (this.imageBase64.length > 0) {
              Stack() {
                Image(this.imageBase64)
                  .width('100%')
                  .height(200)
                  .objectFit(ImageFit.Cover)
                  .borderRadius(8)

                Text('×')
                  .fontSize(24)
                  .fontColor(Color.White)
                  .backgroundColor('rgba(0,0,0,0.5)')
                  .width(36)
                  .height(36)
                  .borderRadius(18)
                  .textAlign(TextAlign.Center)
                  .position({ x: '90%', y: 8 })
                  .onClick(() => {
                    this.clearImage();
                  })
              }
              .width('100%')
              .height(200)
              .margin({ bottom: 8 })
            }

            Column() {
              Button(this.imageBase64.length > 0 ? '更换图片' : '从相册选择图片')
                .width('100%')
                .height(44)
                .fontSize(16)
                .fontColor('#4a90d9')
                .backgroundColor('#e8f4fd')
                .borderRadius(8)
                .onClick(() => {
                  this.pickImageFromGallery();
                })
              Button('从文件选择（可选拖入模拟器的图片）')
                .width('100%')
                .height(44)
                .fontSize(16)
                .fontColor('#4a90d9')
                .backgroundColor('#e8f4fd')
                .borderRadius(8)
                .margin({ top: 8 })
                .onClick(() => {
                  this.pickImageFromDocument();
                })
            }
            .width('100%')
            .allowDrop([uniformTypeDescriptor.UniformDataType.FILE])
            .onDrop((event: DragEvent) => {
              this.handleImageDrop(event);
            })
          }
          .width('90%')
          .alignItems(HorizontalAlign.Start)
          .margin({ top: 16 })

          Button(this.isLoading ? '发布中...' : '发布')
            .width('90%')
            .height(48)
            .fontSize(16)
            .fontColor(Color.White)
            .backgroundColor('#4a90d9')
            .borderRadius(24)
            .margin({ top: 32 })
            .enabled(!this.isLoading)
            .onClick(() => {
              this.handleSubmit();
            })
        }
        .width('100%')
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f8f9fa')
  }
}
