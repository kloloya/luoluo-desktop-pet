@echo off
chcp 65001 >nul
cd /d "%~dp0"
echo ==================================
echo   洛洛桌宠 ^| 第一次使用
echo ==================================
echo.

if not exist "data" mkdir "data"
echo [1/3] 建好 data 目录

if not exist "data\facts.txt" if exist "data-sample\facts.example.txt" copy "data-sample\facts.example.txt" "data\facts.txt" >nul
if not exist "data\memes.txt" if exist "data-sample\memes.example.txt" copy "data-sample\memes.example.txt" "data\memes.txt" >nul
if not exist "data\myphrases.txt" if exist "data-sample\myphrases.example.txt" copy "data-sample\myphrases.example.txt" "data\myphrases.txt" >nul
echo [2/3] 复制示例数据（facts / memes / myphrases）

set MATE=%USERPROFILE%\AppData\LocalLow\Shinymoon\MateEngineX
if not exist "%MATE%" mkdir "%MATE%" >nul 2>nul
if not exist "%MATE%\ZomeAI_prompt.txt" if exist "data-sample\人设模板-ZomeAI_prompt.txt" (
    copy "data-sample\人设模板-ZomeAI_prompt.txt" "%MATE%\ZomeAI_prompt.txt" >nul
    echo       没找到人设，已放一份默认的（可以自己改）
)
if exist "%MATE%\ZomeAI_prompt.txt" (
    echo [3/3] 找到 MateEngine 配置：OK
) else (
    echo [3/3] 没找到 MateEngine 配置：
    echo        %MATE%
    echo        请先装 MateEngine 并配好它的 LLM 接口，或者填 config.json 指向别处。
)

echo.
echo 启动面板...
start "" wscript.exe "launch-panel.vbs"
echo.
echo 完成。面板出来后在托盘里，双击可以显示 / 隐藏。
echo 要让她说话，点面板上的「叫她」。
echo.
pause
