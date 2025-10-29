import 'package:shared_preferences/shared_preferences.dart';

class OfflineStorage {
  void storeUserInfo(dynamic result, String phone, String password) async {
    final pref = await SharedPreferences.getInstance();
    await pref.setString('u_id', result[0]['id']);
    await pref.setString('u_name', result[0]['name']);
    await pref.setString('u_role', result[0]['role']);
    await pref.setString('u_phone', phone);
    await pref.setString('u_password', password);
  }

  Future<Map<String, dynamic>> retrieveUserInfo() async {
    final pref = await SharedPreferences.getInstance();

    Map<String, dynamic> userInfo = {};
    userInfo.addAll({
      'u_id': pref.getString('u_id'),
      'u_name': pref.getString('u_name'),
      'u_role': pref.getString('u_role'),
      'u_phone': pref.getString('u_phone'),
      'u_password': pref.getString('u_password'),
    });

    return userInfo;
  }

  Future<bool> isLoggedIn() async {
    final pref = await SharedPreferences.getInstance();
    return pref.getString('u_id')!.isNotEmpty || pref.getString('u_id')! != '';
  }

  Future<String> getUserId() async {
    final pref = await SharedPreferences.getInstance();
    return pref.getString('u_id')!;
  }
}
