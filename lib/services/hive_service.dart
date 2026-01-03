import 'package:hive_flutter/hive_flutter.dart';

class HiveService {
  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox('users');
    await Hive.openBox('rides');
  }
   static Box usersBox = Hive.box('users');
   static Box ridesBox = Hive.box('rides');

}
