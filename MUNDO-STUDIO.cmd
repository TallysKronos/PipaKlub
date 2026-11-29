@echo off
cd /d "%~dp0"
start "Mundo Studio" node tools\mundo-studio\server.mjs
start "" "http://127.0.0.1:5258/"

