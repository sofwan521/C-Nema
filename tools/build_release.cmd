@echo off
setlocal
pushd "%~dp0.."
call flutter build apk --release --dart-define-from-file=config/tmdb.json --dart-define-from-file=config/supabase.json
if errorlevel 1 goto build_failed
if not exist "build\app\outputs\flutter-apk\app-release.apk" goto build_failed
if not exist "dist" mkdir "dist"
copy /Y "build\app\outputs\flutter-apk\app-release.apk" "dist\C-Nema-release.apk" >nul
if errorlevel 1 goto build_failed
for %%I in ("dist\C-Nema-release.apk") do echo Release APK: %%~fI ^(%%~zI bytes^)
echo Back up android\key.properties and android\keystore securely. Never commit them.
popd
exit /b 0
:build_failed
echo Release build failed. No new final APK was copied.
popd
exit /b 1
