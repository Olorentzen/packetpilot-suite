@echo off
echo Building PacketPilot Suite release...
docker compose build 2>nul
if errorlevel 1 (
    echo Docker build failed. Check your Docker installation.
    pause
    exit /b 1
)
echo Creating release package...
powershell -Command "Compress-Archive -Path docker-compose.yml,Makefile,init.sh,init.bat,release.bat,README.md,.env.example,keys,docs -DestinationPath packetpilot-suite.zip -Force"
echo Done: packetpilot-suite.zip
pause
