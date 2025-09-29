import 'package:heartsafe_inr/services/appwrite_service.dart';

class ProfileGuardLogic {
  static Future<bool> isProfileComplete() async {
    final userId = await AppwriteService().getUserId();
    if (userId == null) return false;
    try {
      final profileDoc = await AppwriteService().getUserProfile(userId);
      final data = profileDoc.data;
      return (data['name'] ?? '').toString().trim().isNotEmpty &&
          (data['phone'] ?? '').toString().trim().isNotEmpty &&
          data['inrMin'] != null &&
          data['inrMax'] != null &&
          (data['doctor'] ?? '').toString().trim().isNotEmpty &&
          (data['medicine'] ?? '').toString().trim().isNotEmpty &&
          (data['medicineTime'] ?? '').toString().trim().isNotEmpty;
    } catch (e) {
      return false;
    }
  }
}
