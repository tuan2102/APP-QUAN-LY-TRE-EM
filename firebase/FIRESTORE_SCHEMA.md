# Cấu trúc dữ liệu Firestore – Quản lý trẻ em (Flutter + Native Android)

Tên field được khai báo tập trung trong `lib/core/firebase/firestore_schema.dart`
(và `RulesFields`, `AlertFields`… trong từng feature) để khớp với Security Rules.

## 1. Sơ đồ cây

```
Firestore (database "(default)", vùng asia-southeast1 – Singapore)
│
├── users/{uid}                          Hồ sơ PHỤ HUYNH (uid = Firebase Auth, Email/Mật khẩu)
│     fullName (≤ 50 ký tự), email, phone? ("0xxxxxxxxx" hoặc "+84xxxxxxxxx"),
│     photoUrl?, photoPath? (users/{uid}/avatar_<ms>.jpg trên Storage), createdAt, updatedAt
│
├── pairingCodes/{code}                  Mã liên kết máy trẻ (Bước 4) – sống tối đa 10 phút
│     childId, childName, createdBy, createdAt (giờ máy chủ), usedBy?, usedAt?
│
├── parentInvites/{code}                 Mã mời PHỤ HUYNH PHỤ (Bước 8) – sống 24 giờ, dùng 1 lần
│     childId, childName,
│     role "editor|viewer"               ← quyền sẽ được cấp
│     createdBy, createdByName, createdAt
│     usedBy?, usedAt?                   ← phụ huynh đã tham gia
│
└── children/{childId}                   Hồ sơ TRẺ (id tự sinh)
      name, birthDate "yyyy-MM-dd", gender "male|female|other", photoUrl?, photoPath?,
      ownerId                            ← phụ huynh chính (người tạo), có toàn quyền
      parentIds[]                        ← TẤT CẢ phụ huynh được xem (dùng trong Security Rules)
      parentRoles {uid: "editor|viewer"} ← quyền của phụ huynh phụ (chủ hồ sơ không nằm ở đây)
      parentNames {uid: tên}             ← tên hiển thị, mỗi người chỉ sửa tên của mình
      joinInvite?                        ← mã mời vừa dùng (Rules đối chiếu với parentInvites)
      createdAt, updatedAt
      │
      ├── devices/{deviceId}             Máy của trẻ (Bước 4). deviceId = uid ẨN DANH của máy
      │     name, manufacturer, model, androidVersion, sdkInt,
      │     batteryPercent?, lastOnlineAt, linkedAt, pairingCode
      │
      ├── rules/current                  Bộ luật đang áp dụng (Bước 7, 10, 11, 12)
      │     weekdayLimitMinutes?, weekendLimitMinutes?   ← null = không giới hạn (1–1440)
      │     schedules [{type "sleep|study", days [1..7], start, end}]  ← phút trong ngày, ≤ 20 lịch
      │     breakEnabled, breakAfterMinutes, breakMinutes          ← "dùng X phút nghỉ Y phút"
      │     eyeRestReminder (20-20-20), bedtimeReminder (nhắc trước 15 phút),
      │     lockNewApps (app mới cài bị khóa chờ duyệt),
      │     faceDistanceCheck (Bước 12: nhắc ngồi xa / đi ngủ bằng camera trước),
      │     updatedAt, updatedBy
      │
      ├── apps/{packageName}             App đã cài trên máy trẻ (Bước 10)
      │     appName, autoCategory "study|entertainment|game|social|other", icon? (PNG ≤ 50 KB),
      │     installedAt, firstSeenAt, uninstalled, deviceId        ← máy trẻ ghi
      │     status "allowed|blocked|pending", alwaysAllowed,
      │     dailyLimitMinutes?, categoryOverride?, updatedAt?, updatedBy?   ← phụ huynh ghi
      │
      ├── usage/{yyyy-MM-dd}_{deviceId}  Thống kê 1 ngày của 1 máy (Bước 5, 6, 10, 12)
      │     date, deviceId, totalMinutes,
      │     apps  [{packageName, appName, category, minutes}]   (≤ 100 phần tử)
      │     opens [{p: package, h: giờ 0–23, n: số lần mở}]     (≤ 400 phần tử)
      │     eyeTooClose, eyeSleepy        ← CHỈ là số lần nhắc, không có ảnh / khuôn mặt
      │     updatedAt
      │
      ├── requests/{requestId}           "Xin thêm thời gian" (Bước 7)
      │     deviceId, minutes (15|30|60), reason (≤ 120 ký tự), date "yyyy-MM-dd",
      │     packageName?, appName?        ← null = xin thêm cho tổng thời gian
      │     status "pending|approved|denied", createdAt,
      │     respondedBy?, respondedByName?, respondedAt?   ← phụ huynh trả lời 1 lần
      │
      ├── alerts/{alertId}               Cảnh báo gửi phụ huynh (Bước 9, 10)
      │     type "blocked_app|new_app|other", title, message, packageName?, deviceId,
      │     createdAt, isRead
      │
      ├── tasks/{taskId}                 Nhiệm vụ & điểm thưởng (bước sau)
      ├── locations/{locationId}         Vị trí (bước sau)
      └── reports/{reportId}             Báo cáo tuần/tháng (CHỈ tóm tắt, không có lời trẻ viết)
```

## 2. Vai trò phụ huynh (Bước 8)

| Quyền | Chủ hồ sơ (`ownerId`) | Được sửa luật (`editor`) | Chỉ xem (`viewer`) |
|---|---|---|---|
| Xem thống kê, cảnh báo, yêu cầu | ✔ | ✔ | ✔ |
| Đánh dấu cảnh báo đã đọc | ✔ | ✔ | ✔ |
| Sửa hồ sơ trẻ, ảnh, giới hạn, lịch, app | ✔ | ✔ | ✘ |
| Đồng ý / từ chối xin thêm thời gian | ✔ | ✔ | ✘ |
| Tạo mã liên kết máy, đổi tên / gỡ máy | ✔ | ✔ | ✘ |
| Mời phụ huynh, đổi quyền, xóa thành viên | ✔ | ✘ | ✘ |
| Xóa hồ sơ trẻ và toàn bộ dữ liệu | ✔ | ✘ | ✘ |
| Tự rời khỏi hồ sơ | – | ✔ | ✔ |

Máy trẻ (tài khoản ẩn danh, có `devices/{uid}`) chỉ được: đọc luật + app, ghi `usage` của chính nó,
tạo `requests` ở trạng thái `pending`, tạo `alerts`, tạo / cập nhật thông tin `apps`
(không được tự đổi `status`, `alwaysAllowed`, giới hạn).

## 3. Quyền riêng tư

- Không có collection nào chứa ảnh camera hay dữ liệu khuôn mặt: Bước 12 xử lý hoàn toàn trên máy,
  chỉ gửi 2 con số `eyeTooClose`, `eyeSleepy` vào `usage`.
- Lý do xin thêm giờ do trẻ tự nhập, giới hạn 120 ký tự; báo cáo chỉ có tóm tắt.
- Xóa hồ sơ trẻ sẽ xóa lần lượt mọi subcollection (`FirestoreSchema.childSubcollections`) và ảnh trên Storage.

File rules: `firebase/firestore.rules`, `firebase/storage.rules`
(kiểm thử: 63 trường hợp chạy trên Firebase Emulator).
