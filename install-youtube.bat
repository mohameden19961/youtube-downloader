@echo off
setlocal EnableExtensions

echo ======================================
echo    Installation YouTube Downloader
echo ======================================
echo.

:: Etape 1 - Creer le dossier scripts
echo [1/5] Creation du dossier scripts...
set "SCRIPT_DIR=%USERPROFILE%\scripts"
if not exist "%SCRIPT_DIR%" mkdir "%SCRIPT_DIR%"
if errorlevel 1 (
  echo ERREUR - Impossible de creer le dossier : %SCRIPT_DIR%
  pause
  exit /b 1
)
echo OK - Dossier : %SCRIPT_DIR%
echo.

:: Etape 2 - Telecharger yt-dlp.exe directement
echo [2/5] Telechargement de yt-dlp.exe...
powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -Uri 'https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp.exe' -OutFile '%SCRIPT_DIR%\yt-dlp.exe'"
if errorlevel 1 (
  echo ERREUR - Echec du telechargement de yt-dlp.exe
  pause
  exit /b 1
)
echo OK - yt-dlp.exe telecharge
echo.

:: Etape 3 - Installer ffmpeg (fusion video + audio)
echo [3/5] Installation de ffmpeg...
if not exist "%SCRIPT_DIR%\ffmpeg.exe" (
  powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; $tmp = Join-Path $env:TEMP 'yt-ffmpeg.zip'; Invoke-WebRequest -UseBasicParsing -Uri 'https://www.gyan.dev/ffmpeg/builds/ffmpeg-release-essentials.zip' -OutFile $tmp; Add-Type -AssemblyName System.IO.Compression.FileSystem; $zip = [IO.Compression.ZipFile]::OpenRead($tmp); $entry = $zip.Entries | Where-Object { $_.Name -eq 'ffmpeg.exe' } | Select-Object -First 1; [IO.Compression.ZipFileExtensions]::ExtractToFile($entry, '%SCRIPT_DIR%\ffmpeg.exe', $true); $zip.Dispose(); Remove-Item $tmp -Force"
)
if not exist "%SCRIPT_DIR%\ffmpeg.exe" (
  echo ERREUR - Echec de l'installation de ffmpeg
  pause
  exit /b 1
)
echo OK - ffmpeg installe
echo.

:: Etape 4 - Creer le fichier youtube.bat
echo [4/5] Creation du raccourci "youtube"...
> "%SCRIPT_DIR%\youtube.bat" (
  echo @echo off
  echo "%%~dp0yt-dlp.exe" %%*
)
if errorlevel 1 (
  echo ERREUR - Impossible de creer le raccourci youtube
  pause
  exit /b 1
)
echo OK - Raccourci cree
echo.

:: Etape 5 - Ajouter au PATH (sans duplication/troncature)
echo [5/5] Ajout au PATH...
powershell -NoProfile -ExecutionPolicy Bypass -Command "$d='%SCRIPT_DIR%'; $p=[Environment]::GetEnvironmentVariable('Path','User'); if([string]::IsNullOrEmpty($p)){ [Environment]::SetEnvironmentVariable('Path',$d,'User') } elseif(($p -split ';') -notcontains $d){ [Environment]::SetEnvironmentVariable('Path',($p.TrimEnd(';') + ';' + $d),'User') }"
if errorlevel 1 (
  echo ERREUR - Impossible de mettre a jour le PATH
  pause
  exit /b 1
)
echo OK - PATH mis a jour
echo.

:: Verification
echo ======================================
echo    Test de yt-dlp...
echo ======================================
"%SCRIPT_DIR%\yt-dlp.exe" --version
if errorlevel 1 (
  echo ERREUR - yt-dlp.exe ne se lance pas correctement
  pause
  exit /b 1
)
echo.

echo ======================================
echo    Installation terminee !
echo ======================================
echo.
echo Ferme ce CMD et rouvre-le, puis tape :
echo.
echo    youtube "https://youtu.be/XXXX"
echo.
echo ======================================
pause
