@echo off
setlocal EnableExtensions
cd /d "%~dp0"
title Update Generator Prompt Worksheet di GitHub
echo ============================================
echo  Update situs yang SUDAH ADA di GitHub
echo ============================================
echo.

where git >nul 2>nul
if errorlevel 1 goto NOGIT

set "WORK=_repo"
set "URL="
if exist ".git" goto INPLACE

if exist ".deploy.cfg" set /p URL=<.deploy.cfg
if defined URL goto HAVEURL
:ASK
set "URL="
set /p URL=Alamat repository GitHub (contoh USERNAME/NAMA-REPO): 
if not defined URL goto ASK
goto PARSE

:HAVEURL
echo Repository tersimpan: %URL%
set "IN="
set /p IN=Tekan Enter untuk memakai repository ini, atau ketik alamat baru: 
if defined IN set "URL=%IN%"
goto PARSE

:INPLACE
set "WORK=."
for /f "delims=" %%u in ('git remote get-url origin 2^>nul') do set "URL=%%u"
if not defined URL goto NOREMOTE

:PARSE
set "R=%URL%"
set "R=%R:https://github.com/=%"
set "R=%R:http://github.com/=%"
set "R=%R:git@github.com:=%"
if /i "%R:~-4%"==".git" set "R=%R:~0,-4%"
if "%R:~-1%"=="/" set "R=%R:~0,-1%"
set "GHUSER="
set "REPO="
for /f "tokens=1,2 delims=/" %%a in ("%R%") do set "GHUSER=%%a" & set "REPO=%%b"
if not defined GHUSER goto BADURL
if not defined REPO goto BADURL
set "CLONE=https://github.com/%GHUSER%/%REPO%.git"
set "SITE=https://%GHUSER%.github.io/%REPO%/"
if /i "%REPO%"=="%GHUSER%.github.io" set "SITE=https://%GHUSER%.github.io/"
>"%~dp0.deploy.cfg" echo %GHUSER%/%REPO%
echo.
echo Repository   : %GHUSER%/%REPO%
echo Alamat situs : %SITE%
echo.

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
goto STEP1
:ASKMAIL
set /p GE=Email GitHub kamu: 
git config --global user.email "%GE%"

:STEP1
if "%WORK%"=="." goto PULL
echo [1/4] Mengunduh isi repository dari GitHub...
if exist "_repo" rmdir /s /q "_repo"
git clone "%CLONE%" "_repo"
if errorlevel 1 goto CLONEFAIL
goto COPY

:PULL
echo [1/4] Menyamakan dengan versi terbaru di GitHub...
git pull --rebase --autostash
if errorlevel 1 goto PULLFAIL

:COPY
if "%WORK%"=="." goto BUILD
echo [2/4] Menyalin file terbaru ke repository...
robocopy "%~dp0." "_repo" /E /XD .git _repo /XF .deploy.cfg /NFL /NDL /NJH /NJS /NP >nul
if errorlevel 8 goto COPYFAIL
(call )

:BUILD
echo [3/4] Menyiapkan index.html (alamat pratinjau WhatsApp)...
if not exist "%WORK%\index.template.html" goto NOTEMPLATE
powershell -NoProfile -Command "$t=[IO.File]::ReadAllText('%WORK%\index.template.html');$t=$t.Replace('__SITE_URL__','%SITE%');[IO.File]::WriteAllText('%WORK%\index.html',$t,(New-Object Text.UTF8Encoding($false)))"
if errorlevel 1 echo [PERINGATAN] Gagal menyiapkan index.html lewat PowerShell. Pratinjau WhatsApp mungkin tidak muncul.
:NOTEMPLATE

echo [4/4] Mengirim perubahan ke GitHub...
git -C "%WORK%" add -A
git -C "%WORK%" diff --cached --quiet
if not errorlevel 1 goto NOCHANGE
git -C "%WORK%" commit -m "Update generator prompt worksheet"
if errorlevel 1 goto COMMITFAIL
set "BR="
for /f "delims=" %%b in ('git -C "%WORK%" rev-parse --abbrev-ref HEAD') do set "BR=%%b"
git -C "%WORK%" push origin %BR%
if errorlevel 1 goto PUSHFAIL

:DONE
if exist "_repo" rmdir /s /q "_repo"
echo.
echo ============================================
echo  Selesai. File di GitHub sudah diperbarui.
echo  Situs (aktif 1-3 menit): %SITE%
echo ============================================
echo Jika tampilan belum berubah, tekan Ctrl+F5 di browser.
echo Pratinjau WhatsApp lama tersimpan di cache: kirim link dengan tambahan ?v=3 di belakangnya.
goto END

:NOCHANGE
if exist "_repo" rmdir /s /q "_repo"
echo.
echo Tidak ada perubahan: file di GitHub sudah sama dengan file di folder ini.
goto END

:NOGIT
echo [ERROR] Git belum terpasang. Unduh di https://git-scm.com/download/win
goto END

:NOREMOTE
echo [ERROR] Folder ini repository git tetapi belum punya alamat remote origin.
echo Hapus folder .git di sini, lalu jalankan lagi skrip ini.
goto END

:BADURL
echo [ERROR] Alamat repository tidak dikenali: %URL%
echo Tulis seperti ini: USERNAME/NAMA-REPO
del ".deploy.cfg" >nul 2>nul
goto END

:CLONEFAIL
echo.
echo [ERROR] Gagal mengunduh repository %GHUSER%/%REPO%.
echo Periksa: nama repository benar, repository ada, dan kamu sudah login GitHub bila repository private.
goto END

:PULLFAIL
echo.
echo [ERROR] Gagal menyamakan dengan GitHub (kemungkinan ada perubahan yang bentrok).
echo Selesaikan dulu bentrokan di folder ini, atau hapus folder .git agar skrip memakai salinan baru.
goto END

:COPYFAIL
echo [ERROR] Gagal menyalin file ke folder _repo.
goto END

:COMMITFAIL
echo [ERROR] Commit gagal. Periksa nama dan email git kamu.
goto END

:PUSHFAIL
echo.
echo [ERROR] Gagal mengirim ke GitHub. Penyebab umum:
echo  - belum login GitHub (jendela login muncul saat pertama kali)
echo  - tidak punya izin menulis ke repository ini
echo  - ada perubahan baru di GitHub: jalankan skrip ini sekali lagi
echo Salinan kerja disimpan di folder _repo untuk dicek.
goto END

:END
echo.
pause
endlocal
