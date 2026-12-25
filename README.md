# Display Sleep Menu

macOS 菜单栏息屏按钮。左键点击显示器图标执行 `/usr/bin/pmset displaysleepnow`，右键或按住 Control 点击可打开菜单并退出。应用不在 Dock 中显示。

## 构建和运行

适用于 Apple Silicon、macOS 14 及以上版本，需要 Swift 6 和钥匙串中的 Rainbow Mates Local Signing 证书及其私钥。

运行 `./build.sh` 即可编译、签名、验证并安装到 `~/Applications/DisplaySleepMenu.app`。脚本会重启已运行的实例。签名证书指纹固定在脚本中，缺少签名身份时构建会失败。更换证书时可用 `security find-identity -v -p codesigning` 查看可用身份并更新脚本中的 identity。
