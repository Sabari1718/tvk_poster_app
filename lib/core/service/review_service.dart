import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReviewService {
  static final InAppReview _inAppReview = InAppReview.instance;
  static const String _actionCounterKey = 'review_action_counter';
  static const int _threshold = 3;

  /// Increments the action counter and requests a review if the threshold is met.
  static Future<void> maybeRequestReview() async {
    final prefs = await SharedPreferences.getInstance();
    int counter = prefs.getInt(_actionCounterKey) ?? 0;
    counter++;

    if (counter >= _threshold) {
      if (await _inAppReview.isAvailable()) {
        await _inAppReview.requestReview();
        // Reset counter after requesting review to avoid annoying the user on every subsequent action
        await prefs.setInt(_actionCounterKey, 0);
      } else {
        // If not available yet, we keep the counter or maybe cap it
        await prefs.setInt(_actionCounterKey, counter);
      }
    } else {
      await prefs.setInt(_actionCounterKey, counter);
    }
  }

  /// Force a review request (e.g., from a button in settings)
  static Future<void> requestReview() async {
    if (await _inAppReview.isAvailable()) {
      await _inAppReview.requestReview();
    }
  }

  /// Open the store listing for writing a review
  static Future<void> openStoreListing() async {
    await _inAppReview.openStoreListing();
  }
}
