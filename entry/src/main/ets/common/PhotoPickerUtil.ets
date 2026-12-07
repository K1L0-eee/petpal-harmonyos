import { picker } from '@kit.CoreFileKit';
import { BusinessError } from '@kit.BasicServicesKit';

export class PhotoPickerUtil {
  /**
   * 从相册选择图片
   */
  static async pickFromGallery(): Promise<string> {
    try {
      const photoPicker = new picker.PhotoViewPicker();
      const photoSelectOptions = new picker.PhotoSelectOptions();
      photoSelectOptions.MIMEType = picker.PhotoViewMIMETypes.IMAGE_TYPE;
      photoSelectOptions.maxSelectNumber = 1;
      
      const photoPickerResult = await photoPicker.select(photoSelectOptions);
      if (photoPickerResult.photoUris && photoPickerResult.photoUris.length > 0) {
        return photoPickerResult.photoUris[0];
      }
      throw new Error('未选择图片');
    } catch (error) {
      let err = error as BusinessError;
      console.error(`PhotoPickerUtil: Pick from gallery failed: ${err.code}, ${err.message}`);
      throw new Error('选择照片失败');
    }
  }

  /**
   * 拍照获取图片
   */
  static async takePhoto(): Promise<string> {
    try {
      const photoPicker = new picker.PhotoViewPicker();
      const photoSelectOptions = new picker.PhotoSelectOptions();
      photoSelectOptions.MIMEType = picker.PhotoViewMIMETypes.IMAGE_TYPE;
      photoSelectOptions.maxSelectNumber = 1;
      
      const photoPickerResult = await photoPicker.select(photoSelectOptions);
      if (photoPickerResult.photoUris && photoPickerResult.photoUris.length > 0) {
        return photoPickerResult.photoUris[0];
      }
      throw new Error('未拍照成功');
    } catch (error) {
      let err = error as BusinessError;
      console.error(`PhotoPickerUtil: Take photo failed: ${err.code}, ${err.message}`);
      throw new Error('拍照失败');
    }
  }
}
