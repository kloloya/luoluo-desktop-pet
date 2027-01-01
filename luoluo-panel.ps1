# 洛洛面板（无 exe：UI 在内存里编译，走 PowerShell 宿主，避免应用控制策略拦截）
$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

Add-Type @"
using System;
using System.Runtime.InteropServices;
public class AUMX {
    [DllImport("shell32.dll", CharSet = CharSet.Unicode)]
    public static extern int SetCurrentProcessExplicitAppUserModelID(string id);
}
"@
[void][AUMX]::SetCurrentProcessExplicitAppUserModelID('Shinymoon.Luoluo.Panel')

$root = $PSScriptRoot
$code = [IO.File]::ReadAllText((Join-Path $root 'LuoluoPanel3.cs'), [Text.Encoding]::UTF8)
Add-Type -TypeDefinition $code -ReferencedAssemblies System.Windows.Forms, System.Drawing, System.dll -Language CSharp

$mutex = New-Object System.Threading.Mutex($false, 'LuoluoPanelSingle')
$owned = $false
try { $owned = $mutex.WaitOne(0) }
catch [System.Threading.AbandonedMutexException] { $owned = $true }
if (-not $owned) { exit }

[System.Windows.Forms.Application]::EnableVisualStyles()
[System.Windows.Forms.Application]::SetCompatibleTextRenderingDefault($false)
$form = New-Object LuoluoPanel

# ---- 托盘图标 ----
$script:tray = New-Object System.Windows.Forms.NotifyIcon
$icoPath = Join-Path $root 'luoluo.ico'
if (Test-Path $icoPath) {
    try { $script:tray.Icon = New-Object System.Drawing.Icon $icoPath } catch { }
}
if (-not $script:tray.Icon) { $script:tray.Icon = [System.Drawing.SystemIcons]::Application }
$script:tray.Text = '克劳洛娅'
$script:tray.Visible = $true

$menu = New-Object System.Windows.Forms.ContextMenuStrip

$miShow = $menu.Items.Add('显示面板')
$miShow.Add_Click({
    $form.Show(); $form.WindowState = 'Normal'; $form.Activate()
})

$miHide = $menu.Items.Add('隐藏到托盘')
$miHide.Add_Click({ $form.Hide() })

[void]$menu.Items.Add((New-Object System.Windows.Forms.ToolStripSeparator))

$miCall = $menu.Items.Add('叫她')
$miCall.Add_Click({
    try { Start-Process powershell.exe -ArgumentList @('-NoProfile','-ExecutionPolicy','Bypass','-WindowStyle','Hidden','-File',(Join-Path $root 'luoluo-proactive.ps1'),'-Once','-Called') -WindowStyle Hidden } catch { }
})

$miPause = $menu.Items.Add('暂停 / 继续')
$miPause.Add_Click({
    $pf = Join-Path $root 'data\paused.flag'
    try {
        if (Test-Path $pf) { Remove-Item $pf -Force } else { Set-Content -Path $pf -Value (Get-Date).ToString('o') -Encoding UTF8 }
    } catch { }
})

[void]$menu.Items.Add((New-Object System.Windows.Forms.ToolStripSeparator))

$miExit = $menu.Items.Add('退出面板（全部停止）')
$miExit.Add_Click({
    try {
        Start-Process powershell.exe -ArgumentList @('-NoProfile','-ExecutionPolicy','Bypass','-WindowStyle','Hidden','-File',(Join-Path $root 'luoluo-proactive.ps1'),'-Stop') -WindowStyle Hidden -Wait
    } catch { }
    $script:tray.Visible = $false
    $script:tray.Dispose()
    [System.Windows.Forms.Application]::Exit()
})

$script:tray.ContextMenuStrip = $menu
$script:tray.Add_MouseDoubleClick({
    if ($form.Visible) { $form.Hide() } else { $form.Show(); $form.WindowState = 'Normal'; $form.Activate() }
})

# 最小化时收到托盘
$form.Add_Resize({
    if ($form.WindowState -eq 'Minimized') { $form.Hide() }
})

# 退出时清理托盘
$form.Add_FormClosed({ try { $script:tray.Visible = $false; $script:tray.Dispose() } catch { } })

[System.Windows.Forms.Application]::Run($form)
