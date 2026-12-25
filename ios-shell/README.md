# Float · iPhone 自用版

这是面向 iOS 16 及以上 iPhone 的在线客户端。SwiftUI 与 WKWebView 加载 [Float 正式站](https://momofloat-phone.netlify.app/)。网页功能随正式站更新，修改客户端本身才需要重新打包。首次打开和网页请求需要网络。没有包含模型密钥、签名证书、个人数据或安卓后台推送服务。

## 先保护已有数据

- 请在原来的 Safari 或主屏幕入口分别导出常规、图片和音视频备份，把文件存到小手机之外。不要清空网站数据或删除原入口。
- App 有独立的本地存储。第一次打开看不到旧聊天很正常。先用小样本验证导入、退出后重新打开、图片与音频、系统分享和重新导出。确认各项可用后再考虑迁移大存档。
- 暂时保留原版和原始备份。续签失败先恢复签名，删除 App 可能丢失其本地数据。封装不能保证改善特定手机上的卡顿。

## 在 Windows 上准备 AltStore Classic

1. 用你打算经常使用的 Windows 电脑。按照 [AltStore 官方 Windows 指南](https://faq.altstore.io/altstore-classic/how-to-install-altstore-windows) 下载 iTunes 与 AltServer。不要下载第三方签名工具或描述文件。若指南更新，以官网为准。
2. 启动 AltServer，允许它访问家庭专用网络。用支持数据传输的线连接并解锁 iPhone，只在自己的电脑上选择「信任」。
3. 打开 iTunes，登录后选择左上方的手机图标，在「摘要」里开启「通过 Wi-Fi 与此 iPhone 同步」，点「应用」。
4. 点 Windows 右下角托盘里的 AltServer 图标，选 Install AltStore，再选你的 iPhone。只在官方程序的本机窗口里按提示操作。不要把 Apple 账户密码或验证码交给别人。
5. 在 iPhone 的「设置 → 通用 → VPN 与设备管理」里信任自己的开发者身份。在「设置 → 隐私与安全性」开启「开发者模式」，按系统提示重启并确认。首次安装前可能看不到这些选项。

## 安装 Float 和续签

1. 保存构建产物到 iPhone 的「文件」。如果下载的是 ZIP，先解压外层，保留里面的 Float.ipa，不要继续解压 IPA。
2. 保持电脑运行 AltServer，手机仍用数据线连接，或两台设备处于同一家庭 Wi-Fi。在 AltStore Classic 的 My Apps 页面点左上角的「+」，选择 Float.ipa，等待安装。在主屏幕打开 Float。
3. 在 iPhone 的「设置 → 通用 → 后台 App 刷新」允许 AltStore 刷新，并确认 AltStore 设置里的 Background Refresh 开启。可把 AltServer 设为 Windows 登录后自启动。
4. 免费个人签名通常为 7 天。电脑无需一直开机，但睡眠、访客网络和低电量模式都可能影响后台刷新。建议第 5 天打开 My Apps，查看 Float 和 AltStore 的剩余时间。临近到期或出差前点 Refresh All，确认两项都刷新成功。
5. 若提示找不到 AltServer，优先用数据线重新连接并解锁手机，检查 iTunes 能否识别设备。AltStore 也已过期时，先用 AltServer 向同一设备重新安装 AltStore，保持原 Apple 账户，再尝试刷新 Float。不要先卸载 Float。

[AltServer 连接说明](https://faq.altstore.io/altstore-classic/altserver) · [后台刷新说明](https://faq.altstore.io/altstore-classic/your-altstore) · [故障排查](https://faq.altstore.io/altstore-classic/troubleshooting-guide)

## 重新构建

GitHub Actions 的 Build Float for AltStore 使用 macOS 和 iPhoneOS SDK。工作流进入默认分支后可从 Actions 手动运行。下载成功任务下的 Float-AltStore 产物，解压后可见 Float.ipa 与校验值。也可在装有 Xcode 的 Mac 上从仓库根目录运行下列命令。

```sh
bash ios-shell/build.sh
cd ios-shell/build && shasum -a 256 -c Float.ipa.sha256
```

Windows 可用 PowerShell 执行 `Get-FileHash .\Float.ipa -Algorithm SHA256` 与同目录校验文件比对。产物未签名，首次安装和续签都在用户自己的设备上完成。不要向仓库上传签名证书、Apple 账户信息、个人聊天或备份。
