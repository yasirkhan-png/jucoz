#!/bin/bash
cd "$(dirname "$0")"
if ! command -v node >/dev/null 2>&1; then
  osascript -e 'display dialog "Install Node.js 20.19 or newer from nodejs.org, then double-click this file again." buttons {"OK"} with icon caution'
  open 'https://nodejs.org/'
  exit 1
fi
NODE_OK="$(node -e 'const [m,n]=process.versions.node.split(".").map(Number);process.stdout.write(m>20||(m===20&&n>=19)?"yes":"no")')"
if [ "$NODE_OK" != "yes" ]; then
  osascript -e 'display dialog "Please install Node.js 20.19 or newer, then try again." buttons {"OK"} with icon caution'
  open 'https://nodejs.org/'
  exit 1
fi
if [ ! -f node_modules/tsx/dist/cli.mjs ]; then
  echo 'First run: installing Kivora dependencies…'
  npm ci || { echo 'Install failed. Check your internet and Node.js installation.'; read -r; exit 1; }
fi
( for i in {1..180}; do
    if curl -fsS http://localhost:3000/ >/dev/null 2>&1; then open http://localhost:3000; exit 0; fi
    sleep 2
  done
  osascript -e 'display dialog "Kivora is still starting. When ready, open http://localhost:3000." buttons {"OK"}'
) &
echo 'Starting Kivora. Keep this window open while you use the website.'
npm run local
