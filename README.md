# Dusk

macOS 菜单栏息屏按钮。左键点击显示器图标执行 `/usr/bin/pmset displaysleepnow`，右键或按住 Control 点击可打开菜单并退出。应用不在 Dock 中显示。

## 构建和运行

适用于 Apple Silicon、macOS 14 及以上版本，需要 Swift 6。运行 `./build.sh` 编译、签名、验证并安装到 `~/Applications/Dusk.app`。脚本会重启已运行的实例。

## 固定签名

Dusk 使用独立的自签名证书 Dusk Local Signing，未经 Apple 公证。构建时校验公开证书和指纹，将私钥导入临时钥匙串，签名后检查应用标识和证书指纹，再清理临时钥匙串。缺少签名材料时构建失败。

- Git 跟踪公开证书 `signing/Dusk.cer` 和 `signing/fingerprint`。
- 本机加密私钥包 `signing/identity.p12` 由 Git 忽略。随机口令在登录钥匙串中，服务名为 `local.korilin.Dusk.signing`，账户为 `p12`。请分别安全备份两者，尤其是在清理或删除工作目录前。
- 换机器时将原私钥包恢复到上述路径，并将对应口令恢复到登录钥匙串。仅克隆仓库无法恢复私钥。
- `./scripts/setup-signing.sh` 仅用于首次创建新身份，检测到已有证书、指纹或口令时会拒绝覆盖。重新生成会改变签名身份。
- 在 CI 中通过保密变量 `DUSK_CERTIFICATE_BASE64` 和 `DUSK_P12_PASSWORD` 提供私钥包的 Base64 内容和口令，使用仓库内的公开指纹校验。
