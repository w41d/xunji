# 训记

自己用的训练日记。试过几个记录健身的 App，功能都太多，我就想每天练完随手记一下练了什么、多少公斤、几组几次，隔段时间翻回来看看这个月到底练了几天。

用 Flutter 写的，Android 7.0 以上能装，不用登录也不联网。

## 功能

首页是一个月历，练过的日子会有颜色标记，下面列着这个月的记录。点某一天进去，可以写标题、加动作（动作名 / kg / 组 / 次）、写点备注。

设置里能换界面风格：Material 是普通安卓风格，Miuix 是小米那种大圆角。主题有浅色、深色、跟随系统，Android 12 以上支持动态取色（只有 Material 下能用），另外还有 12 套预设配色。风格和主题切完立刻生效，不用退出去重进。

记录存在本地 `filesDir/trainlog.json`，按 `yyyy-MM-dd` 存，卸载就清掉了。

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
