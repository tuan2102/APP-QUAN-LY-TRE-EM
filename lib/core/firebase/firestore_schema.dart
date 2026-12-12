/// Tên collection, field và đường dẫn Storage, viết tập trung 1 chỗ để khớp Security Rules.
abstract final class FirestoreSchema {
  static const users = 'users';
  static const children = 'children';
  static const pairingCodes = 'pairingCodes';

  /// Bước 8: mã mời phụ huynh phụ.
  static const parentInvites = 'parentInvites';

  // Collection con bên dưới children/{childId}
  static const devices = 'devices';
  static const rules = 'rules';
  static const usage = 'usage';
  static const requests = 'requests';
  static const tasks = 'tasks';
  static const locations = 'locations';
  static const alerts = 'alerts';
  static const reports = 'reports';

  /// Bước 10: app đã cài trên máy trẻ, id = packageName.
  static const apps = 'apps';

  /// Document duy nhất trong `rules`.
  static const currentRules = 'current';

  /// Firestore không tự xóa subcollection khi xóa document cha -> xóa lần lượt.
  static const childSubcollections = [
    devices,
    rules,
    usage,
    requests,
    tasks,
    locations,
    alerts,
    reports,
    apps,
  ];

  static String usageDocId(String date, String deviceId) => '${date}_$deviceId';

  static String childAvatarPath(String childId, int timeMillis) =>
      '$children/$childId/avatar_$timeMillis.jpg';

  static String userAvatarPath(String uid, int timeMillis) => '$users/$uid/avatar_$timeMillis.jpg';
}

abstract final class UserFields {
  static const fullName = 'fullName';
  static const email = 'email';
  static const phone = 'phone';
  static const photoUrl = 'photoUrl';
  static const photoPath = 'photoPath';
  static const createdAt = 'createdAt';
  static const updatedAt = 'updatedAt';
}

abstract final class ChildFields {
  static const name = 'name';
  static const birthDate = 'birthDate';
  static const gender = 'gender';
  static const photoUrl = 'photoUrl';
  static const photoPath = 'photoPath';
  static const ownerId = 'ownerId';
  static const parentIds = 'parentIds';

  /// Bước 8: vai trò phụ huynh phụ `{uid: 'editor' | 'viewer'}` (chủ hồ sơ không nằm trong đây).
  static const parentRoles = 'parentRoles';

  /// Bước 8: tên hiển thị của các phụ huynh `{uid: tên}`.
  static const parentNames = 'parentNames';

  /// Bước 8: mã mời vừa dùng khi phụ huynh phụ tham gia (Security Rules đối chiếu với `parentInvites`).
  static const joinInvite = 'joinInvite';
  static const createdAt = 'createdAt';
  static const updatedAt = 'updatedAt';
}

abstract final class DeviceFields {
  static const name = 'name';
  static const manufacturer = 'manufacturer';
  static const model = 'model';
  static const androidVersion = 'androidVersion';
  static const sdkInt = 'sdkInt';
  static const batteryPercent = 'batteryPercent';
  static const lastOnlineAt = 'lastOnlineAt';
  static const linkedAt = 'linkedAt';
  static const pairingCode = 'pairingCode';
}

abstract final class PairingFields {
  static const childId = 'childId';
  static const childName = 'childName';
  static const createdBy = 'createdBy';
  static const createdAt = 'createdAt';
  static const usedBy = 'usedBy';
  static const usedAt = 'usedAt';
}

abstract final class UsageFields {
  static const date = 'date';
  static const deviceId = 'deviceId';
  static const totalMinutes = 'totalMinutes';
  static const apps = 'apps';
  static const updatedAt = 'updatedAt';

  static const appPackage = 'packageName';
  static const appName = 'appName';
  static const appCategory = 'category';
  static const appMinutes = 'minutes';

  /// Bước 10: số lần mở app theo giờ `[{p: package, h: giờ, n: số lần}]`.
  static const opens = 'opens';
  static const openPackage = 'p';
  static const openHour = 'h';
  static const openCount = 'n';

  /// Bước 12: số lần nhắc ngồi xa / nhắc đi ngủ trong ngày (chỉ là con số, không có ảnh).
  static const eyeTooClose = 'eyeTooClose';
  static const eyeSleepy = 'eyeSleepy';

  /// Bảo vệ mắt và tư thế (Nhóm 1): số lần nhắc chớp mắt / ngẩng đầu / ngồi dậy / bật đèn.
  static const eyeFewBlinks = 'eyeFewBlinks';
  static const eyeHeadDown = 'eyeHeadDown';
  static const eyeLyingDown = 'eyeLyingDown';
  static const eyeTooDark = 'eyeTooDark';
}

abstract final class InviteFields {
  static const childId = 'childId';
  static const childName = 'childName';
  static const role = 'role';
  static const createdBy = 'createdBy';
  static const createdByName = 'createdByName';
  static const createdAt = 'createdAt';
  static const usedBy = 'usedBy';
  static const usedAt = 'usedAt';
}
