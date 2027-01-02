import { common } from '@kit.AbilityKit';
import { notificationManager } from '@kit.NotificationKit';
import { reminderAgentManager } from '@kit.BackgroundTasksKit';
import { hilog } from '@kit.PerformanceAnalysisKit';

export interface LaundryReminderInfo {
  id: string;
  remainingSeconds: number;
  shop: string;
  machine: string;
  service: string;
}

function reminderContent(info: LaundryReminderInfo): string {
  const parts: string[] = [];
  if (info.shop.length > 0) {
    parts.push(info.shop);
  }
  if (info.machine.length > 0) {
    parts.push(info.machine);
  }
  if (info.service.length > 0) {
    parts.push(info.service);
  }
  return (parts.length > 0 ? parts.join(' · ') + ' ' : '') + '已完成，请及时取衣。';
}

function notificationIdFor(info: LaundryReminderInfo): number {
  let notificationId = 1000;
  for (let i = 0; i < info.id.length; i++) {
    notificationId = (notificationId * 31 + info.id.charCodeAt(i)) % 100000000;
  }
  if (notificationId < 0) {
    notificationId = -notificationId;
  }
  return notificationId;
}

/**
 * 确保通知权限已开启。首次调用会弹出系统的通知授权框。
 */
export async function ensureLaundryNotification(context: common.UIAbilityContext): Promise<boolean> {
  try {
    if (await notificationManager.isNotificationEnabled()) {
      return true;
    }
  } catch (error) {
    hilog.error(0x0000, 'CampusLaundryReminder', 'isNotificationEnabled failed: %{public}s', JSON.stringify(error) ?? '');
  }
  try {
    await notificationManager.requestEnableNotification(context);
    for (let i = 0; i < 10; i++) {
      if (await notificationManager.isNotificationEnabled()) {
        return true;
      }
      await new Promise<void>((resolve) => {
        setTimeout(() => resolve(), 300);
      });
    }
    return false;
  } catch (error) {
    hilog.error(0x0000, 'CampusLaundryReminder', 'requestEnableNotification failed: %{public}s', JSON.stringify(error) ?? '');
    return false;
  }
}

/**
 * 创建通知槽（每次发布前调用；已存在时会抛错，忽略即可）。
 */
export async function ensureLaundryNotificationSlot(): Promise<void> {
  try {
    await notificationManager.addSlot(notificationManager.SlotType.SOCIAL_COMMUNICATION);
  } catch (error) {}
}

/**
 * 系统代理提醒（部分设备/system 策略允许时）：应用退出后也能到点提醒。
 * 如果系统返回 1700002（本机对第三方代理提醒配额为 0），调用方会走本地通知兜底。
 */
export async function scheduleLaundryReminder(
  context: common.UIAbilityContext,
  info: LaundryReminderInfo
): Promise<number> {
  const remaining = Math.round(info.remainingSeconds);
  if (!(remaining > 0)) {
    return 0;
  }
  try {
    await ensureLaundryNotificationSlot();
    const permission = await ensureLaundryNotification(context);
    if (!permission) {
      return 0;
    }
    const request: reminderAgentManager.ReminderRequestTimer = {
      reminderType: reminderAgentManager.ReminderType.REMINDER_TYPE_TIMER,
      triggerTimeInSeconds: remaining,
      title: '洗衣已完成',
      content: reminderContent(info),
      snoozeTimes: 0,
      ringDuration: 3,
      notificationId: notificationIdFor(info),
      slotType: notificationManager.SlotType.SOCIAL_COMMUNICATION,
      wantAgent: {
        pkgName: context.abilityInfo.bundleName,
        abilityName: 'EntryAbility'
      }
    };
    return await reminderAgentManager.publishReminder(request);
  } catch (error) {
    hilog.error(0x0000, 'CampusLaundryReminder', 'publishReminder failed: %{public}s', JSON.stringify(error) ?? '');
    return 0;
  }
}

/**
 * 普通系统通知：应用进程仍在运行时，到点直接更新状态栏通知。
 */
export async function publishLaundryNotification(
  context: common.UIAbilityContext,
  info: LaundryReminderInfo
): Promise<boolean> {
  try {
    await ensureLaundryNotificationSlot();
    const permission = await ensureLaundryNotification(context);
    if (!permission) {
      return false;
    }
    const request: notificationManager.NotificationRequest = {
      id: notificationIdFor(info),
      notificationSlotType: notificationManager.SlotType.SOCIAL_COMMUNICATION,
      content: {
        notificationContentType: notificationManager.ContentType.NOTIFICATION_CONTENT_BASIC_TEXT,
        normal: {
          title: '洗衣已完成',
          text: reminderContent(info)
        }
      }
    };
    await notificationManager.publish(request);
    return true;
  } catch (error) {
    hilog.error(0x0000, 'CampusLaundryReminder', 'publish failed: %{public}s', JSON.stringify(error) ?? '');
    return false;
  }
}

export async function cancelLaundryReminder(reminderId: number): Promise<void> {
  if (!(reminderId > 0)) {
    return;
  }
  try {
    await reminderAgentManager.cancelReminder(reminderId);
  } catch (error) {
    hilog.error(0x0000, 'CampusLaundryReminder', 'cancelReminder failed: %{public}s', JSON.stringify(error) ?? '');
  }
}
