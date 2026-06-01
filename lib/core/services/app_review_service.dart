import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppReviewService {
  static final InAppReview _inAppReview = InAppReview.instance;
  
  /// Reusable function to request an app review
  static Future<void> requestAppReview() async {
    try {
      // 1. Check if the API is available (supported on Android/iOS/MacOS)
      if (await _inAppReview.isAvailable()) {
        // 2. Request the native in-app review dialog
        await _inAppReview.requestReview();
      } else {
        // 3. Fallback: Open the store listing if the native dialog is unavailable
        await _inAppReview.openStoreListing();
      }
    } catch (e) {
      // Ensure no crash if the API fails or is unavailable
      debugPrint("Error requesting app review: $e");
    }
  }

  /// BONUS: Trigger the review conditionally (e.g., after 3 app opens)
  static Future<void> checkAndRequestReviewConditionally() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      int appOpens = prefs.getInt('app_opens_count') ?? 0;
      appOpens++;
      
      await prefs.setInt('app_opens_count', appOpens);

      // Trigger the review on the 3rd, 10th, and 20th app open
      if (appOpens == 3 || appOpens == 10 || appOpens == 20) {
        await requestAppReview();
      }
    } catch (e) {
      debugPrint("Error checking review conditions: $e");
    }
  }
}
