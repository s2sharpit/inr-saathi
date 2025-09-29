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
          data['inr_min'] != null &&
          data['inr_max'] != null &&
          (data['doctor'] ?? '').toString().trim().isNotEmpty &&
          (data['medication'] ?? '').toString().trim().isNotEmpty &&
          (data['medicine_time'] ?? '').toString().trim().isNotEmpty;
    } catch (e) {
      return false;
    }
  }
}
