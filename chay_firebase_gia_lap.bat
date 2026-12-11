@echo off
chcp 65001 >nul
REM ============================================================================
REM  Chạy Firebase GIẢ LẬP trên máy tính (không cần tài khoản Firebase).
REM  - Bấm đúp file này, để nguyên cửa sổ đen chạy, rồi bấm Run app trên máy ảo Android.
REM  - App bản debug chưa có google-services.json sẽ tự kết nối vào đây.
REM  - Xem dữ liệu (tài khoản, hồ sơ...) tại http://127.0.0.1:4000
REM  - Muốn tắt: bấm Ctrl+C trong cửa sổ này (dữ liệu được lưu lại cho lần sau).
REM ============================================================================
cd /d "%~dp0"

REM Firebase giả lập cần Java 21+, dùng Java đi kèm Android Studio
if exist "C:\Program Files\Android\Android Studio\jbr\bin\java.exe" (
  set "JAVA_HOME=C:\Program Files\Android\Android Studio\jbr"
  set "PATH=C:\Program Files\Android\Android Studio\jbr\bin;%PATH%"
)

REM Có dữ liệu đã lưu từ lần trước thì nạp lại
set "IMPORT_ARG="
if exist "firebase\emulator-data\firebase-export-metadata.json" set "IMPORT_ARG=--import=firebase\emulator-data"

echo Dang khoi dong Firebase gia lap... (lan dau mat 1-2 phut)
call npx -y firebase-tools@latest emulators:start --project demo-quanlytreem --only auth,firestore,storage %IMPORT_ARG% --export-on-exit=firebase\emulator-data
pause
