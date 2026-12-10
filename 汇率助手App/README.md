# 汇率助手 · Android 壳工程

一个极薄的 WebView 壳：网页本体（`assets/index.html`）就是线上那份「汇率助手」，原生层只负责窗口、状态栏、启动图和图标切换。

## 产物

| 项 | 值 |
| --- | --- |
| APK | `..\汇率助手-1.7.0.apk` |
| 包名 | `com.flowfx.rate` |
| 版本 | 1.7.0（versionCode 8） |
| 最低系统 | Android 6.0（API 23） |
| 目标系统 | Android 14（API 34） |
| 体积 | 约 0.53 MB |

## 目录

```
汇率助手App/
├─ AndroidManifest.xml        清单：竖屏、INTERNET 权限、启动 Activity
├─ assets/index.html          网页本体（从 ..\汇率助手.html 复制而来）
├─ java/com/flowfx/rate/MainActivity.java   壳代码
├─ res/                       图标、启动图、主题
├─ keystore/flowfx-release.jks             签名证书（务必保留）
├─ tools/make-icons.ps1       从 1024 头像批量生成各密度图标
└─ build-apk.ps1              一键构建（aapt2 → javac → d8 → zipalign → apksigner）
```

## 构建

```powershell
pwsh -File .\build-apk.ps1
```

工具链默认在 `C:\Users\zipfu\AppData\Local\AndroidToolchain`（JDK 17 + build-tools 34 + platform 34），不依赖 Gradle 与 Android Studio。

## 签名

- 证书：`keystore/flowfx-release.jks`
- 别名：`flowfx`
- 密码：`flowfx2026`（store 与 key 相同）
- SHA-256：`0372F2C07C09782F3FB79B2AAE687204AC0A6503F134CB483FD999FCB8C0E8B4`

> 后续发版必须使用同一份 keystore，否则安装时会被系统判定为不同应用而无法覆盖升级。keystore 请自行备份。

## 更新页面内容

1. 修改 `..\汇率助手.html`（或直接改 `assets/index.html`）；
2. 把新版复制进 `assets/index.html`；
3. 重新运行 `build-apk.ps1`，并在 `AndroidManifest.xml` 里把 `versionCode` 加 1、`versionName` 同步改名；
4. 产物默认输出为 `..\汇率助手-1.0.0.apk`，可用 `-Out ..\汇率助手-x.y.z.apk` 指定文件名。

## 壳层做了什么

- 页面走 `https://appassets.androidplatform.net/index.html` 虚拟源，通过 `shouldInterceptRequest` 从 assets 直读，因此 `localStorage`、`fetch` 都按正常网页规则工作（不依赖 `file://`）。
- 开启 JS、DOM Storage，关闭缩放与文本缩放，竖屏锁定。
- 启动画面只有与页面同色的浅紫蓝渐变（无头像），首帧到达即切换到 WebView。
- 网页切换深/浅主题时通过 `FlowFXTheme.setTheme()` 桥接同步状态栏与导航栏配色和图标明暗。
- 返回键：能后退就后退，退到首页再按一次退到后台。
- 自适应图标（白底 + 圆形头像），Android 8 以下回退到方形 / 圆形 PNG。
