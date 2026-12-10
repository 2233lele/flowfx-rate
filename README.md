# FlowFX 汇率助手

一款「高颜值轻金融」的 Android 汇率与加密币换算 App：大圆角白卡、浅紫蓝渐变、主色 `#5C5CFF`，法币与加密币分表展示，支持简体 / 繁体 / English / 日本語四语，三态主题（跟随系统 / 浅色 / 深色）。

安装包见 [Releases](../../releases)，升级请直接覆盖安装，签名保持一致。

## 功能

- **换算**：输入即算，长数字自动缩放不溢出；简洁模式去尾随零、≥100 取整、<100 保留小数；长按结果或设置里切换「精确」可看 8 位精度；一键互换、点击复制；**下拉刷新**拉取实时汇率（页面随手指下移，松手转圈取数，完成打勾、卡片轻起伏）
- **常用货币对**：首页常驻两列卡片，可左右滑动（触摸惯性、就近吸附，鼠标按住也能拖拽），点「♡ 收藏当前」即可加入
- **收藏**：收藏页支持拖动排序，随 JSON 一起导出
- **行情**：法币 10 种、加密 8 种，按代码 / 价格 / 涨跌幅排序，点星标即收藏，显示当日涨跌
- **走势**：1 日 / 1 周 / 1 月 / 3 月 / 6 月 / 1 年六档区间，附最高、最低、均值、振幅
- **设置**：主题、语言、数字显示（简洁 / 精确）、精度（自动或手动，法币 6 位、加密 8 位）、不补零、手动加点估算、自定义 API、数据导入导出
- **离线兜底**：网络不可用时使用内置快照，仍可换算

## 架构

```
┌──────────────────────────────────────────┐
│ Android WebView 壳（MainActivity.java）   │
│  · 单 Activity，无第三方依赖              │
│  · 全屏、沉浸式状态栏、按返回键回退       │
└───────────────┬──────────────────────────┘
                │ loadUrl("file:///android_asset/index.html")
┌───────────────▼──────────────────────────┐
│ 内置单页界面（assets/index.html）         │
│  · 原生 JS，无框架、无构建，单文件自包含  │
│  · 内嵌 MiSans 字体子集（Regular/Medium/  │
│    Bold），数字走 tnum 等宽               │
│  · 四视图：换算 / 行情 / 收藏 / 设置      │
│  · 状态存 localStorage，重渲染驱动        │
└───────────────┬──────────────────────────┘
                │ HTTPS fetch + 多源降级
┌───────────────▼──────────────────────────┐
│ 数据层                                    │
│  · 法币：Frankfurter → ExchangeRate-API   │
│    → jsDelivr currency-api → 内置快照     │
│  · 加密：Binance → CoinPaprika → CoinLore → 内置快照 │
│    → CDN → 内置快照                       │
│  · 自定义 API：预设 + 自动探测汇率层级    │
└──────────────────────────────────────────┘
```

技术要点：

- **定点数运算**：所有金额以整数分/聪为单位计算，避免浮点误差，仅在渲染时格式化
- **长数字自适应**：二分字号并用隐藏 span 实测宽度，配合 `letter-spacing` 等比缩放，从 34px 收到 11px 也不截断
- **无 Gradle 构建**：`aapt2 → javac → d8 → zipalign → apksigner` 脚本直出签名 APK
- **外壳与界面分离**：界面资源独立成文件，替换 `assets/index.html` 即可整体换肤或改版

## 数据来源

法币按顺序自动降级：

1. Frankfurter（欧洲央行参考汇率，工作日日更）
2. ExchangeRate-API（日更）
3. jsDelivr 上的 `@fawazahmed0/currency-api` 镜像（日更）

加密：

1. Binance 24h 行情（实时）
2. CoinPaprika（备用）
3. CoinLore（备用）

全部失败时退回内置快照。也可在「设置 → 自定义 API」选内置预设（ExchangeRate-API、Frankfurter、currency-api、exchangerate.host、Fixer、自建），或粘贴任意 JSON 汇率地址，App 会自动扫描结构、识别汇率层级与更新时间，识别不出再进「高级配置」手填路径。

## 目录结构

```
.
└─ 汇率助手App/                  Android 工程
   ├─ AndroidManifest.xml        包名 com.flowfx.rate，minSdk 23 / targetSdk 34
   ├─ java/com/flowfx/rate/
   │  └─ MainActivity.java       WebView 壳
   ├─ res/                       图标、主题、启动背景
   ├─ assets/index.html          内置界面（单文件，HTML + CSS + JS）
   ├─ tools/make-icons.ps1       批量生成各密度图标
   ├─ build-apk.ps1              无 Gradle 打包脚本
   └─ README.md                  工程说明
```

## 构建

需要 JDK 17 与 Android SDK（platform 34、build-tools 34.0.0），路径写在 `汇率助手App/build-apk.ps1` 顶部。

```powershell
pwsh -NoProfile -File .\汇率助手App\build-apk.ps1 -Out .\汇率助手-x.y.z.apk
```

签名用的 keystore 不入库；升级安装必须复用同一份，否则无法覆盖安装。

## 说明

- 汇率为中间价，仅供换算参考，不构成任何交易或投资建议
- 加密价格来自公开行情接口，可能存在延迟
- 所有数据与设置仅保存在本机，App 不做账号体系、不上传任何个人信息
