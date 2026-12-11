# Cấu trúc dữ liệu Firestore – Quản lý trẻ em (Flutter + Native Android)

## 1. Sơ đồ cây

```
Firestore (database "(default)", vùng asia-southeast1 – Singapore)
│
├── users/{uid}                          Hồ sơ PHỤ HUYNH (uid = Firebase Auth, Email/Mật khẩu)
│     fullName, email, phone?, photoUrl?, createdAt, updatedAt
│
├── pairingCodes/{code}                  Mã liên kết QR (Bước 4) – sống tối đa 10 phút
│     childId, childName,                ← hồ sơ trẻ sẽ được liên kết
│     createdBy                          ← uid phụ huynh tạo mã
│     createdAt                          ← giờ MÁY CHỦ, Rules tính hạn 10 phút từ đây
│     usedBy?, usedAt?                   ← uid máy trẻ đã dùng mã (null = chưa dùng)
│
└── children/{childId}                   Hồ sơ TRẺ (id tự sinh)
      name, birthDate "yyyy-MM-dd", gender "male|female|other",
      photoUrl?, photoPath?,
      ownerId      ← phụ huynh chính (người tạo)
      parentIds[]  ← TẤT CẢ phụ huynh được quyền (dùng trong Security Rules)
      createdAt, updatedAt
      │
      ├── devices/{deviceId}             Máy của trẻ (Bước 4). deviceId = uid ẨN DANH của máy
      │     name (phụ huynh đổi được), manufacturer, model, androidVersion, sdkInt,
      │     batteryPercent?, lastOnlineAt  ← máy trẻ cập nhật mỗi lần mở app
      │     linkedAt, pairingCode          ← thời điểm + mã đã dùng để liên kết
      │
      ├── rules/current                  Bộ luật đang áp dụng (Bước 7, 9–11)
      │     weekdayLimitMinutes, weekendLimitMinutes,
      │     appLimits {package: phút}, blockedPackages[], updatedAt, updatedBy
      │
      ├── usage/{yyyy-MM-dd}_{deviceId}  Thống kê 1 ngày của 1 máy (Bước 5–6)
      │     date, deviceId, totalMinutes, apps [{packageName, appName, category, minutes}], updatedAt
      │
      ├── requests/{requestId}           "Xin thêm thời gian" (Bước 7)
      │     minutes, reason, status "pending|approved|denied",
      │     createdAt, respondedBy, respondedAt
      │
      ├── tasks/{taskId}                 Nhiệm vụ & điểm thưởng (Bước 12)
      │     title, points, dueAt, status, createdBy
      │
      ├── locations/{locationId}         Vị trí (GĐ3)
      │     latitude, longitude, accuracyMeters, batteryPercent, recordedAt
      │
      ├── alerts/{alertId}               Cảnh báo gửi phụ huynh
      │     type, title, message, createdAt, isRead
      │
      └── reports/{reportId}             Báo cáo tuần/tháng
            period, startDate, endDate, totalMinutes,
            complianceScore, moodSummary (CHỈ tóm tắt, không có lời trẻ viết)
```

File rules: `firebase/firestore.rules`, `firebase/storage.rules`.
