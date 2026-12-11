/// Tên collection, field và đường dẫn Storage, viết tập trung 1 chỗ để khớp Security Rules.
abstract final class FirestoreSchema {
  static const users = 'users';
  static const children = 'children';
  static const pairingCodes = 'pairingCodes';

  // Collection con bên dưới children/{childId}
  static const devices = 'devices';
  static const rules = 'rules';
  static const usage = 'usage';
  static const requests = 'requests';
  static const tasks = 'tasks';
  static const locations = 'locations';
  static const alerts = 'alerts';
  static const reports = 'reports';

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
  ];

  static String usageDocId(String date, String deviceId) => '${date}_$deviceId';

  static String childAvatarPath(String childId, int timeMillis) =>
      '$children/$childId/avatar_$timeMillis.jpg';
}

abstract final class UserFields {
  static const fullName = 'fullName';
  static const email = 'email';
  static const phone = 'phone';
  static const photoUrl = 'photoUrl';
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
}
