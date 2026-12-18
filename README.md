# DeepSeek-Harness Windows 一键环境检测与部署避坑指南

**先查环境，再装工具。用一个只读脚本，先找出 80% 的“跑不起来”卡在哪。**

`Windows 10 / 11` · `纯本地` · `零第三方依赖` · `只读检测` · `UTF-8 中文输出`

> **交流与远程支持入口**
>
> - **技术交流 QQ 群：`883285706`** — 进群看 **15 秒实操演示**，交流 Windows 本地部署、报错排查与 AI 自动化工作流。
> - **支持 CrossDesk 远程代部署** — 自己折腾环境卡住了？可预约 **CrossDesk 远程协助一对一部署**，让专业的人帮你把本地 AI 数字员工跑起来。

本地部署 DeepSeek Harness（DSH）或其他 AI 自动化工具时，真正耽误时间的往往不是模型，而是环境：Python 装了吗？Node 版本对吗？端口被谁占了？代理是不是还留着旧配置？

本仓库提供 **`check_env.bat`**：一个可审计、无第三方依赖的 Windows 批处理。双击运行，一次看清本机 Python、Node.js、Git、Microsoft Edge 与 **TCP 3080 端口**的状态；结尾自动汇总 **缺失项** 和 **修复建议**，中文提示，暂停后退出。

## 仓库内容

```text
.
├── check_env.bat   # 一键环境检测：纯本地只读，不自动安装或结束进程
└── README.md       # 使用说明、3 步排查与常见报错速查
```

## 功能亮点

- **一次检测 5 项**：Python、Node.js、Git、Microsoft Edge、TCP 3080 端口。已安装的运行时直接显示版本号，例如 `Python 3.14.0`、`Node.js v26.14.0`。
- **缺失项一眼看清**：逐项给出 `[通过]` / `[缺失]`，末尾汇总“缺失项”，不再对着一屏输出找重点。
- **端口占用给到 PID**：只匹配 `netstat` 的 `LISTENING` 行，避免把普通网络连接误判成端口占用；显示监听进程 PID，方便在任务管理器核对。
- **建议能落地**：按缺失项给出官方安装方向或 `winget` 命令；对 3080 端口给出“确认 PID、判断是否已有 DSH、必要时换端口”的处理思路。
- **Windows 中文友好**：批处理为 UTF-8 无 BOM + CRLF，开头切到 `chcp 65001`，中文不乱码；`pause` 暂停，双击窗口不会一闪而过。
- **零侵入、可审阅**：不需要管理员权限，不安装任何东西，不改 PATH / 注册表，不访问外网，不结束进程。脚本全文可读，运行逻辑透明。

### 运行效果节选（制作机实测）

```text
[1/5] Python
  [通过] 已检测到 Python 3.14.0（命令：py -3）。
[2/5] Node.js
  [通过] 已检测到 Node.js v26.14.0。
[3/5] Git
  [缺失] 未检测到可用的 Git。
[4/5] Microsoft Edge
  [通过] 已检测到 Microsoft Edge。
[5/5] TCP 3080 端口
  [占用] TCP 3080 已被监听，PID: 7152
...
【缺失项】
  - Git：未检测到可用的 Git。
【修复建议】
  - Git：到 git-scm.com/download/win 下载安装，或执行 winget ...
  - 3080 端口：执行 netstat -ano -p tcp | findstr ":3080 " 找到 PID ...
```

> 以上是制作机的一次真实输出节选，你的版本号、缺失项和 PID 会因机器而异。提示“缺失”只是说明该工具不在当前命令环境里，并不代表电脑故障。

## 3 步快速排查说明

### 第 1 步｜运行检测

把仓库下载或克隆到本地目录，**双击 `check_env.bat`**。也可以在 cmd 中运行：

```bat
check_env.bat
```

无需管理员权限。若 Windows 弹出“是否打开此文件”的安全提示，脚本为可读纯文本，可先用记事本、VS Code 等查看内容再运行。

### 第 2 步｜读懂结果

| 屏幕提示 | 含义 | 下一步 |
|---|---|---|
| `[通过]` | 已找到对应运行时，或 3080 当前没有被监听 | 记录版本；如果 DSH 要求特定 Node 版本，继续核对 `engines.node` |
| `[缺失]` | 未发现可用的 Python / Node.js / Git / Edge | 翻到脚本末尾“缺失项”，按“修复建议”安装；只补你实际需要的 |
| `[占用]` | TCP 3080 处于 `LISTENING`，脚本给出监听进程 PID | **先核对 PID**：若是已运行的 DSH，直接使用现有服务；若是自己遗留的旧进程，确认后退出；不认识的其他服务不要动 |

### 第 3 步｜修复后复测

按末尾的“修复建议”处理缺失项。装完软件、改完 PATH 或环境变量后，**重新打开一个终端窗口**，再次双击或运行 `check_env.bat`。若端口被其他程序占用且不能停用，可改用其他空闲端口，例如：

```bat
dsh --profile web --port 3081
```

若问题不是“缺工具”而是已有环境报错，直接查下面的 FAQ。

## 常见报错 FAQ

| 报错 / 现象 | 常见原因 | 快速处理 |
|---|---|---|
| `'python'`、`'node'`、`'git'` 或 `'dsh' 不是内部或外部命令` | 没有安装；PATH 没包含；装完没有重开终端；多个版本混用 | 用 `where.exe node` 和 `node --version` 核实。安装对应工具后重开终端与 IDE；Python 可先试 `py -3 --version`。DSH 则确认自己使用的启动方式，不要只改系统 PATH 乱猜 |
| `Unsupported engine` 或 `EBADENGINE` | Node 版本不满足 DSH / 插件声明的要求 | 对照安装包 `package.json` 的 `engines.node`；用 nvm-windows 或对应安装包切换到匹配版本，重开终端再运行。不要用 `--force` 或手改 `engines` 强压警告 |
| `EADDRINUSE: address already in use 127.0.0.1:3080` 或端口提示被占用 | 上一次的 DSH / Node 没退干净；其他服务占用；重复启动了第二个实例 | 用 `netstat -ano -p tcp` 找 `:3080` 的 `LISTENING` 行与 PID，在任务管理器确认归属。已运行的 DSH 直接访问 `http://127.0.0.1:3080`；自己的旧进程才结束；其他服务可试 `dsh --profile web --port 3081` |
| `ECONNRESET`、`ECONNREFUSED 127.0.0.1:7890`、`407`、`ERR_PROXY_CONNECTION_FAILED`、`SELF_SIGNED_CERT_IN_CHAIN` | 代理已关或端口写错；失效的代理环境变量；把 SOCKS 端口当 HTTP 用；企业代理 TLS 证书不受信任 | 检查 `HTTP_PROXY`、`HTTPS_PROXY`、`ALL_PROXY`、`NO_PROXY`；启动时读取，改完要重启 DSH。DSH 自身用 HTTP 代理地址，`localhost` / `127.0.0.1` 始终直连；企业证书可让 IT 提供 PEM 并设 `NODE_EXTRA_CA_CERTS`。不要长期关闭 TLS 校验 |
| `npm ERR! code EPERM` / `EBUSY` / `EEXIST`、`gyp ERR! find VS`、`Cannot find module` | 依赖安装中断或文件被占用；权限不足；混用包管理器；缺 C++ 构建工具；Node 切换后没重装 | 关闭占用进程；确认当前 Node 版本；在正确的项目目录用与 lockfile 配套的包管理器及 `npm ci` 重装。原生模块按需安装 Visual Studio Build Tools 的 C++ 桌面开发负载，或换有预编译包的版本。不要盲目加 `--force` |
| PowerShell 提示“无法加载文件……因为在此系统上禁止运行脚本” | PowerShell 执行策略（ExecutionPolicy）拦截 `.ps1` | 改用 cmd，或调用 `npm.cmd` / `pnpm.cmd` / `npx.cmd`；需要长期在 PowerShell 使用时，可为当前用户设 `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`，再开新窗口。公司组策略管控时不要绕过，直接用 cmd 或联系 IT |
| `This version of ChromeDriver only supports Chrome version ...`、`DevToolsActivePort file doesn't exist`、`ECONNREFUSED 127.0.0.1:9222` | 驱动与浏览器版本不匹配；浏览器没开启远程调试；默认配置被已有实例锁定；Playwright 浏览器内核未安装 | 更新驱动或让 Selenium Manager 匹配版本；Playwright 执行 `npx playwright install chromium`。CDP 要用独立 `--user-data-dir` 加 `--remote-debugging-port=9222` 启动，退出占用同一目录的旧实例；访问 `/json/version` 验证。不要拿存有日常登录态的浏览器配置跑自动化 |
| 模型调用返回 `401`、`404`、`429`，或提示 `No models available` | API Key 错 / 失效；Base URL 或模型 ID 不对；余额、并发或频率超限；网络没通 | 在模型设置核对 Key、OpenAI 兼容的 Base URL 与模型 ID；用新会话发“只回复 OK”做最小验证。`429` 降并发、有限退避重试，不要死循环猛刷。Key 只放设置或用户级 `%USERPROFILE%\.dsh\.env`，不要写进仓库、日志与截图 |
| 脚本或日志里中文乱码、`UnicodeDecodeError: 'gbk' codec` | Windows 默认代码页读错了 UTF-8；`.bat` 被改成其他编码或 LF 换行；PS 5.1 读取无 BOM 的中文 `.ps1` | 本仓库 `check_env.bat` 已是 UTF-8 无 BOM + CRLF。Python 读写文本显式 `encoding="utf-8"`，必要时设 `PYTHONUTF8=1`；Windows PowerShell 5.1 的 `.ps1` 请存为 UTF-8 带 BOM，或改用 PowerShell 7 |

> 这张表负责快速定位；每一类报错的完整成因与分步操作，见资料包里的《本地AI数字员工部署避坑手册》。先改一个变量、再复测，永远比同时重装所有东西更快。

## 安全边界与兼容性

- **兼容环境**：Windows 10 / 11 的 `cmd.exe`；需要系统自带 `netstat`、`findstr`、`where`。仅检测 TCP 3080 的监听状态，不扫描其他端口或 UDP。
- **只读承诺**：`check_env.bat` 只进行本机查询并打印结果；不会联网下载、不会静默安装、不会自动结束进程、不会修改系统配置。检测到问题后，是否安装、结束进程或远程协助，始终由你决定。
- **识别范围**：Python 依次尝试 `py -3`、`python`；Node.js 与 Git 从 PATH 调用并显示版本；Edge 检查常见安装位置及 PATH。Git 不在 PATH 时即使装了 Git for Windows 也可能显示缺失，请重开终端确认。
- **温馨提示**：检测脚本是“体温计”，不是“药”。看到 `[缺失]` 或 `[占用]` 不必慌，按最后的修复建议处理即可；不清楚 PID 归属时，不要直接 `taskkill`。

## 交流与远程支持

**环境问题不该成为业务落地的拦路虎。先自己按上面的 3 步排查；如果仍然卡住，欢迎来交流群看实际演示，或者把环境交给我们。**

> - **技术交流 QQ 群：`883285706`** — 搜号进群，先看 **15 秒实操演示**；群内交流 Windows 本地部署、DSH 使用与自动化工作流。提问请附：系统版本、完整报错（打码密钥与 Cookie）、已尝试步骤。
> - **CrossDesk 远程协助 · 一对一部署** — 支持 **CrossDesk 远程代部署**：不会配环境、模型或代理，或想把自动化流程做到自己的业务里，可预约一对一协助。预约前准备好报错截图、已装工具和目标场景；远程操作只在你确认并授权后进行。

如果这个脚本帮你少踩了一个坑，欢迎点个 Star、分享给同样在折腾本地 AI 环境的同事。**先让环境跑起来，再让 AI 替你干活。**

---

<p align="center"><sub>DeepSeek-Harness Windows 一键环境检测与部署避坑指南 · 免费分享 · 请保留出处</sub></p>
