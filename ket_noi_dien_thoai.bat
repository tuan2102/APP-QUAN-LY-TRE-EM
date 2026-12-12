@echo off
chcp 65001 >nul
REM ============================================================================
REM  Nối điện thoại THẬT (cắm cáp USB) với Firebase GIẢ LẬP trên máy tính.
REM  - Chạy chay_firebase_gia_lap.bat trước, rồi bấm đúp file này.
REM  - App bản debug trên điện thoại sẽ gọi 127.0.0.1, lệnh "adb reverse" chuyển
REM    các cổng đó qua cáp USB về máy tính (Auth 9099, Firestore 8080, Storage 9199).
REM  - Rút cáp ra cắm lại / khởi động lại điện thoại thì chạy lại file này.
REM  - Dùng Wi-Fi thay cáp: flutter run --dart-define=FIREBASE_EMULATOR_HOST=<IP máy tính>
REM ============================================================================

set "ADB=%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe"
if not exist "%ADB%" set "ADB=adb"

set FOUND=0
for /f "skip=1 tokens=1,2" %%A in ('"%ADB%" devices') do (
  if "%%B"=="device" (
    echo %%A | findstr /b "emulator-" >nul || (
      set FOUND=1
      echo Đang nối cổng cho điện thoại %%A ...
      "%ADB%" -s %%A reverse tcp:9099 tcp:9099 >nul
      "%ADB%" -s %%A reverse tcp:8080 tcp:8080 >nul
      "%ADB%" -s %%A reverse tcp:9199 tcp:9199 >nul
      "%ADB%" -s %%A reverse --list
    )
  )
)

if "%FOUND%"=="0" (
  echo Không thấy điện thoại nào. Kiểm tra:
  echo  - Đã cắm cáp USB và bật "Gỡ lỗi USB" trong Tùy chọn nhà phát triển
  echo  - Đã bấm "Cho phép" khi điện thoại hỏi tin cậy máy tính này
) else (
  echo.
  echo Xong! Mở app trên điện thoại là kết nối được Firebase giả lập.
)
echo.
pause
