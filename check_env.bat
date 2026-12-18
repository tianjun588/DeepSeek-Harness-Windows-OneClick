@echo off
chcp 65001 >nul
setlocal EnableExtensions
title Windows 本地 AI 自动化环境检测

set "PYTHON_OK=0"
set "NODE_OK=0"
set "GIT_OK=0"
set "EDGE_OK=0"
set "PORT_BUSY=0"
set "PYTHON_DETAIL=未检测到可用的 Python"
set "NODE_DETAIL=未检测到可用的 Node.js"
set "GIT_DETAIL=未检测到可用的 Git"
set "PORT_PIDS="
set "EDGE_CANDIDATE="
set "EDGE_APP="

echo ============================================================
echo     Windows 本地 AI 自动化 · 一键环境检测
echo ============================================================
echo.
echo 检查项目：Python、Node.js、Git、Microsoft Edge、TCP 3080 端口
echo 脚本属性：纯本地只读检测；不安装软件、不改 PATH、不结束进程。
echo.
echo ------------------------------------------------------------
echo [1/5] Python
echo ------------------------------------------------------------
py -3 --version >nul 2>&1
if not errorlevel 1 goto :python_py
python --version >nul 2>&1
if not errorlevel 1 goto :python_python
echo   [缺失] 未检测到可用的 Python。
goto :python_done

:python_py
set "PYTHON_OK=1"
for /f "delims=" %%V in ('py -3 --version 2^>^&1') do set "PYTHON_DETAIL=%%V"
echo   [通过] 已检测到 %PYTHON_DETAIL%（命令：py -3）。
goto :python_done

:python_python
set "PYTHON_OK=1"
for /f "delims=" %%V in ('python --version 2^>^&1') do set "PYTHON_DETAIL=%%V"
echo   [通过] 已检测到 %PYTHON_DETAIL%（命令：python）。
goto :python_done

:python_done
echo.
echo ------------------------------------------------------------
echo [2/5] Node.js
echo ------------------------------------------------------------
node --version >nul 2>&1
if errorlevel 1 goto :node_missing
set "NODE_OK=1"
for /f "delims=" %%V in ('node --version 2^>^&1') do set "NODE_DETAIL=%%V"
echo   [通过] 已检测到 Node.js %NODE_DETAIL%。
goto :node_done

:node_missing
echo   [缺失] 未检测到可用的 Node.js。
:node_done
echo.
echo ------------------------------------------------------------
echo [3/5] Git
echo ------------------------------------------------------------
git --version >nul 2>&1
if errorlevel 1 goto :git_missing
set "GIT_OK=1"
for /f "delims=" %%V in ('git --version 2^>^&1') do set "GIT_DETAIL=%%V"
echo   [通过] 已检测到 %GIT_DETAIL%。
goto :git_done

:git_missing
echo   [缺失] 未检测到可用的 Git。
:git_done
echo.
echo ------------------------------------------------------------
echo [4/5] Microsoft Edge
echo ------------------------------------------------------------
set "EDGE_CANDIDATE=%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe"
if exist "%EDGE_CANDIDATE%" set "EDGE_APP=%EDGE_CANDIDATE%"
if defined EDGE_APP goto :edge_found

set "EDGE_CANDIDATE=%ProgramFiles%\Microsoft\Edge\Application\msedge.exe"
if exist "%EDGE_CANDIDATE%" set "EDGE_APP=%EDGE_CANDIDATE%"
if defined EDGE_APP goto :edge_found

set "EDGE_CANDIDATE=%LocalAppData%\Microsoft\Edge\Application\msedge.exe"
if exist "%EDGE_CANDIDATE%" set "EDGE_APP=%EDGE_CANDIDATE%"
if defined EDGE_APP goto :edge_found

if not defined EDGE_APP for /f "delims=" %%E in ('where msedge.exe 2^>nul') do set "EDGE_APP=%%E"
if defined EDGE_APP goto :edge_found
echo   [缺失] 未检测到 Microsoft Edge。
goto :edge_done

:edge_found
set "EDGE_OK=1"
echo   [通过] 已检测到 Microsoft Edge。
goto :edge_done

:edge_done
echo.
echo ------------------------------------------------------------
echo [5/5] TCP 3080 端口
echo ------------------------------------------------------------
for /f "tokens=5" %%P in ('netstat -ano -p tcp 2^>nul ^| findstr /R /C:":3080 .*LISTENING"') do call :remember_pid %%P
if "%PORT_BUSY%"=="1" goto :port_busy
echo   [通过] TCP 3080 当前没有被监听，可以使用。
goto :port_done

:port_busy
echo   [占用] TCP 3080 已被监听，PID: %PORT_PIDS%
echo          若这正是你已启动的 DSH，直接使用现有服务即可。
:port_done

echo.
echo ============================================================
echo                        检 测 结 论
echo ============================================================
echo.
echo 【缺失项】
if "%PYTHON_OK%"=="0" echo   - Python：未检测到可用的 Python。
if "%NODE_OK%"=="0" echo   - Node.js：未检测到可用的 Node.js。
if "%GIT_OK%"=="0" echo   - Git：未检测到可用的 Git。
if "%EDGE_OK%"=="0" echo   - Microsoft Edge：未检测到浏览器。
if "%PYTHON_OK%%NODE_OK%%GIT_OK%%EDGE_OK%"=="1111" echo   无，四项基础工具均已就绪。
if "%PORT_BUSY%"=="1" echo.
if "%PORT_BUSY%"=="1" echo 【端口提醒】
if "%PORT_BUSY%"=="1" echo   - TCP 3080 正被 PID %PORT_PIDS% 监听；请确认它是不是你已启动的 DSH。
echo.
echo 【修复建议】
if "%PYTHON_OK%%NODE_OK%%GIT_OK%%EDGE_OK%%PORT_BUSY%"=="11110" goto :all_good
if "%PYTHON_OK%"=="0" echo   - Python：到 python.org 下载 Windows 安装包，安装时勾选“Add python.exe to PATH”；重开终端后执行 python --version 或 py -3 --version。
if "%NODE_OK%"=="0" echo   - Node.js：到 nodejs.org 安装当前 LTS 版；安装后重开终端并执行 node --version，同时确认版本符合你所装 DSH 的 engines.node 要求。
if "%GIT_OK%"=="0" echo   - Git：到 git-scm.com/download/win 下载安装，或执行 winget install --id Git.Git -e --source winget；重开终端后执行 git --version。
if "%EDGE_OK%"=="0" echo   - Microsoft Edge：到 microsoft.com/edge 下载安装，或执行 winget install --id Microsoft.Edge -e --source winget；装好后重新运行本脚本。
if "%PORT_BUSY%"=="1" echo   - 3080 端口：执行 netstat -ano -p tcp ^| findstr ":3080 " 找到 PID，再在任务管理器确认占用程序。若确认是自己遗留的旧进程，结束它后重试；不要结束不认识的系统或办公进程。若 DSH 已正常监听 3080，直接打开 http://127.0.0.1:3080 。确需另起实例时可改用空闲端口，例如：dsh --profile web --port 3081。
goto :advice_done

:all_good
echo   环境已就绪，无需修复。安装新工具前建议先备份，避免多个版本互相覆盖。
:advice_done

echo.
echo ============================================================
echo 检测完成：请按上方“缺失项”和“修复建议”逐项处理。
echo 小提示：不是每个工具都是 DSH 的硬性前置条件，按实际功能取舍。
echo ============================================================
echo.
pause
endlocal
exit /b 0

:remember_pid
if "%PORT_BUSY%"=="0" goto :remember_first
set "PORT_PIDS=%PORT_PIDS%, %1"
exit /b 0

:remember_first
set "PORT_PIDS=%1"
set "PORT_BUSY=1"
exit /b 0
