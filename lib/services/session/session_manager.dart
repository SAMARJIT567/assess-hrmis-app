import 'package:gmda_hr/common/common.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:gmda_hr/models/models.dart';

class SessionManagerServcie {
  late FlutterSecureStorage secureStorage;

  SessionManagerServcie() {
    secureStorage = const FlutterSecureStorage(
        aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ));
  }

  Future<void> saveAuthToken(String token) async {
    await secureStorage.write(key: keyToken, value: token);
  }

  Future<String?> getToken() async {
    return await secureStorage.read(key: keyToken);
  }

  Future<void> deleteToken() async {
    await secureStorage.delete(key: keyToken);
  }

  Future<void> deleteAll() async {
    await secureStorage.deleteAll();
  }

  Future<bool> deleteSession() async {
    await deleteAll();
    return true;
  }

  Future<bool> hasSession() async {
    String? token = await getToken();
    return token != null;
  }

  Future<void> saveUserFullName(String? userFullName) async {
    await secureStorage.write(key: keyUserFullName, value: userFullName);
  }

  Future<String?> getUserFullName() async {
    return await secureStorage.read(key: keyUserFullName);
  }

  Future<void> saveUserId(String userId) async {
    await secureStorage.write(key: keyUserId, value: userId);
  }

  Future<String?> getUserId() async {
    return await secureStorage.read(key: keyUserId);
  }

  Future<void> saveUserEmpCode(String? empCode) async {
    await secureStorage.write(key: keyUserEmpCode, value: empCode);
  }

  Future<String?> getUserEmpCode() async {
    return await secureStorage.read(key: keyUserEmpCode);
  }

  Future<void> saveUserPhone(String? userPhone) async {
    await secureStorage.write(key: keyUserPhone, value: userPhone);
  }

  Future<String?> getUserphone() async {
    return await secureStorage.read(key: keyUserPhone);
  }

  Future<void> saveUserEmail(String? userEmail) async {
    await secureStorage.write(key: keyUserEmail, value: userEmail);
  }

  Future<String?> getUserEmail() async {
    return await secureStorage.read(key: keyUserEmail);
  }

  Future<void> saveUserCountryId(String? countryId) async {
    await secureStorage.write(key: keyUserCountryId, value: countryId);
  }

  Future<String?> getUserCountryId() async {
    return await secureStorage.read(key: keyUserCountryId);
  }

  Future<void> saveUserProvince(String? province) async {
    await secureStorage.write(key: keyUserProvince, value: province);
  }

  Future<String?> getUserProvince() async {
    return await secureStorage.read(key: keyUserProvince);
  }

  Future<void> saveUserShiftId(String? shiftId) async {
    await secureStorage.write(key: keyUserShiftId, value: shiftId);
  }

  Future<void> saveUserRoster(String? roster) async {
    await secureStorage.write(key: keyUserRoster, value: roster);
  }

  Future<void> saveUserLastRosterResetDt(String? lastRosterResetDt) async {
    await secureStorage.write(
        key: keyUserLastRosterResetDt, value: lastRosterResetDt);
  }

  Future<String?> getUserShiftId() async {
    return await secureStorage.read(key: keyUserShiftId);
  }

  Future<String?> getUserRoster() async {
    return await secureStorage.read(key: keyUserRoster);
  }

  Future<String?> getUserLastRosterResetDt() async {
    return await secureStorage.read(key: keyUserLastRosterResetDt);
  }

  Future<void> saveUserData(User user) async {
    await saveUserId(user.id.toString());
    await saveUserFullName(user.name);
    await saveUserEmail(user.email);
    await saveUserEmpCode(user.empCode);

    // Save new fields if they are not null
    if (user.shiftId != null) {
      await saveUserShiftId(user.shiftId.toString());
    }
    if (user.roster != null) {
      await saveUserRoster(user.roster.toString());
    }
    if (user.lastRosterResetDt != null) {
      await saveUserLastRosterResetDt(
          user.lastRosterResetDt!.toIso8601String());
    }
  }
}
