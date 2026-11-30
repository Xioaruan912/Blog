# GPT 快捷启动与 Codex 配置切换器 2.1

Windows 单文件工具：只需下载并运行 [`codex.bat`](./codex.bat)，无需安装 Python、Node.js 或额外 PowerShell 模块。适用于 Windows PowerShell 5.1。

BAT 内嵌 PowerShell 核心，启动时提取到 `%LOCALAPPDATA%\Xcript\Codex-Switcher`，内容相同则复用。配置位于 `CODEX_HOME`，未设置时使用 `%USERPROFILE%\.codex`。单文件指分发文件，运行时仍会产生配置、缓存和备份。

## 使用

双击后直接回车：自动检测本机已运行的代理，以代理参数启动 GPT，不要求 API Key，也不读取或修改模型配置。首页只有“代理启动”和“切换模型 / 添加接口”两个主要入口。

纯代理用户也可以直接运行：

```bat
codex.bat -Launch
codex.bat -Launch -ProxyPort 7890
```

需先运行 Clash、v2rayN 等代理软件。本工具为 GPT 传入代理参数，不启动代理服务、不修改系统代理。自动区分 HTTP 和无需认证的 SOCKS5 代理；HTTP 通过本机回环隧道验证，SOCKS5 通过协议握手识别，普通监听端口不会直接当成代理。没有发现代理时停止，不回退直连。协议检测不等于证明外网可用，实际连通性请查看 GPT 或代理软件。

进入模型菜单后，选择已配置的提供商即可完成切换，不再追问验证和重启。添加接口只需粘贴地址和输入 Key：自动命名，自动选择已记住、预设或唯一模型；有多个候选且无法确定时才要求选择。添加成功立即切换。备份、检测、更新等工具收进 `M` 更多菜单。

普通打开菜单不联网检查更新；模型菜单展示当前提供商、模型及最近一次验证结果。

```bat
codex.bat -Status
codex.bat -Doctor
codex.bat -Switch openai
codex.bat -Switch deepseek -ApiKey sk-xxxx -Model your-model
codex.bat -Switch myapi -Model your-model -DryRun
codex.bat -Switch myapi -Restart
codex.bat -AddProvider -Id myapi -Name "My API" -BaseUrl https://api.example.com/v1 -ApiKey sk-xxxx -Model your-model
```

内置 OpenAI、OpenCode Go、DeepSeek，也会发现已有的 `config.<id>.toml` 模板。内置模型名是预设值，不代表接口已验证可用。

已有模板时，显式 `-Model`、`-ApiKey` 仍会更新并生效。只传 `-Model` 或 `-ApiKey` 会更新当前提供商的模板和活动配置。官方登录模板支持 `-Model`；官方 API Key 接口请作为自定义提供商添加。

切换默认仅保存配置，回到首页后回车即可代理启动 GPT；命令行可显式传 `-Restart`。启动前尝试正常关闭旧实例，若仍未退出则提示从托盘退出后重试，不强制结束进程。`-NoRestart` 保持兼容。其他客户端可能需要手动重新加载配置。

## 模型选择与验证

- 选择模型时优先使用显式参数、上次成功保存的选择、已有模板和内置默认值。
- 模型列表按接口地址和 Key 的指纹缓存 24 小时，缓存不包含 Key。联网失败可显示旧列表，并明确提示可能失效。
- 已记住或有预设的模型直接复用，不重复提问；`E` 编辑菜单可以重新选择，支持序号、模型名、`/关键词` 筛选和 `?` 刷新。
- 非交互模式没有默认模型时，只在发现唯一模型后自动选择；多个模型要求传 `-Model`。
- Base URL 可粘贴以 `/responses` 或 `/models` 结尾的地址，保存时去掉该后缀。

获取模型列表和实际 API 验证是两个独立步骤：

```bat
codex.bat -TestConnection
codex.bat -Switch myapi -Model your-model -TestConnection
```

验证会发送一个简短 Responses 请求，可能产生少量费用。与 `-Switch` 一起使用时，验证失败不会写入目标配置。普通切换不再询问验证；模型菜单的 `M` 更多工具中，`T` 可验证当前配置。

结果区分鉴权失败、无权限、接口或模型不存在、限流或额度不足、请求不兼容、超时、网络异常和协议不匹配。结果附带时间与配置指纹，配置变化后提示重新验证。它是一次请求的结果，不保证后续请求持续可用。官方登录由客户端验证，本工具不读取登录令牌。

## 配置与备份

切换更新模型选择及目标 provider，保留其他 provider、profiles、MCP、项目配置以及目标 provider 的额外选项。支持保留多行字符串、数组及带引号的表名；使用轻量结构校验，不是完整 TOML 标准验证器，遇到无法处理的结构会停止修改。

首次离开一个已识别的提供商时，会保存它尚不存在的模板，方便切回。活动配置、模板、固定备份、模型目录及其管理标记在同一次切换中修改；遇到异常会尝试一起回滚，回滚失败会明确列出文件。此回滚针对运行期间的异常，不保证断电或进程被强制终止时的恢复。

```bat
codex.bat -List
codex.bat -Restore latest
codex.bat -MigrateBackups
codex.bat -Prune -Keep 0
```

常规备份固定为 `config.toml.bak`；相同配置不重复写入或重启。`-Restore` 恢复该配置备份，模型目录由后续切换管理。旧日期备份不会自动删除；`-MigrateBackups` 在固定备份不存在时复制最新的旧配置备份，保留旧文件。`-Prune -Keep 0` 删除固定备份。

`-Status`、`-List`、`-Doctor` 不联网，也不创建、迁移或删除用户配置；启动器自身的核心缓存仍可创建或更新。`-DryRun` 显示脱敏摘要，不写入配置、模板或备份，不执行实际 API 验证。

Key 仍保存在本地 TOML 模板中，工具会限制文件访问权限。请勿公开模板、活动配置及备份。状态和验证缓存不保存明文 Key。

## 更新与代理

```bat
codex.bat -Update
codex.bat -Update -NoProxy
```

只有显式 `-Update`、兼容别名 `-force` 或菜单 `U` 才检查更新。下载后检查启动器版本、内嵌标记及 PowerShell 语法；成功后在本次退出时替换原 BAT，旧文件保留为 `codex.bat.previous`，下次运行使用新版。

代理仅在启动应用或更新时探测；支持指定端口、本机代理环境变量、已记住的代理、Clash 配置和常见端口。GPT 启动通过本地连接识别代理协议，不依赖 GitHub 可达性；更新时另行验证 HTTP 下载通路。下载可回退直连及镜像；API Key 请求不经过下载镜像。`-NoProxy` 跳过本工具的本地代理探测，不更改系统代理，不能与 `-Launch` 同用。`-NoCheck` 保留为兼容参数，普通启动本身已不检查更新。

## 内置自测

```bat
codex.bat -SelfTest
```

测试在独立临时目录中运行，不访问真实 API、不重启应用，不修改真实 Codex 配置。涵盖配置保留、模型选择、参数覆盖、脱敏、异常回滚、只读行为和验证结果处理。测试结束自动清理临时文件，失败返回非零退出码。

`version.txt` 仅供远端更新检查使用，不需要随 BAT 下载。
