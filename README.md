# FlowFX 汇率助手

一个「高颜值轻金融」的汇率与加密币换算应用：大圆角白卡、浅紫蓝渐变、主色 `#5C5CFF`，法币与加密分表，四语（简体 / 繁体 / English / 日本語），三态主题。

交付形态有两种，功能完全一致：

- `汇率助手.html`：单文件自包含网页，可直接在浏览器打开，也可托管到任意静态服务
- `汇率助手-*.apk`：Android WebView 壳，内置同一份页面，离线也能打开

## 功能

- **换算**：输入即算，长数字自动缩放不溢出；简洁模式去尾随零、≥100 取整、<100 保留小数；长按结果或设置里切换「精确」可看 8 位精度；一键互换、点击复制；**下拉刷新**实时汇率（页面随手指下移，松手转圈取数，完成打勾）
- **收藏**：首页常驻两列货币对卡片，可左右滑动（触摸惯性、就近吸附，桌面端可用鼠标拖拽）；收藏页支持拖动排序；随 JSON 一起导出
- **行情**：法币 10 种、加密 8 种，按代码 / 价格 / 涨跌幅排序，点星标即收藏，显示当日涨跌
- **走势**：1 日 / 1 周 / 1 月 / 3 月 / 6 月 / 1 年六档区间，附最高、最低、均值、振幅
- **设置**：主题（跟随系统 / 浅色 / 深色）、语言（四语）、数字显示（简洁 / 精确）、精度（自动或手动，法币 6 位、加密 8 位）、不补零、手动加点估算、数据导入导出
- **离线兜底**：网络不可用时使用内置快照，仍可换算

## 数据来源

法币按顺序自动降级：

1. Frankfurter（欧洲央行参考汇率，工作日日更）
2. ExchangeRate-API（日更）
3. jsDelivr 上的 `@fawazahmed0/currency-api` 镜像（日更）

加密：

1. Binance 24h 行情（实时）
2. CoinPaprika（备用）

三个法币源全部失败时退回内置快照；也可在「设置 → 自定义 API」选内置预设，或粘贴任意 JSON 汇率地址，App 会自动扫描结构并识别汇率层级（需允许跨域）。

## 目录结构

```
.
├─ 汇率助手.html                 主页面（单文件，唯一真源）
├─ 汇率助手-2.1.0.apk            Android 安装包
├─ 汇率助手App-设计规范.html      早期设计规范页
└─ 汇率助手App/                  Android 壳工程
   ├─ AndroidManifest.xml        包名 com.flowfx.rate，minSdk 23 / targetSdk 34
   ├─ java/com/flowfx/rate/MainActivity.java
   ├─ res/                       图标、主题、启动背景
   ├─ assets/index.html          壳内页面（由主 HTML 复制）
   ├─ tools/make-icons.ps1       批量生成各密度图标
   ├─ build-apk.ps1              无 Gradle 打包脚本（aapt2 → javac → d8 → zipalign → apksigner）
   └─ README.md                  壳工程说明
```

## 构建 APK

需要 JDK 17 与 Android SDK（platform 34、build-tools 34.0.0），路径写在 `汇率助手App/build-apk.ps1` 顶部。

```powershell
# 1. 同步页面到壳
Copy-Item .\汇率助手.html .\汇率助手App\assets\index.html -Force

# 2. 打包并签名
pwsh -NoProfile -File .\汇率助手App\build-apk.ps1 -Out ..\汇率助手-x.y.z.apk
```

签名用的 keystore 不入库，升级安装请复用同一份，否则无法覆盖安装。

## 说明

- 汇率为中间价，仅供换算参考，不构成任何交易或投资建议
- 加密价格来自公开行情接口，可能存在延迟
