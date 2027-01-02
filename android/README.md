# 南晓学生聚合办 · Android

这是与鸿蒙版功能对应的 Android 工程，包名 `com.example.nxxsjhcampushub`。

## 当前实现

- 六个页签：日历、门户、选课、洗涤、官网、我的。
- 日历：2026-2027 学年校历、重要事件的新增/编辑/删除、考试安排读取；可读取学校官网校历 PDF，换学年时自动解析更新。
- 门户：学校融合门户 WebView，保留统一身份认证登录态。
- 选课：学生选课系统 WebView。
- 洗涤：乐校通/胖乖入口；洗衣订单过滤；空闲机位；订单完成提醒。
- 官网：四六级、教资、计算机等级、普通话、专四专八官方入口；普通话准考证号查询和二维码保存。
- 我的：应用日志分享、更新说明。

## 构建

本地已使用 JDK 17、Gradle 8.11.1、Android SDK 35 验证构建成功：

```text
app/build/outputs/apk/debug/app-debug.apk
```

GitHub Actions 工作流位于仓库根目录：

```text
.github/workflows/android.yml
```

推送 `android/**` 变更或在 Actions 页面手动运行后，下载：

```text
app-debug-apk
```

安装包为 debug 签名，适合手动发给同学安装，不需要上架商店。

本地构建需要 Android Studio / Android SDK 和 JDK 17，然后：

```powershell
cd android
gradle assembleDebug
```

## 说明

- 完整功能以鸿蒙版为准；Android 端使用原生 Activity + WebView + 本地页面复刻。
- 教师、学校官网和洗衣平台页面由各自网站提供，账号、验证码和支付在官方页面完成。
- 本应用由个人开发者维护，不是南京晓庄学院官方应用。
