# 训记 · Xunji

一款简洁的 Android 训练日记：月历总览 + 每天记录练了什么。

- 应用名：训记　包名：`com.xunji.app`　最低系统：Android 7.0（API 24）
- 技术栈：Flutter 3.50（Dart 3.14），无第三方依赖；原生侧仅一个 `MethodChannel` 负责读写记录、偏好和系统动态取色
- 当前版本：3.0.2（versionCode 20）

## 功能

- **月历总览**：周一起始的月历网格，今天描边，有记录的日期显示主题色底色与圆点；下方列出本月记录，点日期或卡片进入当天记录
- **每日记录**：标题、动作列表（动作名 / kg / 组 / 次，可增删）、日记备注，保存到应用私有目录 `filesDir/trainlog.json`
- **设置**
  - 界面风格：Material（彩色顶栏、中等圆角、描边卡片）/ Miuix（小米式大圆角、同色顶栏、胶囊按钮、轻微阴影）
  - 主题设置：外观模式（跟随系统 / 浅色 / 深色）、动态取色（Monet，仅 Material，Android 12+）、12 套预设色卡（海蓝、天青、薄荷、靛紫、暖橙、珊瑚、玫瑰、琥珀、墨绿、酒红、深靛、石墨）
- 风格与外观模式切换即时生效，无需退出页面；偏好存于 `SharedPreferences("ui_settings")`
- 支持 Android 预测性返回手势

## 目录结构

```
lib/main.dart                     全部页面与状态（AppState / AppColors / HomePage / DayPage / SettingsPage / ThemePage）
android/app/src/main/java/com/xunji/app/MainActivity.java   MethodChannel: getPalettes / loadRecords / saveRecords / loadPrefs / savePrefs
android/app/src/main/AndroidManifest.xml
android/app/build.gradle.kts      签名配置从 android/key.properties 读取，缺失时回退 debug 签名
make_icons.py                     生成 mipmap 图标（深蓝 #1E4E8C 圆角方块 + 白色杠铃）
```

## 构建

```bash
# 1. 安装 Flutter 3.50+ 与 Android SDK（platform 36、build-tools 36.0.0、NDK 28.2.13676358）
# 2. 可选：配置 release 签名（不配置则用 debug 签名）
cat > android/key.properties <<'KEY'
storeFile=/absolute/path/to/your.keystore
storePassword=你的密码
keyAlias=你的别名
keyPassword=你的密码
KEY
# 3. 构建
flutter pub get
flutter build apk --release --no-tree-shake-icons
```

产物：`build/app/outputs/flutter-apk/app-release.apk`

## 数据

训练记录保存在应用私有目录的 `trainlog.json`（JSON，key 为 `yyyy-MM-dd`，value 含 `title`、`note`、`exercises`），卸载应用会一并清除。

## 许可证

MIT License
