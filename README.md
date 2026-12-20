# 训记 — 自己用的健身记录App
自己健身写的简易记录App，用来记训练动作、组数、重量次数，方便回看训练容量，没有广告、不需要联网，所有数据本地存在SQLite里，卸载App数据就清空。

只适配安卓，支持浅色/深色主题，带日历视图，可以翻以前的训练记录。

用 Flutter 写的，Android 7.0 以上能装，不用登录也不联网。

## 功能

简单说明 
- 本地存储，不上传任何数据​
- 没有复杂计划模板，主打随手快速录入
- 本来是满足我自己训练记录需求，顺便开源放这，想到什么功能慢慢加
- 有bug或者想加功能可以提issue，有空就改
依赖
Flutter + sqflite，其他依赖看 pubspec.yaml
提醒
自用项目，不保证稳定性，重要训练记录建议自己额外备份。
## 编译

需要 Flutter 3.50 左右和 Android SDK（platform 36、NDK 28.2.13676358）。

```bash
flutter pub get
flutter build apk --release --no-tree-shake-icons
```

签名信息放在 `android/key.properties`：

```properties
storeFile=/绝对路径/your.keystore
storePassword=你的密码
keyAlias=你的别名
keyPassword=你的密码
```

没有这个文件也能编译，release 会退回用 debug 签名。

## 代码在哪

界面和状态基本都在 `lib/main.dart` 里。Android 这边只有一个 `MainActivity.java`，通过 MethodChannel 负责读写记录、保存偏好，以及取系统的动态取色板。

## License

MIT
