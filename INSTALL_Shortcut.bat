@echo off
setlocal EnableExtensions DisableDelayedExpansion
title Simple Editing Video

rem ====================================================================
rem  SATU FILE untuk semuanya. Cukup double klik file ini:
rem   - Desktop langsung mendapat ikon "Simple Editing Video" (berlogo).
rem   - Ikon itu mencari aplikasinya berdasarkan NAMA: file, folder, atau
rem     gambar yang namanya memuat "simple" + "video" + "edit" (urutan,
rem     spasi, _ , - , huruf besar/kecil, dan salah ketik "edting" tidak
rem     masalah), di lokasi mana pun.
rem  Tanpa admin, tanpa registry, tanpa startup entry, tanpa download.
rem  File ini boleh dihapus setelah ikon Desktop muncul.
rem ====================================================================

set "DEST=%LOCALAPPDATA%\SimpleEditingVideo_Launcher"
set "CACHE=%DEST%\lokasi.txt"
set "ME=%~f0"
set "HERE=%~dp0"
set "TANDA=Simple Editing Video"
set "FOUND="
if /i "%~1"=="/tanya" goto tanya
if /i "%~1"=="/buka" goto buka
if /i "%~dp0"=="%DEST%\" goto buka

rem ============================ MODE PASANG ============================
:pasang
set "SEV_NAME=Simple Editing Video"
set "SEV_SELF=%~f0"
set "SEV_DEST=%DEST%"
set "SEV_ICO=%DEST%\Simple_Editing_Video.ico"
set "SEV_TARGET=%DEST%\Buka_Simple_Editing_Video.bat"

if not exist "%DEST%\" md "%DEST%" >nul 2>&1
copy /y "%~f0" "%SEV_TARGET%" >nul 2>&1
if not exist "%SEV_TARGET%" goto gagal

rem cari di sekitar file ini (+ sub-folder + folder induk), lalu ingat lokasinya
call :scan "%HERE%"
if not defined FOUND call :cek "%HERE%..\"
if defined FOUND call :simpan

powershell -NoLogo -NoProfile -NonInteractive -Command "$ErrorActionPreference='SilentlyContinue'; try { $t=[IO.File]::ReadAllLines($env:SEV_SELF) | Where-Object { $_ -match '^::ICO:[A-Za-z0-9+/=]+$' } | ForEach-Object { $_.Substring(6) }; [IO.File]::WriteAllBytes($env:SEV_ICO,[Convert]::FromBase64String(($t -join ''))) } catch { }; try { Get-ChildItem -LiteralPath $env:SEV_DEST | Unblock-File } catch { }; $ErrorActionPreference='Stop'; $d=[Environment]::GetFolderPath('Desktop'); $s=(New-Object -ComObject WScript.Shell).CreateShortcut((Join-Path $d ($env:SEV_NAME+'.lnk'))); $s.TargetPath=$env:SEV_TARGET; $s.Arguments='/buka'; $s.WorkingDirectory=$env:SEV_DEST; if (Test-Path -LiteralPath $env:SEV_ICO) { $s.IconLocation=$env:SEV_ICO+',0' }; $s.WindowStyle=7; $s.Description='Simple Editing Video'; $s.Save()" >nul 2>&1
if errorlevel 1 goto gagal

echo.
echo  Selesai. Ikon "Simple Editing Video" sudah ada di Desktop.
echo  Ikon boleh disalin, dipindah, atau di-pin ke taskbar / Start.
echo  Aplikasinya boleh dipindah ke mana saja, akan ditemukan lewat namanya.
timeout /t 4 >nul 2>&1
exit /b

:gagal
echo.
echo  Ikon belum bisa dibuat otomatis. Coba jalankan file ini sekali lagi.
timeout /t 8 >nul 2>&1
exit /b

rem ============================ MODE BUKA ==============================
:buka
call :scan "%HERE%"
if defined FOUND goto jalan
call :cek "%HERE%..\"
if defined FOUND goto jalan

set "NEEDCACHE=1"

rem lokasi yang diingat dari sebelumnya
if exist "%CACHE%" for /f "usebackq delims=" %%L in ("%CACHE%") do if exist "%%L" call :bat "%%L"
if defined FOUND goto jalan

rem folder umum
call :cek "%USERPROFILE%\"
if defined FOUND goto jalan
for %%P in ("%USERPROFILE%\Desktop" "%USERPROFILE%\Downloads" "%USERPROFILE%\Documents" "%USERPROFILE%\Videos" "%USERPROFILE%\Pictures" "%USERPROFILE%\OneDrive" "%PUBLIC%\Desktop" "%PUBLIC%\Documents") do if not defined FOUND call :scan "%%~P"
if defined FOUND goto jalan

rem pencarian lebih luas: folder sistem dan AppData dilewati supaya cepat
echo.
echo  Mencari "Simple Editing Video" berdasarkan nama (folder sistem dilewati)...
echo  Hanya sekali ini, lokasinya akan diingat.
echo.
for /d %%T in ("%USERPROFILE%\*") do if not defined FOUND if /i not "%%~nxT"=="AppData" call :cari "%%~fT"
if defined FOUND goto jalan
for %%L in (C D E F G H I J K L M N O P Q R S T U V W X Y Z) do if not defined FOUND if exist "%%L:\" call :drive %%L
if defined FOUND goto jalan
goto tidakada

:drive
call :cek "%~1:\"
for /d %%T in ("%~1:\*") do if not defined FOUND call :topdir "%%~fT"
exit /b

:topdir
set "N=%~nx1"
for %%X in ("Windows" "Program Files" "Program Files (x86)" "ProgramData" "$Recycle.Bin" "System Volume Information" "Recovery" "MSOCache" "PerfLogs" "Config.Msi" "Users" "Documents and Settings" "WindowsApps") do if /i "%N%"=="%%~X" exit /b
call :cari "%~f1"
exit /b

rem cari ke seluruh isi folder (rekursif), hanya berdasarkan nama
:cari
echo  Memeriksa %~1
for /f "delims=" %%F in ('dir /s /b "%~1\*simple*video*" "%~1\*video*simple*" 2^>nul') do call :cocok "%%F" & if defined FOUND exit /b
exit /b

rem cari di folder ini + 2 tingkat sub-folder
:scan
set "S=%~1"
if not "%S:~-1%"=="\" set "S=%S%\"
call :cek "%S%"
if defined FOUND exit /b
for /d %%D in ("%S%*") do call :cek "%%~fD"
if defined FOUND exit /b
for /d %%D in ("%S%*") do for /d %%E in ("%%~fD\*") do call :cek "%%~fE"
exit /b

rem cek satu folder: file dan folder yang namanya mirip
:cek
set "D=%~1"
if not "%D:~-1%"=="\" set "D=%D%\"
for %%F in ("%D%*simple*video*" "%D%*video*simple*") do call :cocok "%%~fF"
if defined FOUND exit /b
for /d %%F in ("%D%*simple*video*" "%D%*video*simple*") do call :cocok "%%~fF"
exit /b

rem nama harus memuat simple + video + edit (edi / edt), huruf besar-kecil bebas
:nama
echo "%~1"| findstr /i /c:"simple" >nul || exit /b 1
echo "%~1"| findstr /i /c:"video" >nul || exit /b 1
echo "%~1"| findstr /i /c:"edi" /c:"edt" >nul || exit /b 1
exit /b 0

rem satu hasil yang namanya cocok: file .bat/.cmd, folder, atau file lain (gambar, dll)
:cocok
if defined FOUND exit /b
call :nama "%~nx1" || exit /b
if /i "%~x1"==".lnk" exit /b
if /i "%~x1"==".url" exit /b
if /i "%~x1"==".ico" exit /b
echo "%~f1"| findstr /i /c:"SimpleEditingVideo_Launcher" >nul && exit /b
if exist "%~f1\" goto cocokfolder
if /i "%~x1"==".bat" call :bat "%~f1" & exit /b
if /i "%~x1"==".cmd" call :bat "%~f1" & exit /b
call :rumah "%~dp1"
if defined FOUND exit /b
call :rumah "%~dp1..\"
exit /b
:cocokfolder
call :rumah "%~f1"
exit /b

rem cari file yang bisa dijalankan di dalam sebuah folder (+ 1 tingkat sub-folder)
:rumah
set "R=%~1"
if not "%R:~-1%"=="\" set "R=%R%\"
for %%X in ("%R%*.bat" "%R%*.cmd") do call :namabat "%%~fX"
if defined FOUND exit /b
for %%X in ("%R%*.bat" "%R%*.cmd") do call :isibat "%%~fX"
if defined FOUND exit /b
for /d %%Q in ("%R%*") do for %%X in ("%%~fQ\*.bat" "%%~fQ\*.cmd") do call :namabat "%%~fX"
if defined FOUND exit /b
for /d %%Q in ("%R%*") do for %%X in ("%%~fQ\*.bat" "%%~fQ\*.cmd") do call :isibat "%%~fX"
exit /b

:namabat
call :nama "%~nx1" && call :bat "%~f1"
exit /b

:isibat
findstr /c:"%TANDA%" "%~f1" >nul 2>&1 && call :bat "%~f1"
exit /b

rem terima file .bat sebagai tujuan (bukan launcher ini sendiri)
:bat
if defined FOUND exit /b
if not exist "%~f1" exit /b
if /i "%~f1"=="%ME%" exit /b
findstr /i /c:"SimpleEditingVideo_Launcher" "%~f1" >nul 2>&1 && exit /b
set "FOUND=%~f1"
exit /b

rem hasil seret-dan-lepas manual: file .bat, folder, atau file lain
:manual
set "MANUAL=%MANUAL:"=%"
if not exist "%MANUAL%" exit /b
if exist "%MANUAL%\" call :rumah "%MANUAL%" & exit /b
if /i "%MANUAL:~-4%"==".bat" call :bat "%MANUAL%" & exit /b
if /i "%MANUAL:~-4%"==".cmd" call :bat "%MANUAL%" & exit /b
for %%I in ("%MANUAL%") do call :rumah "%%~dpI"
exit /b

:simpan
if not exist "%DEST%\" md "%DEST%" >nul 2>&1
<nul set /p "=%FOUND%" >"%CACHE%" 2>nul
exit /b

:unblock
set "SEV_PATH=%FOUND%"
powershell -NoLogo -NoProfile -NonInteractive -Command "Unblock-File -LiteralPath $env:SEV_PATH -ErrorAction SilentlyContinue" >nul 2>&1
exit /b

:jalan
set "FDIR="
for %%I in ("%FOUND%") do set "FDIR=%%~dpI"
if defined NEEDCACHE call :simpan
type "%FOUND%:Zone.Identifier" >nul 2>&1 && call :unblock
pushd "%FDIR%" 2>nul
start "" "%FOUND%"
popd
exit

:tidakada
start "Simple Editing Video" "%~f0" /tanya
exit

:tanya
set "NEEDCACHE=1"
cls
echo.
echo  Simple Editing Video tidak ditemukan berdasarkan nama.
echo.
echo  Seret (drag) file atau folder Simple Editing Video ke jendela ini,
echo  lalu tekan Enter. Atau tutup jendela ini untuk membatalkan.
echo.
set "MANUAL="
set /p "MANUAL=> "
if not defined MANUAL exit /b
call :manual
if defined FOUND goto jalan
echo.
echo  Tidak ada file Simple Editing Video yang bisa dijalankan di situ.
pause
exit /b

rem ---- data logo (base64) di bawah ini, jangan diubah ----
::ICO:AAABAAYAEBAAAAAAIAAWAwAAZgAAABgYAAAAACAARgUAAHwDAAAgIAAAAAAgANsGAADCCAAAMDAAAAAAIABXCwAAnQ8AAEBAAAAAACAAFg8AAPQaAAAAAAAAAAAgAGocAAAKKgAAiVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAC3UlEQVR4nI2TS2hd
::ICO:VRSGv73POTfn3pu2pEkhqSbSm0mjYGpxZm2wToOCSBCciY92VnyMHIQOhKLQgSCoQ6WjCM4cqCBqCx0pQaQ1vtIQk2Bu0pvc5Dz2XnsvBxGxHfUffrD4B+v7DfNquWTisx/8Oh710JkgrhUVtSYa/peoVq3BJGle5NK/vnBxcoV5tQbg7Du/PNdoHvpoIDUj3Edq0W5V
::ICO:7ly49vbUZ2by9Z/GH+80bw4dHmzfur0V0tQYFDCA3nNpQET15EPDSW9nr7ixvPOwTaScmRhptadHQ3DOJSreBvHW194SxEYRG/5lKt4655Lp0RDGj7VamcSZdGRQ88Xf7+jiUmVSjYg7KG42Erb7noHMkqWGEJUIpAqf39gwJLkea8eGldopQUyCIN6hwbOzW/LK02O8
::ICO:+cw40Tvu9AoIQhSPOEeCYKIYqZ3atW6fqQdyZk8PUxY1Kh5fOzKrzD0xxicXp3ly6gibW32qsqKqamYfG+bk8Zy1bp/0aA63lrdZXvVY9YgLRHGEEAhRmRxr8/5rj/LN4ibvLtxkY7vk6x/WKCTjaA6pJbLV2yf6EjCEaAjeoTHe/YEoBzx4VtZ3MVmOJWJXN3qcOnGY
::ICO:F2YmKIqSGDxSO4xGEmv47a9dzl+5zkvvfc/65i6urpg7+yCnThxmdaNH2koia3/v4gogCOKUKI7aCVe/XOLy1R/ZK4Ujgw1UBZHIz3902dqDVhIxj7z46cs+ph+7qtRWM7MoKEq7mbHZq8izhEZmkXBglTFQlD428qbJrLxqV1a3qunOkJk719FivySII3pPr7dPK40Q
::ICO:PXVVE70jiqPYL5l7qqPTnSGzstZ1aX9p/bv69PGirAdawdUhmNSoHpjswj0mGwhOtHSaVPv9sv9n91sDMHruyvPZwMCHWWqH72dMXuK2l+r8xldvLBiYt3ApdmYvT4TQPqPimsaoqpq75vwfS9LKWndt+Yu3bsO8/QfvMbNO2972vwAAAABJRU5ErkJggolQTkcNChoK
::ICO:AAAADUlIRFIAAAAYAAAAGAgGAAAA4Hc9+AAABQ1JREFUeJyVlk9sXUcVxn9n5t77nu04duzUidM2SVXiVoWUWpEpsIKoCAmpQEAEitoVXSAWQMSOjZMFbJCqCKmwggUUKhIjFi0rQCmqFKlqE1HREJw2aomLnfgvSd579907c+aweC9/mkZR+kmfNNKde76ZOeebOUIP
::ICO:Alh/zIFfLE2o1llVDJjWpXAH+GLAGnUp3hfxT9+bXL7xxQTEpDeA2dnD8sbYs983/DOkeH9KKb9T4FvhnAt4/74ze2Hf+r1HjxyRBCYyO2vuFXD5wPnjxeZ7vkp9laTxo8S+DvEZUgxTXVl+6cEtl78+ubhPBWD/T87+YHxi8qiUK/VGJ2ZmyB3P5TYwQMC2bMqDNbc2
::ICO:1lcWf/S3Hz/ynDt2zHy3Cs/unQjp4KdGs6Y3F0MUU5V0lzRViSFK05v7xsxIvneiTmU3fmf2hGXZi/95c9xUd1isnJOGmSpJI8nketZFBAGS2W1XL0BKhiXwghArSRon//X6ma3Z5Y1O7iV3p97ZYP4CtDo1mKHpRvAqJoIaw01PMrDbCAnQ6iTmTl6kXUOGyka7clk3
::ICO:JPO5cmmjZKGuGWpm12vWidCqlM99YozcCy+/scLwgKfIHJo+LGLA2YWSIs8pvNHpVLhBoA6RyZGMx3YNIUnRGEmqWFK6Vc19YwU/fXqKw998kOGGsH65hKSQlKQ9aoxIUj65a4gdozl1iAwCjkGouhWP7hriyzPbaGYQQ8Q0kmLEVCmrgBl87TPb+e2haQ58ehtX2xXt
::ICO:ToUzxTQSQ6SRwVdmJti7axNVt4JBcABJlXYnsNGqCCH0knyNMSD9uq1j4p6RgsPffpjnv/soD0w0ubTWRmPEUiSGwEarplPWJFUAsrXVDoUkXju7zKn5RLurCKARcNITSb3J3gnWT/JnHxlnZupxXnzlAr98+W1MjU5H+c1fzhOTo5DE2mqHDDqQcq60uoRQM9DIey4z
::ICO:ECe9Y0rpQ8m8Xr7WL2s1DLi0VpLnBYUzcF2yAeBKXfHwznHuHR/j5JkVQkhI/6rqCfR2oGr4XPAinDyzzM/+8Bb/eGedLcMFZpBnji9Mb2dxveLfF9bY3HRkAFU38NB9w8xMbeH0/AplGcgyIZmQNKBRMTOK3LF6ucvRubeY+/u7AIxvytEUidEYbjbY/9g2Xj+3wZvn
::ICO:LkKz0ROQpCytXGW+Cd1ujSUl9XPQqw5BRDh24jw/n/sn76+0GR0qQKCua0TAUu/f+QsbLK22kP6u5aFv/X6H95wR50YtRRMR6fkSnINWJ/DFx3dS5J65E+cZHsxpFp6otzNarwLEZWIp/U+Vj2fQwbRAVVANZN4j/bs0RRjIhb++9h51TIxtKkiWqKt0bQ0fFDAjquK9
::ICO:4TCgxo2NFrEsyzT9sXGeemKKwkOsQ89oGtEYyJwx1HCEOqDhmj9u0DQS60Dh4aknppjeM07Z7drmhk/u0P5n1uq6Xto5OZKm92y13IHG+iaz9a6BeKsBb6HGmtzB9J6ttnP7SKq79cUv7d696g4eFI1Rf3VuoeVePb0QOp0yWUqmMVi6S2oMZilZu12mV08vhLcXWi5F
::ICO:/fWRI5+Pwuys27e0wy++1/mjLzY/mUuNkG5qAe4SAoYjWEGqr/x5cvfggVOTiyr0O4rZWXMvnH7+kMb0tJneb5b8R4ovPiLyX+/ld/sGtj93/PhBhRtP7wfalgeePLotlpUXn5tpuOPzfG1ONtDQd1/64fJNcQSw/wP4EGAvM2Av3QAAAABJRU5ErkJggolQTkcNChoK
::ICO:AAAADUlIRFIAAAAgAAAAIAgGAAAAc3p69AAABqJJREFUeJy1l1tsXFcVhr91LjMTexzbtUuTtk4qGkPSRDQXAWobVQoorURTeME8VOoLD5EAcZHgCR4siwcEFUIC8UBBICEViQTUKEGh0Ic2VW8oKg00iRPaxAmJnebiy8SX8czZay0ezow9jpsoJemStjRzztln/evf
::ICO:6//3PtASg4Me8RHHtTmk9cbQkNjAnj3x3NgjXySSHe56r2lIRcTdXZa/7vqRzxGJ4igDGUWil2bHT+4/NLQjNHMtAGheeOxHw9uSts5n40JpqyC46+0oGpEYx7F69YjOTu9+4fvrDzdzSvPHzp+c3JwkKw5Jkq7U+engObYPVfUNwgUnLnUkrtm0an3H37+37q2BgT2x
::ICO:MOjRAMeSyVLyVlIqb9L56cyRVOR25W4gcEfwLC6WU63NDsdt0ZYXJp7LIobEKgX5ghTKmx7qs/D09t70vp6UWj0DU1xvbWBKrZ6xtifh6e296UNrPFDo2GBzuouhIUsAgvnO2MzvaI/pKce0F0GD4pFjfmuVRwIajHJR6CnHVGZiXINrCI8Bf04AXLN7NKuLelFiAVNr
::ICO:VOD4tQAkb4xl169HvYCroWrEAuYmGjJBbTVAA4DFuPHasUmOnZ1hdKJGHBmqTmseydkCoJBE6E3Q40AcOafGZvhTLVCZzcBLqAZZAKCakXpgdHyOc+NCEglRBGZLs2fq9HakAJy9Mk93e4KTP3e9lnVABKbnjGMzdQSnVE5wzQCIoEF5UFQVDQHTgKtitjgwY76Wsaa3
::ICO:yG++vpEnt/VydbZOtZoRY7gtfb51uCqmgRACqooHxdQWAbgbWQisu6vE9g1ddLfHZFnAr1EBrszXAnd2FvjhU/387Kvr6estcqUyj6kibsuVYEqWBbraYrav76J/1QqyEHBvAWAWMFW2rVvJzgd76OspUq8HMFtaTVBwwx3UnEc39vD772xm9+N9hBC4OlsjwvCWeZhR
::ICO:rwfW9BbZubmHrfevxFQxC4sAaHa9e954jRdcT9ciEIlg5rQVY7656+P89ttb+fS6TsYr82RZlgNpzGkCUXW8wRJLlsAMU2VkbJoT5ypcnqoi3qzC8tH874udGUWCk7PxwJoOfv2trQw+tZ62gnBlqrpQiLhxabLKiXMVzoxN58U1OnxBBUlivHr0Eq8ezatLIkHD4mbk
::ICO:Lrgarq3SyLs/jgRzRxC+8mgfn9/8MX554F32vXaeNIlIIjjz/jSnL1wFoNTWQWiooOEDilvIaXNHRJZKsJHKLNzUDhmJLDKojpNvbeIOIrjlKlsAYGpophRiKBUSZqoBNUNyz1tgIJfnUmS5DzhxlDvB3kNn+Pnzw1wYr9JVLmCqOPn9zraU+UwJ2aIMcwZcyULgic+u
::ICO:ZsPaLva//l/efnecFcUEW/BcWeiHZmgjcRwJw2eneOaP7/DKvy7SVorpbk8IqkQizNcCW/rv4MmH13Ly7BT7/nEZvIUBV4XIKKZCEkMhIUeugvsiA7kX5MukBkksVOvKr/YP87uD/2GuFuhsTzFzsiyXmYtgqhQSIY2hkEregK1LgOUOWKsHVI1aLTScTZYw4KZoUERy
::ICO:oC8fGeOZPxzh6Mgkne0FyqVoIfFi6+TzarUM1dwTTAORtQDQoEhkHHzjDC//8zyVmTppBBoWX+YuhCyQJsLlqSo/fu5tnn/lNHEkdJcT1JSQLW9IBdIYhkcmGLs8w1wtIF5YUFhDhkrqyvTsPNMzub7zpC3NZlBMhFPnJ/nyD/7KqdEK3R1FgOVVf0DUTbk4XgeBQjFG
::ICO:lyyB59RmtQwHkjgijoXWvdiBWODilRnA6S6nSxi6YQioOkEt941Yr2lCU82ywMObVnHf3Z28/u8xRi5UKCT5abYVRSyACFk9u6kjqyBkQVm7eiWPfOoezl6o8OaJKSLN+c2tWH0MN//kmi7f0t/LXd0lsuwDzoSm+UYSlu+UNzoT1rOMVd0r2NLfyyf6uhx3Nw/vLzBg
::ICO:Zi9aCF/LXTDfGzwolkYtKvg/Q6QB3pDGWc5UBbUXGwAGI7+3ejCcrh0/fOLKA2OXKtnI6GQaRw0vuEUAJkIscHp0gr+98V64MBGSerVyUnrLB3KXGBiI2btX79/1i63zQV52pCORLMRxnGvvdoSIqyqZp0ksPpvGsmPkL984zMBAnCcYHIwYGrL+J376GYtKzxKlD7qT
::ICO:a++2AIhy+i28I1R3v3fgu282cy5W2LjAtt3pmjs3fgnxz6F+N1jj2PbhPtNEmvIRjyIZw6OX2s5N7Dt+fKjeZH35rMHBj/zz/Noc/wO0+fPjiUw+VgAAAABJRU5ErkJggolQTkcNChoKAAAADUlIRFIAAAAwAAAAMAgGAAAAVwL5hwAACx5JREFUeJzFmn+MHdV1xz/n
::ICO:3pl5b395bXCcklJMUULTGJDcIKVUFdsUJYFG/NVu1EZJlUSJVKlUlWibVuof6/2nqA2FtOlPVQ39QWhtV6JKoVhJjGIIhDghhZiYUGwvwQHXXna93ud9b97M3HP6x533/HbX3jXBP440Wu3szL3fc8853/O9dxbWsMnJXX5iypK1nrmYNjFlyeTkLr/WM3LWu2YytQOZ
::ICO:nhbt3frgP7x6BafcSGKFu8A4l1klmY6Pjy7t/szG+d69qSlz0zswRGzl86sdmDJHDfyOL/zwZrH0Y2ZhQkyvMWMYcGBnffWtWT2mmYnzSyBHxSf7KIovPfp71+zvOzKwqKsc6D3w4Xu+t8mGNt2LyCeTbERC1cVCidmydy+aiTjEJ/ikSVUsYdg/t+eP//6+6ZvfWOlE
::ICO:34HeHz50z4vXuuboI0lzZFtxet6AALiVzl4CM0DBfDZ6pVSd0y9ZlX94z2evPzzoRMxnMwGYuH9mI0n2mE+ybUXrjVIwwSwxM2dmcokvh1kiIEXrjdKn2c+Y+D23/cnBKwcxO4DJj+x209OiWd69L2mOvbu1MF/mhaZ5EVBV7DJdqkpeBPJC09bCfJk0x94p4v5ielp0
::ICO:8iO7HYD0wnHbPd/f7l3jWdNK37EpdY1EJK+MYyeLi1Ky55M/Aly1MaOZCt3KeP1kGSTJPKH9vq/80Q37J3ft8snXYxRUjE+qb8oVzSW7c/u4OCeEYPz7M3PMLZYkiWCrSOzimAhUlXHlWMqd28fxXjA1dj0zZ3NlCiqfAvaf+P7bxO2bJmAmBJuoum2cqKuCkncDVVAc
::ICO:elnSSFVxovSwlEERMVd1O1gIt05Nmds3/f6QgNgHdzx9ReVHrtGqQFXEzDDADFQNTGPNXKIIGHFyU2M5FhUtS5yzq5/m+c3AiSgTqrERXNXUYJgmNJIeOQHai8ClTSFTQ1VpJA7pFaAqqgETbVSVDQEkACWF04Dz4phvFTx+YJ5m5ugUysnTBV4MC+tP7ByoRcffStEb
::ICO:4MRYOF2w98A8ww1Ht1DmWgVeBK2Mnp5JAHJyUk1xDsoy8O1DpwBDELJEYoc/j4mX2spQ5vBOCPoWvQCqCr57+BRWc1KWgHcetUBOecYBIIYHAVOayZnGa6bnlTpOhFt/dpxvHzpFqx0YG0oISj35j2cCNBJZhkVVQLW/OH0HTBXDIcSi7d+385FuRjcYv/Mr19DKA597
::ICO:+AjPv7LIaDMh9UKlbz4YfbcHBKgRi1pUwQ86kIN6Q0QJGqiqGrFBkghOBDU7U0wrTKKKpNWpuGHrGP9414089MTrPPC1oyycLtgwnERho4aIsF5CWj1mMKOqrBapkCbgnERmLAcdqF8LITCUCr9405U0M0+nG/jGi/PkRaidOIcDYqhaXcTx52++/yeZ2HYFf/nIDHuf
::ICO:n6WROJqZJ6ium1QCBFMaqeOXb9zMcMOTl4GnDs7TLgJuICdqB3JMUyo1xscb3Lh1rF4teO7IAqfbJek6ndg05lovWkGNrVuG+PNPvYc9z57grx49wivH24yPpDiBsJYyrzvx5rGUm7aOYgbeCQdmFlhsd0mdwMoiNlMw0GDk3RBTBlDV9RuZEBvPwAPeSb9+bn/vFm55
::ICO:9yb+7rEZdn/jNUIwRocSglqk3BWp2WtkqrELR1oVNESOtoGVdHH9YxFrUATFO3AC3gEDUkLXuVb5JdSrbYyPpPzhr13P39+1nRu2jjG3mBNCwIutGsf64y3HIkSMpko+6ACd6ICY0skr2t2KoEq7W1F0A2LxJda7zhGhXjSCGu9950b+6e6b+eyvXk/qYKHVxWHL5uhh
::ICO:6XYrlvKIpVNU5N0qZoMqdBhMoQ6qGc4Jc62cf907Q+odZVDaecBJTK1zcaEQi3ctdhEhdlEzvBM+8YFr+aWb3sbnH/5f9nznGEMNTyPx9Thx1U+dLvjS46+QJo4yGO28xDsXWYhi0IFeHxDElNZS0c9N7wbYZ40asLOk0NnM1Qkf1Lj27SN8/re288SBq/nTnQc5Nt8h
::ICO:9Q7F+nKk1Q4DWGKgB+nwDI2aggpmiu8lb60I17VY7fRp6k3ugBIf89s0YM76C2WAF5ZjqQljlQNWM42gVFXN5yJxM2H9vnZ2/BLZ6nxEQ+wXgnfC0dkl7v+PF3nkWz+imXoamSMEjWq0XvUq1D1GBO97QtFWSIk8R9MMESGoMjac0Ugc3VJpdcpYA+sAW+/IxYx+/qvB
::ICO:g187zN9++SXmFnPGhzMMCHVz6C1YUBgbSmiknqJSWu0CqZsl5YoawJSygs0bMn7jtutIE0dRBh7ae4STrS7er9MHBlNohQWNwL0I/3Nojnt3vsAzB2cZHUoYH04IIawarwrGxtGMj952HY3MUwXl3/YeYfZUl2TgsHGZGg3B6pbvqILSTB2Zl5qv3RpSgrP2ATPrd9HF
::ICO:dsnf/OdBHvzqYcoqsGk0JahRlmFVejqJ0WgkjqHMEUzJBrAkA50vGZwMizueqlJUY2cNGupOzFosGUlgIAK9VReBPfuPct/OA7z82iLjIxlZ01NWoV/nK4e1erxQY+n9rn0srv9uf0OTaQNVRTCaWeRaAaRu6XbuDOnTqEGfx70TXj1+mnt3Ps+jT79Klrq46iH05fU5
::ICO:16MXUYtYjKhChTNYutIdiEAOmgS8CHOnOjz7gxMMNRLaecVCK4/nLrVuOZu5eg8bguIkyuAH/vsH/PXDLzC3kDM+Gou0LKsovVmbFHosvtDK+c5Ls4w0E/JuYH6xgxdiJFbKabWAiKedl3z5yZk+TaWJi0JqjUalQFBlfCTjhSPz7PjifvYfPM7ocMr4SEo1UKTnQ7WR
::ICO:hYS8W/LIUzP9e1nqcM5FB1jhAGqoKGJGI5WBwayvTM/tgNFIhD976Ls89b1jLLYLNo1lsUgHcv3NWNQFvS3lABaNGFc4kKOWIdbbw0o/R3vSdb2VC8F47JszDDcSxoYSqjL0o/jj7orjeyuwmKAoq7SQaqhzWemWZ/RHI/WIyHltzkcbUYxVVfXWkNewzWwZliz1MYUs
::ICO:4OpzlQTABadmpoqSePiFG69iuC7i514+QVWFei+7toULeHSnpnjvuGXbTzAylNLpVjz38ixlFQDrBSA6YBqWDMnLYM23bxrm9p/fCnU6/fDYAq/PLpGl525kF9qcQFkqmzc2uf2WrTGJBI7+3ymOnlgiTaTIS8shfu+Sg7s+fdLUjva+UXXykqVOQadToma10NO6WV38
::ICO:68x8RqdTY8lLzMwiZP3RzM99ehYQNzHxdY+ImekT4LFa2Pf3nXb5TqfNesq0JhJTRTym4UmmRScmpnyyb8usAXjvHii7nd+uqiHxDrLEUwWLbGK6lla74BaPjpSyrHACWcOjBiEE0aqL8+6LAPu2bIvfmZic9OzeHX76zi/8S9rY8PF3bHRls5mkebfi6PHFy/qF5uot
::ICO:GxhqJnSLqnxtXtOy29o58193/XoPc4+phakd8p5vXr2x0yieCebfVXXbpXMuTVN/ycEPOlGWAVUtfTacJhJmfFW979Ce+TnYYSBWs2k8gDz4lc/M+7K6I5Xw0sjoeJolTk21UlU1VbuUVz1nlSVOR0Y3pKkLh60s7ji053dnmTqDefniTk05pqf1qol7N2fD2X0i8nHn
::ICO:M0xLzMKlKwIEcR5xKaolmD7Uzlt3n3j8j4/3MJ55cqUNPLD1Q/ffIs59zExvNbOfwuJXkUtguTh3VHBPqoQHX33s7qdWYuvZOdI71sTgw9d94HNbtGIoP/sLF8yagEvoHPnqH5zo35yackzHnH9zo03u8kxMXbZ/t2FiKmGdf7f5fz6lIOK1wvymAAAAAElFTkSuQmCC
::ICO:iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAYAAACqaXHeAAAO3UlEQVR4nNWbf4xc1XXHP+e+92Z29qcX/yAFg8OPhNguIYpIlSBaQ5qo4UerKqlpVVVq/kikUgnSNP80iqr1qlFTBUoDKVGUpCGRoqq1gQaK+aGAWaeIkBIIFPwjYINtDGZt1sa7O7s78949p3/c92Zm
::ICO:17Ows9h4Oatr7frdee+c+875nvM9947QoQwNmdu5Hjm8A+n0s6dSVq3H1u3AhodFT/7dzWTD0KPxyb/xqZENQ4/GmC3oBb3tpI2bLdpynfji7z+8bd953txFGGdj2oNIJIa9E4UXKyYIZh5xVcUfitTt3vq3a16aT/d2Mv9bNZOhTZtk+Drx1968e4UmvZ83+JPM6yVx
::ICO:qdIlUQQIyGmOBDPAMO/x9ana1be+8n+Cu2t6cuxHW66T0YYniLR9Se21HxpyDA8rwFW37P8rcdHfx109Z2lWw6c1TL0CJvPc9N0WMxMQxLkoSsq4uExWmxw1s68/8Dfn/iswy6ZWOXEB8omfvumZntgN3hFX+jZmtUnUpxmYAxEJr/7UW9aRGAYWXELURUkcd/WSTk/8
::ICO:lOOH/vLB4Y+Pt1sEN+cmMgR8+qZnepwMbI0rfRvrk2OZpjXDLMZwmImZYaZLbBiYSa5jrGnN6hNjWdLV+8f0n/nAZ4Ze6A8mzgbHWQuwcfMWNzw8rPjKj5NK/4baxBupQWyQG/0eGiAGcW1iLI27+i7TbvkJw5ts43VbZtksTeMDYn7qn37zxXLP4PfS6rFURJJWgLcl
::ICO:EfFvL624HBKFpUnPYDIzOXbjI19d++3W7BCmmgkCv/+Pu84QcbuiJFler9Uxw4k0DU+ipRb37SX1QWEBDBBBS0mCqj/ufW3ttq9dfDi/YDHAhk0j0XauzER2fb7UPbByavxotnp5Ob70/B68GkkkvHykxjP7pogjWbKeIBKMv+Tcbi44s0yaGVEkPP3ylDvwxnTW3b98
::ICO:UCePfhHk6xs2PRpvhywG2L7pCs8wol7/VOvTlnmVC1eVuXBVmamap5xEdCfCc/urqC5R6wmeGgn89uouVvWXqKWe7nLE8WrGS6NV5+vThtrGjRs3f2PL8BUewA0NmUPErvyHp87F9MNZfVowc6pKLVXqmVJLPfVMAcV0aQ9BSVt0rqVK5hUM8fVpQWTt6MUXng9iQ0Pm
::ICO:4p3rAw44ymtd0lXWtKqYOTDyhN8YpiHTLmUxna1zsMHAVEzxrtSTxDW/HnhxhBEXH94xIgDeZ2e7kmBqVqQSr4YWo5FiTqd5CxNt0d1rMzWGfwTUzi7mNrmAaU8wzkxVwYxK4jBVyrEjcYLqKWCaJ1nMIHZCpeRwEmwQQFUxC/WiN02K+Y0FMMSBod6IBHYdrFKKBVUj
::ICO:iRz7jszgvRK5pZsKhZAFntxznPNXVUhzfXcfrBIJmM8r5Zb32FgAVY+poqpEDl4/NsPBsZlQVFiIpSSWgAMdiAFOBBFOeQYxIHKw85VJdhyYhLyGiRzEkeDVcKooTYbcQodzJDUFhUiEaA5ZtkWEgCDUUk/mjd5KhBaheKrE2hRsRm5bYUPTjqaJniZY0ORW70ScCNVa
::ICO:xhXrB4kjx/1PHaG3K6KcOLJT6A3zLXADB1taJLM8IJ9x0hQRgXrqOXdFFzdcs4aPXdDPD372CoferNHfHefgxLvHrI3cvjYeoKpYjgNFEs2bLQ1jOn+eIKbM1D1m8NlPnMnvrhvkOw/s574nDyMOussR3p98b2i8x6Jplb9bUz8rmzWpoTZDwMzIMiUSiKMwvOqiqank
::ICO:StQzZeVAiaE/+wC3fmEd56+qcHS8jpnhhEXff+7wqg29IwGfzda9bRbweCJTBKOeKmvP6eXydctJfagD9h6qsu25N4idLBgazKTZrAAiJ404vGztIB+9oJ87HjnIT0ZeYbzq6euO3xFIikCWGRsuXsEHzuqhnimlyPH47qM8v3+CUuwwU3wLCLR4gIYUp4b3yjnLu1je
::ICO:l9DfFdFfiTlnRYU4T2XW4WjFFRFwLtQXXaWI669aww9v/Aif+NAgb07USVNPJMAinqPeiBy8f2WFgUpMf1fEGX0JZ51Rxntt3JO2IeCBvNWFGZlXskzxPvyeZtq41tnQtsDqck/yalx0di/fuf7DbPrzixjojjg2UQMMJy2f7+B5aRYIkPchlLNMZ9k2bxYo3LUxkdmj
::ICO:NU0uREIIGPNtGwghLNQMQfjsZWdx+brl3H7fS9z7y0OIQE9XhPfaYUaeo7sVPcwQkq0g0PAAxTeML4xsECFtvomOQWlOCLSTolL0aqxaVmb4L9by7esv4YL3dTM2XkNVcbKw5xUvbpbuMMu29pWgEmLDQkWYZZ5KKcIsxOpRwHttpJSFiWDqF1xbtILk5euWc+mFy7jj
::ICO:Z/v48cP7GK9m9HfHQcX57ieQaaDt3eUIJ1ApRSGDqQa9VdtngQIEVZUkgqf3HGN8KsUwIuc4dHQ6kKFIFrwAhTGdgHpImS0gec0FfPKSVfzLf/2Gnz93hEo5ppy4eWsH9cYjz4xy1vIKXhUnwt7XJkmiUOu4OSDYLIQAM83dzTFerfPErjcomqJxJMSR64gPNNLgImrq
::ICO:AiRVjYtW9/HdGy7lrscOcvu9L/Dq2DTLekon3tcChzl4pMq+1ycbupdiF7Am5zqtFrQFQTXN3adZ/llBJDqoCBu19yLr/rkg+bnLV3PlJav47tYXufPnrxDnpKf17mZG7GYTIrOABYadAIJzQkCDe0gei22t6tAE1U4/1FYsFNYkkRA7yUHZtcWD+XW3po25NEPAg5uT
::ICO:5lrr/8UUZ00MWNwCFCFQNGHu/cVBbrt7F/sOVxnsLb1lh6qd7oUu2r4O8BT7bIWfp1mRRyGKXMeEqJl3O18AVcM5IXLC3tcmuOXOnTz89CG6EscZvQn+LYw3CxkrmCHNUClqnPZpsEkYig7QqoEyLl/949U6tbpvgNNCpOEBHWBA8RnnhDRT7nhwD9+//wXGqyn9PQkF
::ICO:UWuHRYFeG6UkYuVAJTfLODpRy72gIEPtMCBfBIcxU/d8fN1KPvnRs6jVw8bI3tfGuet/9iHmOogHmfWwtxOfu7uI8MTOI9y8+Tl+vecofZWE/u4Yn7X4bhsVTALSf+Zj5/DB1QPUUk9XKeLRZw7x+POH6Sq5E/RpskFVpFFRKYN9JZyEFrOa0deThMZiR2lwYRigLWxx
::ICO:bLzGbXfvYMvIy5iRu7uRZW950qXxwMjBsr5SQ28EBnqSllLYZoXPLBBs3WtX39hzBwsMsbhJZwswO+3Mus5skPvpY/u59c7n2T86ybLeEgBp5umsZRR0bSVIhS2FffOAYOuHtEFiip+CB3SUDkxybDnxUivI7Xl1nJv+41ke/tWrdJUiBntLoXxtmN4BhkDQtfWnwUqL
::ICO:NlfbOsDn+2sBtNwcTi7FjTtoDBucQIZCXRTeej31/NvW3Xz/v3dzvFpnoCe4bpplSMemBxHX3MZr1b35t9LqArNAsGiLmynj1TpxJJRiRzlxzNQyssyHAwMLXYAiDeYL4NWIYiES4Rc7Rvnmv/+ap194g/7uEv3dMZlvKraY8hnAp8bUTEp5RTdmRilyTM2kuW1yAobN
::ICO:aoq6HCCSSPjV7lEOHp5Acqo6Nl4LK+hOeOZbLACN0trMKMWOseMzfGvLs/zntr2YGWf0lfKmyzuvFsMzjfse38eKga7G80ePTpPE0gB6bZ8Gm1vMToJ77n31eHNiFOK1o5wugnqlFEeICHeO7OXWzc+yf3SCZb3lsJWVLgDdOxAnMFGtcWx8pvF/SexCRitCoD0G0ADB
::ICO:PHtQjlsIBXS+LeYDKTkwOs6Xb3uMLdtepKeSBJDzp2aj1SwswizdG5Q8x6P5usKudSKLq/9bxZvS3RXx8P8eoJ4pg33lvJLrNLV1KPOQISMshm9bCnvF4oILFIcLWj2gs8ZG43NmJLFQTmK8b3X3kxPz7eQE3c2aHUJT8K0hMNKiUnHMJO/PhWMx+cSiIbKYRZBFtwQ6
::ICO:luKgVNZiZJI3RBo9jeLSSOv5AJ+pxWGdvDcq5ZgPrRlEEJwTXj9a5cix6Y5aYg15l4wn3xhZPtDFb63oDVkL2H9onKlairi2hdBIoWPV1COmMlP3/N5HzuZTv7OG6kxKpRTz8mvH+dHWHXkh9G5Z1KFYaJRcc9l5XLB6GdP1jJ5ywranDvDQE/uolGPMFG9ZVnykxQP0
::ICO:kEUZpiaYUS45arWMWi3DNJwaicQaxGVpSiBDSSxMzaTUU08sQhJLnt1U1GeAvRrmjxBvvwJlO9R9trNUn64750pmaqbFOfsQV2qWM8mlvACgFjrKrSd5TA0zNSyKfDqdRZ4dANuvQPPj4yb773n9gKk9Ly42U9VZGw3WJBSn+xzg240Gkcs3SJobNGriYjPvd1+cLNsL
::ICO:CMPDGgrbDZsiGFbMb0ZiUVWLRIhc87xdOCKr74kRR9LQO3KhVW6qikQCeueWLdd5NgxFUGyNbd8UKpNa+sOsPjHmXOxee2NCp2ZS6pknzTyjY9VQtrY0OZbawMKJlENHJkm9p555pmoZo0cnTCRyvjZ5PJboey02t5RjGzdHbLnOn3ft7X8dl3tuz2oTaV9POXH5cdHq
::ICO:VErmtdEjXKoSqLajt5Lkf8NEdSaNu/qTbGb8Ky/fd8Mtha0wtx7NL5x/7W33RKW+P6pPH08RlxihXbW0TW+KEQo5Acw0LVX6E1+ffOjl+8auZuN6KYyHEwpyE4Y2yYW/PKPXx9EDUVK5zNcnM4HITvvXwzqT0P0ji0q9iWZTT2Y6+QcHtv7dm/nVRiqbw+7FGIY9D35p
::ICO:PMr8Vb4+dY+Lu2PDiZlmITuonW6Qe4uRZzDNDBGXdCc+nbo/GP/VY7BJWo0PC9VWhhyEb1e9/6pvfcnEfS2KyyvVp5hPwczP9z280yZmgkgkUYK4BMtmxgz5xv4HbvznMKFpU6u8hVsX7V+xNVd/831C8gVV+xyw3kXlRKSD1tC7IGaKZvVMsJ0i7u6s7n9wcNtXXiUc
::ICO:+GPumy/k7eO6BTEBzrvq5g9m6tYKutrUSog7vZ5gKiKkQnxQhF37HvryCxTl6hzd38lThA1D75kvTwddT9KXp0+YPzQkjATw3NCxZqdGthe/XIEyPFz0PhYk/w/eeFIuOw5iugAAAABJRU5ErkJggolQTkcNChoKAAAADUlIRFIAAAEAAAABAAgGAAAAXHKoZgAAHDFJ
::ICO:REFUeJzt3X14FNW9B/Dvmd1NsskGYhLewfAmRAQbRQVtbfBe5K1W8dY+vb1q7+N9U6/aN5W+eO8TUdAqeFHhuba1VWxV8I2X2hIULaRFUdTyFjRAQggkECCBJASyye7OuX9EW+ytMmd25szO7vfjM/6VOfPb5ZzfnHP2zBmAiIiIiIiIiIiIiIiIiIiIiIiIiPxLeB2A
::ICO:G8orZDC/aN/oRCJQKoQslRI5EEYAkEMBQEAWAKLA2ygppUh0SoEWAIBAM0zZLSDjpkRNwDBqOvsmaqtuGhH1OErHpUUCmLWovswEphjC+KKUslQIlAIi6HVclF4kUCOAGsB81xTY0HVs+PtVc0Xc67iS4csEMOOxA0NFPDFbCPH3EpgiBAq8jokykJSdUoiNQppVcRl4
::ICO:+fU7z671OiRVvkkA5UsOR3Jip64zIK4HMIV3eEo5Um6ExAsBGVr+27uGtHgdjhUpnwBmLaovkzDuAeRVAHK8jofIgriEWCthPvLa90Zs8DqYz5OyCWDWovoyU4oKAcz2OhaiJGwwhZybqokg5RLAtEf2jzaEuYANn9LMBkDcXfn9kve9DuR0KZMAyivqc3L74h5A3gUI
::ICO:dvUpHcWllL/INsSPVn9vRJvXwQApkgBmLqyfDSEXQYjhXsdC5DYJtAjT/FHlXaN+4XUsniaA8iXVkZye3CeFFP/oZRxEHnnDSODGNXNGNHsVgGcJYNbD9WWmIV+CwGivYiDymoRsRgI3vjZn1BteXN+TBDB9Qe0tQohFHOsTAeidG5gf7dw/r2ruFVpXFmpNAOUV64Ph
::ICO:/LMXA7hF53WJfEFiVVe468aq28d36rqktgRQXrE+mJM/bBkgrtN1TSK/kVJu7A5HZ+pKAloSQPmS6kj2qZxKIcSXdFyPyNekrAkgcIWOyUHXE0D5kupIdlfOOgFMdvtaRGlDQksSMNwsvLxifTD7VHYlGz+RIoHSBBLryxfVF7h5GdcSQHnF+mBO3rBl7PYT2SRQmh2L
::ICO:v1q+pDri3iVcMu3hPU8IzvYTOeG30ZON17rxE6Erz9RPfWj3LQBukW4UTpR5rsrKHXo/gB85XbDjPYArH95VJiA2cZEPkeNmvj7nnLVOFuhoAiivqI5k5Ya2CAgu7yVymkSLAVyw9odjGp0q0tFJwOzcrCfZ+IlcIlBsCiwrr1jv2NDdsYKmPVQzG5B8qo/IXV/KDg+6
::ICO:HcCjThTmyBCgvKI+JxTu+UgAw50oj4g+j2zrMeLnVs0Zn/QiIUeGANnh2D1s/ES6iIKQGVrgSEnJFjDtgerR0gjs4Kw/kV4SuPyNH5ZuTKaMpOcATBFaIKRk4yfSbzGAC5IpIKkhwJXzdpUJyNnJlEFE9gigbNr8mtnJlJFUD0AGzIqU2FWUKEOZBioArLJ7vu32e+W8
::ICO:6jIZCGyxez4ROcM0zWt/f895q+yca7sHIA3jHigu9h/RLxvnn52LwkgQAYuDj+MnE6g/0o0tDSch+XAB+cS4IWGMHZyDs/KCMCzcZk0JHD8Zx66DUXzY1KV0LSGMH8BmL8BWD6C8ojoSyhZHVWb+xw0J47Ix+XYuBwCoP9KNN3e22z6fSJdLRkVw/tm5ts/fvv8UNtep
::ICO:7QhmwDzn9R+PV347sa1JwKwQrlNp/MGAwMWjknukeUT/bAwqCCVVBpHb+oQDGD/MfuMHgPHDctEnHFA6JyHFDXauZWsIIIVxvUr3vygviJAhoDpk+Gv9+4Rw6HgsuUKIXNQ/P9R7V02irhsAiiMhdJxKWD9JiusB3Kt6LeUEUP6TbUNlQk5ROadP2IBMtvUDMAw4Ug6R
::ICO:W/JznanrAUOqlSMweuq8Dye/8V/j3lG5jnICCMQDs+2c5wiJpHsRRK5ysn4qliVhfg2AuwlAAH/vXStkBqBU510GkFJOVb2CnUnAKTbOISKXCSHKyiu2FKico5QArpxXXQZA6QJEpE8gEJii8vdKQ4BEIjEFhnqnQUoJJ1bx9BbDIQClLinhUF2Xtuq6FEY5FBYFKbVm
::ICO:aRhfVA2IiPQRUiq9h0MpAQiJUrVwiEgrIZXaqOUhQO9GhLLU1iSnU912h4YSRK7xvq5Hyiu2DK+ae8E+K3+s0AMoGg2vfv8nIsuCQWG5F2A5AQQC7P4T+YE0rScAy3f0hDRLDWFv+wDFRY1aSiJyhzM1VCZT1wXGWv1TywnAgMix/cmcXMDH9k+pzpkMkEQ5Ck/qWi5S
::ICO:yID9+Q1mAMokXmcAabldW/5DaWKovWDgbNtn+6dUlhp13XJbdfTdgETkL9Z7ADAL7O4h6lxS5CQgpTbnpruTKcv6eSo9gALlOD7G9fuUKUyf1XXrC3tM2N5EvOVEzJFuQLTH5BwApbTWjrj3dV3hPMWVffYiOt4ZQ2tnD4oi9jf1jCUk9h3tsh0DkQ4Hj0dxsjuOvGy1
::ICO:TT1Pd7I7gYPHo9BR17VNAm7Y2YaT3QqbHJ4mYUpsrGnDyai984l0iSckNuxsQ0/cXuPtifeeH0/oudGp9QCSiKm1I4aXNx3F6IFhFEZCll8Mcqwzjv0tUbSdjNu/OJFGTa3deGnTEYzsH8ZZEYUXg3TGsfdIl9YbneUEYEIm/S7xaCyB6gNqLzwg8qPOaBzb95/w5Noq
::ICO:92muAyDKYEwARBnM+hyAz37fJKIzU5gEdGIWgIjcZ/1mrdADsBMIEaUyzgEQZTAtKwGJKDVpeRaAiDRSuE9zCJCiAlaWjxElSWE/AHb/dfrOVSVobuvG8o3NSJj87skd7AGkqKyggZunDcNTt43HecMiXodDaUrbw0Bkz4gBYTxx8zis3nwEP3vtADr5RCQ5SCEBsPXr
::ICO:9env+5pL+uPyc8/C4jUNeHN7q0cxUbrhEMBHCvNDqPjGaCz457EYeFa21+FQGuBKQB+aNKYAz373fDz9ZhOW//EQJwnJNpVdgcGFAKkjK2jg5unDcGVZER5esRc7uc8C/Zk7uwJTCho5IBc/vXU87rxmBCI5fHkzqVEcArCrqY3iVz170gB8eVwhHv/dPry5rcWdmCjt
::ICO:sAeQRgrzQ7j3H8/BwpvO5SQhWcIEkIYmjSnAc98vww1ThnBJMX0u65uCmhKCdUmbZJde904Sno0ry4rx0Ct12OnRBpWkn8rmXewBpLmRA3Lxs/+cgLuuHYlImJOE9GlMABli9qSBeP77F2DqF4q9DoVSCJcCZ5DC/BDu/eYYzJzYDwtX1uHQ8W6vQyKPaX0YKD8cxPiS
::ICO:fBTmZ1menDp+ogd1zadw8Fg0uYv7jYv5dtKYs/DcnRfiqXUHsOwPTVxJ6ILiPlkYOySCwvwQhIXJMykljp2IYVdTJ1o6ejRE2EspASRTTYYVhzH9wn4IBdRmEgcXZuO8knxs3t2GD+rak4iATpcVNHDLzBJMu6AffvJKLScJHTR2SARXTChSnjQfUpSD8SX5WL+jFbua
::ICO:9KzsVJgDMNGbAtQPQ0hMmVCo3PhPd/E5BSiMBG3H4M/DfSMH5uLnt52Pu68dhUg44NHnTJ8jJ8vA5ecV2v7FTAjg8vMKkZNlJBGHafl61hNAEt9LYSQr6WWqQgBDi8Je//vqOzSbPXkgnr/zQkz9Qj/vP7uPj0EF2Und6AAgFBAYVJCtpf5o2RW4qE/I1nl/LTskbMdA
::ICO:Z1aUn4W5/zQWMyf2x8IVtTh0PMPmXRxQ7FBdz9JU17X0AHjYODw0eexZeP7uibhxyjAEhPD+u+DhWv1ReBzYeynQNrTx+nNmBQ3cMms4pl3YDw++vAc7GzhJaIWT/2466oCmdQBONl2vm0ZmGTkwD0/eXoaVmw7hicp6dHbFvQ7JB5yoo3pud1wJSJZce+kgLLv7Ikwt
::ICO:6+d1KOQgPW8GcvLmnykdgBT8nEX5Wbjv+nMxa+IALFhRi0OZtjjLilSo6wrnKfQANMxIuBqDH4/UNLm0EMvmXIQb/24YAgbg/feUaodT3I+BQwCyJSto4NZZI/DM9yfivJI+XodDNqn9CmAzuUkJpWeUPy8GJ8oh54wcmIcn77gAK98+iP9dw0lCp+qoU23mTBR+BUh2
::ICO:EsCJT5PaXeNMdu1lg/HlCcV4bHUt1m054nU4HkqFus4hAHmgKD8L990wDov+/XwMKszxOhyygAmAHDe5tBDLf3AJvvV3Z3NPwhSnZ1twpwYzugZGlLSsoIFbvzIS0y8cgAdfrEF1Q4fXIenhs7puuQdg/2Fg50btXv+448cfkrw2clAenvzORNx93RhEwkHPv1e//Nsl
::ICO:c33rDwMr9QCS+WgyyfP/UkzG9ADS7HP+w2VDUD6hHx5duQfrthz2Ohz3OFZHHWozZ8A5ANKmKD8L93/rPCy+tQxDi8Neh0NgAiAPXDymEM//YBJumjack4Qe0/g0oBPSbYScubKCBm6eORIzJg7AAy/UYNveNq9Dcoi/6rr1HkASs4DHHNrlNB43vZ/h8dNMkg+U9M/D
::ICO:z+6YiB9/41zk5wS9/96TPJyq67GYtB+Hwiygll2BWzp60NWTQE5WwGYJvRpbuzKmbWTK5/zE1ZMH48sT+uHRlbtR+X6z1+HY1nw8irgpkxraJEyJ5uNRLXVAy67ACdPE+m2HIaX91Pqn2mM40ha1fb4/j8xSkBfCvTech8X/ecHHk4Ref//qR2c0hrd2Hk2qjD9WH0Vn
::ICO:NJZEGda7ANpeDLL30Em8+IcDmDC8L/rmWd84MdqTwO7GE9jbfNL+xf0o89r/n10yphDLfjAZT6+rxzPr9vnuxSU76ttxrKMH487ugzyF9zGe7Irjw/0daGrtcjG6T9P6tsiW9m6s35bJD4qQVVkhAzfPGoXpEwfigeUf+W6SsKm1S2tDtkvLtuBEdg0fkIeff+cirN7U
::ICO:hMWrd+NEhj9u7DTr+wGw7ZOHrrl0CMrP749FK3ah8r1DXoeTNrgQiHyjIC+EuTeOx5LbJmJYv1yvw0kLmvYE5KF+0Ge5ZGwhlv3wUvzL9BHckzDJ+qP4ODBRasgKGbjlK6Mx46JBeGDZTmyta/M6JF/StBSY1PH7tmL4gDz8/LuXYPXbjXh81S5OEiry1avBiD7LNZcN
::ICO:Rfn5/fE/K3ah8r2DXofjG3peDELqmHGVFUSycN+3JuCqSYPxk+Uf4sDRU16H5A2FuqNlKTAP9yZx6P+7ZGwRlv/4i/jXGSMzdJLQ+lJg/gxIaSkrZGBgYRi52VoXu/oOVwJS2tl3+CTmP78DW+uOex1KytP2MBCR23piJp5aW4ulr+/13QNEXrGcADgHqBerr5rNNa14
::ICO:cHl15k78nUal7nAdQMri921FW2cP/ueVj7Bmc5PXofgSVwKSb6166wAeW1GDE10xr0PxLfYAyHf2NXdi3nM7sLXumNeh+B5/IyHf6ImZ+OXaPVj6Wh0n+RyiNATgV64Rv+xPebemBQ8+X40DRzNsaziXKfQA+DuAXswAQO8k3yMv7eQknxLrdYdDAEpZq97aj0df+YiT
::ICO:fC7iw0CUcvY1d+L+Z7djay0n+WxR6DxyKTCljJ6YiV9W7sbTa2s5yacJ9wNIUZn2fb/70VE88PwOTvJpxmcBUlWGfNdtnT1Y+OJOrHm30etQMpLWhUChoIFRg/LR/6wwskNnfhI5bkq0tkex91AnOjkRlHZWbmzAo698iBOn0u/fNpwdwMhB+ejXNweh4Jnreixu4mh7
::ICO:FHsPnUBXd0JDhL20/QpQ1CcbX710GPrkZSmf+8XxJtZ9cBC1TR0uREa67WvuxH2/3pq2k3xDinMxa9JQhG3sRXBZdxy/e6cRB1v1PNSkbUOQ6RcPsdX4gd6ew5UTByMStv5OQUo9PTETi1d+hK/PXZ+2jT8UNDD94iG2Gj8AhLODmHHJEEu9BicorAS0PwQo6pON4j7Z
::ICO:SZURCgiMHBjB9r3pWXH+v/SaBHh75xE88Ow2bXc2rwwpCiOSE0yqrkdyghhSFMa+5k4HI/vbtPwKUNgnx5HqnJMdSLNmkf5aO7qx4IUdeO29zFjJV9TXqboe1FLXFXoA9lcCBZzqzUiZVGYlvV6uqsfjK9Jzku+zBJxaLJdUXedSYPJQbVMH7vvVVuzImOGafzEBkGN6
::ICO:Ygn89NVd+NVre7iSzyc0LQV2cq97VqxU9Hb1Ycx/dmvaT/JZ40Qd1fN+COubgpqAsDu+ceizSGTQFIBPPmdLexQLX9iBtZu5kg/4+J/NofZvt66rnMchANn20oZ6PL5iZ0ZN8qUbTUuBnez+++TWmLTU/Zy1TR2475k/ZdCaDBX+qut6Hgby13dCn6E7lsDPflODZ9bu
::ICO:5iTfZ/FZXecQgCx5q/ow5v96Cw62cJIvnWh8GtA/M6P0Fy3tUSxcvh1rNx/wOhSf8NcvXko9AP4IqE8qfM6XNuzFY69Uc5JPkZ9udfreDOSnbyXD1TZ1YO7SD7CdL95Q57O7naZtwX02M5IS9H/O7lgCP139EZ5Zu4uTfLalQl1341kA/gqol+bP+daOZsz71RYcbOGe
::ICO:fEnxWV3nUuAM19IexYJlW7H2XU7yOcc/410t+wH4LClmjBfX1+Gxl3dwks9Bfqvrel4Mwg5ASqltbMe9T3+A7XWtXoeSnrzuALjzLID9T9Vxstv2uadLJMyk4sh03bEEfrpqJ5au3YVEgt+jG/xW17WsBDx8vAsJUyJgJLddyuHjXIVm11s7mnH/Mx9wks9lTn2/uuq6
::ICO:lq1HY3ETb1c3J1VG/aEO7D/s/iaJ6aalPYo5T7yDWx/5Axu/Bm2dPdiW5NBqW10r2jp7HIro8ylMAsqkeiTv1xxBe2c3Lirtj+K+OQha3Dyttb0buxvbsPnDI5AZsxkAHNn44MXf1+HRl7Zxkk+z33/QiNb2LkwYWYSivjmw0vE1JdDaHsWOva3YVqtvbkbrw0B7Gtux
::ICO:p7Fd5yUzUm1jOyqeeo+TfB7aVqu3IdvFpwHTSHcsgSdW7cTSyhpO8pElWrYFJ/dt3H4I9y99n+N8ArcFzyAt7VE8/NyfUPnOfq9DIR+yvikoAMHf4LWRFr7rF39fi0UvbsOJU3pmjMkfVFqpvseByTF7Gttx7y83Y1tti9ehkM9xCOAj3bEEnlhZjafXfMRJPnKExi3B
::ICO:KBkbtx/C/U9vRhMn+chBeh4GInUf59uW9igeevYDVG5q8DYe8g++GCQ9vPjmHix6gZN85B6lIQAHAfr85NkP2PDJdVoeBiJ1bPykg543AxFRStK0KzAR6WP9Ts0hAFEG40pAogymuCswswBROuEQgCiDKQwBePcnSjfsARBlMLVNQYkorfBhIKJ0o3Cv5hCAKINxJSBR
::ICO:2nFrU1BOAxClFeuTgFJ0Cgc6AEV9w+hXEEbA8puBojja1vXxyxKJ/MEQAsUF4d43A1l4NZBpSrS2R9HS1gVT40/u1hOAkEntQJkXDmHapOEYObiv8rnHOqKo3FSP5lZuh0WpryA/G7MuHYFBxRHlcw+1dGLNpnq0nbD/lmGV9KFtEtBu4weAwj45uPryUcjJCjgcFZGz
::ICO:DCFw9eWjbDV+ABhUHMHVl4+C4UR32wLLPQBhotnuHGB+bpbtxv/pMgrwYX3qv2+NMteg4jz0K8hNqox+BbkYVJSHpqP23oYtAMuv4rY+CSik7T7JoOJcODGDWBDJcqQcIrcMLs6DI3U9PxtNR0/YOldKRK3+rcqzAHG7PwOGAgHn2i3bP6WwUNBwpo5K2C5HSMSt/q3l
::ICO:BJCAWWPYnDJwahmx/Pg/olSVCnVdArus/q3lFh1MGDW2oiEirSRMy23VcgLo6hOotRcOEelkSGm5rVoeAjQ8c1P0nK89WSOAUuWIZBIDmk+VA+5LQKlN/vl/SZYj7dV1KaO7V9zsfA/gYxwGEKU0odRGlRKAkHhXLRgi0uwdlT9WehjIlHKDvR8CpSM9dyklJIcAlMJ6
::ICO:66gjJdmr61JWqfy5Ug9gyLGm96WEveVJROS6nmBsg8rfKyWAqqq5cSGwUSkiItJCStQ0vHS75WXAgI3Xg0tTVgkDMxTPgufLo4i08K6uC4ENqldRTwAJ42UhzAfVTlK9yueUw/ZPqczLui7wiupllBNA3av/Xjv62ic2AuJLVs9x7jvhUmBKbc4tBVYrS0rZWLfy1jdU
::ICO:r6OcAHovhhcEYDkBOHrnZvunVOfBCEBALLdzGVtP9wTixnIJ608cEZG7hDSes3OerQSw+7c3twjIN/6SpnQd0Hw9HjxUD+i/ppTVe1b/x1bYYGsIAABS4iEBi78GyDP/ieVynCqLyA0e1HUBPGL3Mrb3BKxbfesGU8oNVnLUqe6YX3MrDx5Kx6moM3Xd6mECtYPbmp+F
::ICO:TbZ7AAAghJgLyCln+ruDLc4sHmxpO4Xej02Umg5pr+vm/Kqqubbn45LaFbhu9a0bpDzz4oOuaAxbdh1O5lI4evwU9uw/llQZRG5rbu3E3sa2pMrY29iG5tYzJxIJ1A5rO2r77g8k2QPolbhbysAmcYayqt5vACRwwdgBylc4cLgDlW/VwTR596fUt+atOkybNBxjSoqU
::ICO:z93d0IrX391n6eYvTHl3Mnd/wKGX/Y366pInIMQtVv42FDTQ76xcBALWOh8tbV3oisaSio/ICzlZQRQXhCEsvBlImhItbV2I9lhrzxJYu/c3t81MNkYHegBA3Ij9KCBD1wmI4jP9bSxu4qDN/c6J/CTaE0fjEXtbe38+GRUSdzhRkmOvHxlx1eJ/E8J40qnyiOhvE8C8
::ICO:uldv+2+HynLOyK8uWQdgqpNlEtFfSKDa7Mi7uKHqJssv//g8jr4bMJHAjYBUeh6ZiKyRUnYKM/5Npxo/4HAPAABGfOXxqRCi8ky/ChCRIiFv2vvqt5c6WaTjbweu/92334DEfKfLJcpkEljqdOMHXLpLn93ZMm9/pPgLEJjtRvlEGUXinXCucGTW/6+59hLycV9fEjl1
::ICO:0qwUQmHfACL6NClrTASuaFijttefVa4lAKA3CXSdTLwHIdTfJkSU8WRzIIGLa9d+p9GtK7iaAACgZNaSgQKJPwohRrt9LaL0IZtNIa5o+O23XX0bl+sJAOhNAgbi69kTILJCNpvCcL3xA5oSAACUXLOoQMSMV5X2EiTKNFLWBKS40s1u/+m0JQAAGFe+JHIqL7EMwFU6
::ICO:r0vkD/IdieC1bk34/S1aEwAAlJdXBBtyC++HkD/UfW2ilCWxNPdU8I4Pq27X+qSc9gTwiZJZj80Qpvw1BM74BCFR+pKd0sQdDa99b6kXV/csAQDA6BmPDY2LxDKVl4wQpQ0pq42A8c29v/tutVcheJoAAADlFcGScMHtErJCQBR4HQ6R2yQQFRAL0XV8fkPVXMce7LHD
::ICO:+wTwsZJZDw9EIrQAAjd4HQuRWySw1jTNOxpfv7PW61iAFEoAnxg2Y+GXBMRiAVHmdSxEDqqFMO9uqLxrldeBnC7lEsAnSmYunC2lqGAiIJ+rhTTnN0RPPIskN/B0Q8omgE+UTFs4G0LcA4iLvI6FSEE1YD6Sqg3/EymfAD4xdNojowMCNwDyeoDPFVAKkmiEwHKYieca
::ICO:1s3Z6nU4VvgmAZyuZMYjk02JrwGYKoAyr+OhzCWBGiGxASLxyv7X5rzhdTyqfJkATldSvqggkZ2YYkiUo3fvgVJARLyOi9KPBKIAagTwjinNqkBIbmhYM8fXe2D6PgH8LSXTFw1PyFipAEoFjLGAyJGQQQEM9To28oVmQEQlzLiA3AUYNQKobXj9LtefziMiIiIiIiIi
::ICO:IiIiIiIiIiIiIiIisu7/AC5gPjzr/7HaAAAAAElFTkSuQmCC
