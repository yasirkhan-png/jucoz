@echo off
setlocal
cd /d "%~dp0"
title Kivora Website
where node >nul 2>nul
if errorlevel 1 (
  echo Node.js is required. Install Node.js 20.19 or newer from https://nodejs.org/ and then double-click this file again.
  pause
  exit /b 1
)
node -e "const [m,n]=process.versions.node.split('.').map(Number);process.exit(m>20||(m===20&&n>=19)?0:1)"
if errorlevel 1 (
  echo Please install Node.js 20.19 or newer from https://nodejs.org/.
  pause
  exit /b 1
)
if not exist "node_modules\tsx\dist\cli.mjs" (
  echo First run: installing the website dependencies. This can take a few minutes...
  call npm ci
  if errorlevel 1 (
    echo Dependency installation failed. Check your internet connection and Node.js installation.
    pause
    exit /b 1
  )
)
start "Kivora browser" powershell -NoProfile -ExecutionPolicy Bypass -Command "$u='http://localhost:3000'; for($i=0;$i -lt 180;$i++){try{$r=Invoke-WebRequest -UseBasicParsing -TimeoutSec 2 $u; if($r.StatusCode -eq 200){Start-Process $u; exit 0}}catch{}; Start-Sleep -Seconds 2}; [System.Windows.Forms.MessageBox]::Show('Kivora is taking longer to start. Wait for the setup window, then open http://localhost:3000','Kivora')"
echo Starting Kivora. Keep this window open while you use the website.
call npm run local
if errorlevel 1 (
  echo Kivora stopped with an error. Read the messages above, then contact the project administrator.
  pause
)
endlocal
