<p align="center">
  <img src="docs/icon.svg" width="120" height="120" alt="HttpCanaryCertFix" />
</p>

<h1 align="center">HttpCanaryCertFix</h1>

<p align="center">
  <b>HttpCanary 系统证书安装模块</b><br />
  全网同名挽风的技术教程
</p>

<p align="center">
  <img src="https://img.shields.io/badge/版本-v1.5-FA9C00" alt="v1.5" />
  <img src="https://img.shields.io/badge/Android-Magisk%20%7C%20KernelSU-3DDC84?logo=android&amp;logoColor=white" alt="Android · Magisk / KernelSU" />
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-GPL--3.0-blue.svg" alt="GPL-3.0-only" /></a>
</p>

<p align="center">
  <a href="https://github.com/dugongzi/httpcanary_cert_tool/releases"><b>Release</b></a> · <a href="#安装步骤">安装步骤</a> · <a href="#常见问题">常见问题</a> · <a href="#卸载模块">卸载模块</a>
</p>

---

<table align="center">
  <tr>
    <th colspan="4" align="center">使用教程</th>
  </tr>
  <tr>
    <td align="center" width="25%"><a href="https://v.douyin.com/QNQLpFL3djY/"><img src="https://github.com/dugongzi/wasmdroidx/raw/main/docs/icons/douyin.svg" width="24" height="24" align="absmiddle" alt="" /><br /><b>抖音</b></a></td>
    <td align="center" width="25%"><a href="https://b23.tv/aMujWN1"><img src="https://github.com/dugongzi/wasmdroidx/raw/main/docs/icons/bili.svg" width="24" height="24" align="absmiddle" alt="" /><br /><b>B&nbsp;站</b></a></td>
    <td align="center" width="25%"><a href="https://v.kuaishou.com/K1IWX6mR"><img src="https://github.com/dugongzi/wasmdroidx/raw/main/docs/icons/kuaishou.svg" width="24" height="24" align="absmiddle" alt="" /><br /><b>快手</b></a></td>
    <td align="center" width="25%"><a href="https://xhslink.com/o/9pw8UdRkU4q"><img src="https://github.com/dugongzi/wasmdroidx/raw/main/docs/icons/red.svg" width="24" height="24" align="absmiddle" alt="" /><br /><b>小红书</b></a></td>
  </tr>
</table>

## 功能一览

| 功能 | 说明 |
| --- | --- |
| 本机证书 | 读取 HttpCanary 生成的 `HttpCanary.pem`。安装包不含固定证书，也不读取私钥。 |
| 系统挂载 | 将证书以 `87bc3517.0` 挂载到系统证书目录，同时处理设备上可用的 Conscrypt APEX 目录。 |
| 安装状态兼容 | 核对挂载后，仅在缓存中缺少 `HttpCanary.jks` 时创建权限为 `0600` 的空文件。 |
| 手动重试 | 解锁手机后可在管理器中点击「操作」，重新执行证书挂载和检查。 |

## 安装步骤

适用于 Android 主用户，HttpCanary 包名须为 `com.guoshi.httpcanary`。当前模块 ID 为 `httpcanary_cert_fix`，使用旧 ID 的用户请先卸载旧模块。

> [!IMPORTANT]
> 只安装来自可信应用的根证书。系统信任该证书后，持有对应私钥的人可以为网站签发设备信任的证书。

1. **生成证书**　打开 HttpCanary，进入 SSL 证书设置，尝试安装证书以生成 `HttpCanary.pem`。
2. **安装模块**　在 Magisk 或 KernelSU 管理器中选择本地安装，选中模块 ZIP。
3. **重启并解锁**　临时 Root 用户可使用能执行模块启动脚本的软重启。
4. **检查状态**　重新打开 HttpCanary，查看证书安装状态。

## 常见问题

<details>
<summary>解锁后仍显示未安装怎么办？</summary>

启动时应用缓存可能尚未解锁。在管理器中点击模块的「操作」按钮，再重新打开 HttpCanary。若仍未生效，可在 Root 终端查看最近的日志。

```sh
tail -n 30 /data/adb/modules/httpcanary_cert_fix/ca.log
```

如果日志提示缺少 PEM，请确认包名和当前用户，再回到 HttpCanary 生成证书。

</details>

<details>
<summary>显示已安装，是否代表所有应用都信任证书？</summary>

`HttpCanary.jks` 仅用于兼容安装状态检查。不同应用可能使用独立的证书信任策略。模块使用的两个挂载目录为 `/system/etc/security/cacerts` 和 `/apex/com.android.conscrypt/cacerts`。

</details>

## 卸载模块

在管理器中卸载模块并完整重启可清除临时挂载。完整重启可能使临时 Root 失效。卸载模块不会删除应用缓存中的 `.jks` 文件。

## 开源许可

本项目采用 [GNU GPL v3.0](LICENSE)（GPL-3.0-only）。上游代码的版权声明和许可见 [LICENSE-MIT](LICENSE-MIT)。

## 项目来源

本项目 Fork 自 [liangjaden/movecert_kernelSU](https://github.com/liangjaden/movecert_kernelSU)。
