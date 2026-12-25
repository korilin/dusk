<img src="Assets/Dusk.png" width="112" alt="Dusk">

# Dusk

点击菜单栏的显示器图标打开 Dusk 菜单。选择「熄屏」执行 `/usr/bin/pmset displaysleepnow`，按 Esc 或点击菜单外即可取消。选择「退出工具」可关闭应用。应用不在 Dock 中显示。

## 安装

从 [GitHub Releases](https://github.com/korilin/dusk/releases/latest) 下载 macOS arm64 ZIP，解压后把 Dusk.app 拖到「应用程序」。支持 Apple Silicon 和 macOS 14 及以上版本。应用使用自签名证书，未经 Apple 公证，首次打开时 macOS 可能阻止运行。

## 构建和运行

适用于 Apple Silicon、macOS 14 及以上版本，需要 Swift 6。持有原签名身份时运行 `./build.sh` 编译、签名、验证并安装到 `~/Applications/Dusk.app`。脚本会重启已运行的实例。

## 固定签名

Dusk 使用独立的自签名证书 Dusk Local Signing，未经 Apple 公证。构建时校验公开证书和指纹，将私钥导入临时钥匙串，签名后检查应用标识和证书指纹，再清理临时钥匙串。缺少签名材料时构建失败。

- Git 跟踪公开证书 `signing/Dusk.cer` 和 `signing/fingerprint`。
- 本机加密私钥包 `signing/identity.p12` 由 Git 忽略。随机口令在登录钥匙串中，服务名为 `local.korilin.Dusk.signing`，账户为 `p12`。请分别安全备份两者，尤其是在清理或删除工作目录前。
- 换机器时将原私钥包恢复到上述路径，并将对应口令恢复到登录钥匙串。仅克隆仓库无法恢复私钥。
- `./scripts/setup-signing.sh` 仅用于首次创建新身份，检测到已有证书、指纹或口令时会拒绝覆盖。重新生成会改变签名身份。
- 在 CI 中通过保密变量 `DUSK_CERTIFICATE_BASE64` 和 `DUSK_P12_PASSWORD` 提供私钥包的 Base64 内容和口令，使用仓库内的公开指纹校验。


## 自动发布

在 `Info.plist` 中递增 `CFBundleShortVersionString`（如 `1.0.1`）和 `CFBundleVersion`。推送到 main 后，GitHub Actions 对高于现有版本标签的版本进行编译、签名和校验，发布 ZIP 和 SHA-256 校验文件。也可在 main 上手动触发以重试未完成的发布。

从公开仓库构建时可运行 `./build.sh --compile-only`，产物位于 `dist/Dusk.app`，不使用发布证书。

## 图标

运行 `./scripts/icons.sh` 从 AppKit 矢量绘制代码生成应用图标和菜单栏模板图标。
