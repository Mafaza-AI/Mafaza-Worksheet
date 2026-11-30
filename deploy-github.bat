@echo off
setlocal EnableExtensions
cd /d "%~dp0"
title Deploy Generator Prompt Worksheet ke GitHub Pages
echo ============================================
echo  Deploy Generator Prompt Worksheet (GitHub)
echo ============================================
echo.

where git >nul 2>nul
if errorlevel 1 (
  echo [ERROR] Git belum terpasang. Unduh di https://git-scm.com/download/win
  pause
  exit /b 1
)

set "GHUSER="
set /p GHUSER=Username GitHub: 
if "%GHUSER%"=="" (
  echo Username tidak boleh kosong.
  pause
  exit /b 1
)
set "REPO="
set /p REPO=Nama repository [worksheet-prompt-generator]: 
if "%REPO%"=="" set "REPO=worksheet-prompt-generator"

set "GN="
for /f "delims=" %%A in ('git config user.name 2^>nul') do set "GN=%%A"
if "%GN%"=="" goto ASKNAME
goto CHECKMAIL
:ASKNAME
set /p GN=Nama untuk git commit: 
git config --global user.name "%GN%"

:CHECKMAIL
set "GE="
for /f "delims=" %%A in ('git config user.email 2^>nul') do set "GE=%%A"
if "%GE%"=="" goto ASKMAIL
goto INIT
:ASKMAIL
set /p GE=Email GitHub kamu: 
git config --global user.email "%GE%"

:INIT
if not exist ".git" git init
git branch -M main
set "SITE=https://%GHUSER%.github.io/%REPO%/"
if /i "%REPO%"=="%GHUSER%.github.io" set "SITE=https://%GHUSER%.github.io/"
if not exist "Mafaza_GP.png" echo [PERINGATAN] File Mafaza_GP.png tidak ditemukan di folder ini.
(call )
if exist "index.template.html" powershell -NoProfile -Command "$t=[IO.File]::ReadAllText('index.template.html');$t=$t.Replace('__SITE_URL__','%SITE%');[IO.File]::WriteAllText('index.html',$t,(New-Object Text.UTF8Encoding($false)))"
if errorlevel 1 echo [PERINGATAN] Gagal menyiapkan index.html lewat PowerShell. Pratinjau WhatsApp mungkin tidak muncul.
git add .
git commit -m "Deploy generator prompt worksheet"

where gh >nul 2>nul
if errorlevel 1 goto MANUAL

echo.
echo GitHub CLI ditemukan. Memakai mode otomatis...
gh auth status >nul 2>nul
if errorlevel 1 gh auth login
gh repo create "%REPO%" --public --source=. --remote=origin --push
if errorlevel 1 goto MANUAL
gh api -X POST "repos/%GHUSER%/%REPO%/pages" -f "source[branch]=main" -f "source[path]=/" >nul 2>nul
goto DONE

:MANUAL
echo.
echo --------------------------------------------
echo  Mode manual
echo --------------------------------------------
echo 1. Buat repository KOSONG di halaman yang akan terbuka:
echo    nama: %REPO% , pilih Public, jangan centang README.
start "" "https://github.com/new"
echo 2. Setelah repository dibuat, tekan tombol apa saja di sini.
pause >nul
git remote remove origin >nul 2>nul
git remote add origin "https://github.com/%GHUSER%/%REPO%.git"
git push -u origin main
if errorlevel 1 (
  echo.
  echo [ERROR] Push gagal. Periksa username, nama repository, atau login GitHub kamu.
  pause
  exit /b 1
)
echo.
echo 3. Aktifkan Pages: Settings ^> Pages ^> Source: Deploy from a branch ^> main ^> / (root) ^> Save.
start "" "https://github.com/%GHUSER%/%REPO%/settings/pages"

:DONE
echo.
echo ============================================
echo  Selesai. Alamat situs (aktif 1-3 menit):
echo  https://%GHUSER%.github.io/%REPO%/
echo ============================================
echo.
echo Catatan: WhatsApp menyimpan pratinjau lama. Jika gambar belum muncul,
echo kirim link dengan tambahan ?v=2 di belakangnya.
pause
endlocal
