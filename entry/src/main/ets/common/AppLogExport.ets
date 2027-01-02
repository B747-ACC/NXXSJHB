import { bundleManager, common } from '@kit.AbilityKit';
import { uniformTypeDescriptor as utd } from '@kit.ArkData';
import { deviceInfo } from '@kit.BasicServicesKit';
import { fileIo, fileUri, picker } from '@kit.CoreFileKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { systemShare } from '@kit.ShareKit';

export interface AppLogResult {
  filePath: string;
  fileName: string;
  sizeBytes: number;
  sourceFileCount: number;
  generatedAt: string;
}

const LOG_DIR_NAME: string = 'app-logs';
const LOG_FILE_PREFIX: string = 'nanxiao-app-log-';
const LOG_WINDOW_SECONDS: number = 21600;
const MAX_LOG_CHARS: number = 2400000;

function pad2(value: number): string {
  return value < 10 ? '0' + value : '' + value;
}

function formatDateTime(date: Date): string {
  return date.getFullYear() + '-' + pad2(date.getMonth() + 1) + '-' + pad2(date.getDate()) + ' ' +
    pad2(date.getHours()) + ':' + pad2(date.getMinutes()) + ':' + pad2(date.getSeconds());
}

function formatFileStamp(date: Date): string {
  return date.getFullYear() + pad2(date.getMonth() + 1) + pad2(date.getDate()) + '-' +
    pad2(date.getHours()) + pad2(date.getMinutes()) + pad2(date.getSeconds());
}

function appVersionInfo(): string {
  try {
    const info = bundleManager.getBundleInfoForSelfSync(bundleManager.BundleFlag.GET_BUNDLE_INFO_DEFAULT);
    return info.versionName + ' (' + info.versionCode + ')';
  } catch (error) {
    return '未知';
  }
}

function deviceInfoText(): string {
  try {
    return '设备：' + deviceInfo.brand + ' ' + deviceInfo.productModel +
      '\n系统：' + deviceInfo.osFullName +
      '\nAPI 级别：' + deviceInfo.sdkApiVersion;
  } catch (error) {
    return '设备信息读取失败';
  }
}

function readSandboxLogs(): string {
  let paths: string[] = [];
  let logDir = '';
  try {
    hilog.flush();
    paths = hilog.getLogFile(LOG_WINDOW_SECONDS);
    logDir = hilog.getOutputDir();
  } catch (error) {
    return '（读取 HiLog 沙箱日志失败：' + JSON.stringify(error) + '）';
  }
  if (paths.length === 0) {
    return '（最近 6 小时没有可读取的 HiLog 应用日志）';
  }
  const parts: string[] = [];
  let totalChars = 0;
  for (let i = 0; i < paths.length; i++) {
    const displayName = paths[i];
    const fullPath = displayName.startsWith('/') ? displayName : (logDir + '/' + displayName);
    try {
      const text = fileIo.readTextSync(fullPath);
      const part = '\n===== ' + displayName + ' =====\n' + text;
      if (totalChars + part.length > MAX_LOG_CHARS) {
        const remaining = MAX_LOG_CHARS - totalChars;
        if (remaining > 0) {
          parts.push(part.substring(0, remaining));
        }
        parts.push('\n（日志超过 2.4 MB，后续内容已截断）');
        break;
      }
      parts.push(part);
      totalChars += part.length;
    } catch (error) {
      parts.push('\n（无法读取日志文件 ' + fullPath + '：' + JSON.stringify(error) + '）');
    }
  }
  return parts.join('\n');
}

/**
 * 生成应用日志文件。使用 HiLog API 26 的私有沙箱日志，把最近 6 小时的日志
 * 汇总到应用自己的 filesDir/app-logs 目录，后续由系统文件选择器导出。
 */
export async function generateAppLog(context: common.UIAbilityContext): Promise<AppLogResult> {
  const now = new Date();
  let paths: string[] = [];
  try {
    hilog.setOutputType(hilog.OutputType.PRIVATE_SANDBOX_WITH_CONSOLE);
    hilog.info(0x0000, 'CampusMy', 'Generating app log report.');
    hilog.flush();
    paths = hilog.getLogFile(LOG_WINDOW_SECONDS);
  } catch (error) {}

  const header = '南晓学生聚合办 应用日志\n' +
    '生成时间：' + formatDateTime(now) + '\n' +
    '应用版本：' + appVersionInfo() + '\n' +
    '应用包名：' + context.applicationInfo.name + '\n' +
    deviceInfoText() + '\n' +
    '日志范围：最近 6 小时（最多 2.4 MB）\n' +
    'HiLog 文件数：' + paths.length + '\n' +
    '----------------------------------------\n';
  const content = header + readSandboxLogs();

  const dir = context.filesDir + '/' + LOG_DIR_NAME;
  if (!fileIo.accessSync(dir)) {
    fileIo.mkdirSync(dir);
  }
  try {
    // 只保留本次生成的日志，避免多次生成但未导出时在应用内堆积大文件。
    const oldNames = fileIo.listFileSync(dir);
    for (let i = 0; i < oldNames.length; i++) {
      if (oldNames[i].startsWith(LOG_FILE_PREFIX)) {
        try {
          fileIo.unlinkSync(dir + '/' + oldNames[i]);
        } catch (error) {}
      }
    }
  } catch (error) {}
  const fileName = LOG_FILE_PREFIX + formatFileStamp(now) + '.txt';
  const filePath = dir + '/' + fileName;
  const file = fileIo.openSync(filePath,
    fileIo.OpenMode.CREATE | fileIo.OpenMode.READ_WRITE | fileIo.OpenMode.TRUNC);
  try {
    fileIo.writeSync(file.fd, content);
  } finally {
    fileIo.closeSync(file);
  }
  let sizeBytes = 0;
  try {
    sizeBytes = fileIo.statSync(filePath).size;
  } catch (error) {}
  return {
    filePath: filePath,
    fileName: fileName,
    sizeBytes: sizeBytes,
    sourceFileCount: paths.length,
    generatedAt: formatDateTime(now)
  };
}

/**
 * 导出成功后清理应用内的日志缓存：
 * - 删除 filesDir/app-logs 下所有已生成的日志文件（包括之前多次生成的）；
 * - 删除 HiLog 私有沙箱日志，避免日志在应用内长期残留。
 */
export async function clearAppLogCache(context: common.UIAbilityContext): Promise<boolean> {
  let cleared = true;
  const dir = context.filesDir + '/' + LOG_DIR_NAME;
  try {
    if (fileIo.accessSync(dir)) {
      const names = fileIo.listFileSync(dir);
      for (let i = 0; i < names.length; i++) {
        try {
          fileIo.unlinkSync(dir + '/' + names[i]);
        } catch (error) {
          cleared = false;
        }
      }
      try {
        fileIo.rmdirSync(dir);
      } catch (error) {}
    }
  } catch (error) {
    cleared = false;
  }
  try {
    hilog.clean();
  } catch (error) {
    cleared = false;
  }
  return cleared;
}

/**
 * 用系统文件保存选择器把日志导出到用户选的位置。
 * 返回空数组表示用户取消。
 */
export async function exportAppLog(context: common.UIAbilityContext,
  sourcePath: string, fileName: string): Promise<string[]> {
  const saveOptions = new picker.DocumentSaveOptions();
  saveOptions.newFileNames = [fileName];
  saveOptions.fileSuffixChoices = ['文本文件|.txt'];
  const documentPicker = new picker.DocumentViewPicker(context);
  const uris = await documentPicker.save(saveOptions);
  if (!uris || uris.length === 0) {
    return [];
  }
  const source = fileIo.openSync(sourcePath, fileIo.OpenMode.READ_ONLY);
  try {
    for (let i = 0; i < uris.length; i++) {
      const destination = fileIo.openSync(uris[i],
        fileIo.OpenMode.READ_WRITE | fileIo.OpenMode.TRUNC);
      try {
        fileIo.copyFileSync(source.fd, destination.fd);
      } finally {
        try {
          fileIo.closeSync(destination);
        } catch (error) {}
      }
    }
  } finally {
    try {
      fileIo.closeSync(source);
    } catch (error) {}
  }
  return uris;
}

/**
 * 直接打开系统分享面板分享日志文件。
 * 返回 true 表示分享面板已打开并结束（包含用户完成分享或取消分享），
 * 返回 false 表示分享面板未能打开。
 * 调用方应在返回后立即清理应用内日志缓存。
 */
export async function shareAppLog(context: common.UIAbilityContext,
  sourcePath: string, fileName: string): Promise<boolean> {
  try {
    const uri = fileUri.getUriFromPath(sourcePath);
    const shareData = new systemShare.SharedData({
      utd: utd.UniformDataType.TEXT,
      uri: uri,
      title: fileName,
      description: '南晓学生聚合办应用日志'
    });
    const controller = new systemShare.ShareController(shareData);
    return await new Promise<boolean>((resolve) => {
      let settled = false;
      const onCompleted = (result: systemShare.ShareOperationResult): void => {
        if (settled) {
          return;
        }
        settled = true;
        resolve(true);
      };
      const onDismiss = (): void => {
        if (settled) {
          return;
        }
        settled = true;
        resolve(true);
      };
      controller.on('dismiss', onDismiss);
      try {
        // shareCompleted 是较新的能力；旧系统上退回到 dismiss 也能在面板关闭后清理。
        controller.on('shareCompleted', onCompleted);
      } catch (error) {}
      controller.show(context, {
        previewMode: systemShare.SharePreviewMode.DEFAULT
      }).catch(() => {
        if (!settled) {
          settled = true;
          resolve(false);
        }
      });
    });
  } catch (error) {
    return false;
  }
}
