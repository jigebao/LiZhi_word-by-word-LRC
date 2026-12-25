@echo off
chcp 65001 >nul
setlocal

REM 支持拖入文件/文件夹，或双击后手动输入路径
set "INPUT=%~1"
if "%INPUT%"=="" set /p INPUT=请拖入或粘贴 .lrc 文件 / 文件夹路径后回车:
set "INPUT=%INPUT:"=%"

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$in = '%INPUT%';" ^
  "if (-not (Test-Path -LiteralPath $in)) { Write-Host '路径不存在！'; exit }" ^
  "if ((Get-Item -LiteralPath $in) -is [System.IO.DirectoryInfo]) { $outDir = $in + '_逐行歌词'; $files = Get-ChildItem -LiteralPath $in -Filter *.lrc } else { $outDir = Join-Path (Split-Path $in) '逐行歌词'; $files = @(Get-Item -LiteralPath $in) };" ^
  "New-Item -ItemType Directory -Force -Path $outDir | Out-Null;" ^
  "$enc = New-Object System.Text.UTF8Encoding($false);" ^
  "foreach ($f in $files) {" ^
  "  $text = [System.IO.File]::ReadAllText($f.FullName);" ^
  "  $lines = $text -split '\r?\n' | ForEach-Object {" ^
  "    $l = $_ -replace '<\d+:\d+(\.\d+)?>|<\d+>', '' -replace '[ \t]{2,}', ' ';" ^
  "    $l.Trim()" ^
  "  } | Where-Object { $_ -ne '' };" ^
  "  $outFile = Join-Path $outDir $f.Name;" ^
  "  [System.IO.File]::WriteAllLines($outFile, $lines, $enc);" ^
  "  Write-Host ('已转换: ' + $f.Name)" ^
  "};" ^
  "Write-Host ('全部完成！输出目录: ' + $outDir)"

pause
