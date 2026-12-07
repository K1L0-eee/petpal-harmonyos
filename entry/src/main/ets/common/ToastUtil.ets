import { promptAction } from '@kit.ArkUI';

export class ToastUtil {
  static show(message: string, duration: number = 2000): void {
    try {
      promptAction.showToast({
        message: message,
        duration: duration
      });
    } catch (err) {
      console.error('Failed to show toast. Error: ' + JSON.stringify(err));
    }
  }
}