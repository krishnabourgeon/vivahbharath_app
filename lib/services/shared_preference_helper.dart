import 'dart:developer';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_config.dart';

class SharedPreferenceHelper {
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString("token", token);
    AppConfig.accessToken = token;
    log("SAVED TOKEN : $token");
  }

  static Future<void> saveCounterID(String counterID) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString("counter", counterID);
    AppConfig.counterID = counterID;
    log("SAVED COUNTER : $counterID");
  }

  static Future<String> getCounterID() async {
    final prefs = await SharedPreferences.getInstance();
    String id = prefs.getString("counter") ?? "";
    log('counter $id');
    AppConfig.counterID = id;
    return id;
  }

  static Future<String> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    String token = prefs.getString("token") ?? "";
    log(token);
    AppConfig.accessToken = token;
    return token;
  }

  static Future<void> clearWholeData() async {
    AppConfig.accessToken = null;
    final prefs = await SharedPreferences.getInstance();
    prefs.clear();
  }

  // Clears just the session token so the app treats the user as logged out.
  // Deliberately leaves "registration_complete" alone — a logged-out user on
  // a device that already finished onboarding should land back on the
  // sign-in screen next launch, not the new-user onboarding wizard.
  static Future<void> logout() async {
    AppConfig.accessToken = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("token");
    await prefs.remove("subscription_chosen");
    await prefs.remove("is_approved");
    await prefs.remove("user_id");
    // "subscription_chosen_users" is kept on purpose: a member who already
    // picked a plan must not see the subscription screen at the next login.
  }

  // Id of the signed-in member (from the sign-in response).
  static Future<void> saveUserId(int? id) async {
    final prefs = await SharedPreferences.getInstance();
    if (id == null) {
      await prefs.remove("user_id");
    } else {
      await prefs.setInt("user_id", id);
    }
  }

  static Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt("user_id");
  }

  // Whether admin has approved the profile (from the sign-in response).
  // Defaults to true so members who logged in before this flag existed
  // aren't sent to the pending screen.
  static Future<void> saveApproved(bool approved) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool("is_approved", approved);
  }

  static Future<bool> isApproved() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool("is_approved") ?? true;
  }

  // Remembers that the signed-in member has picked a package, so the next
  // launch / login goes straight to the dashboard.
  // Also records the member's id in "subscription_chosen_users", which
  // survives logout, so the choice is remembered on later logins.
  static Future<void> saveSubscriptionChosen(bool chosen) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool("subscription_chosen", chosen);
    final id = prefs.getInt("user_id");
    if (chosen && id != null) {
      final users = prefs.getStringList("subscription_chosen_users") ?? [];
      if (!users.contains('$id')) {
        await prefs.setStringList(
            "subscription_chosen_users", [...users, '$id']);
      }
    }
  }

  static Future<bool> isSubscriptionChosen() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool("subscription_chosen") ?? false) return true;
    final id = prefs.getInt("user_id");
    if (id == null) return false;
    final users = prefs.getStringList("subscription_chosen_users") ?? const [];
    return users.contains('$id');
  }

  // Marks that this device has finished the onboarding wizard at least once.
  // Backed by SharedPreferences, which is wiped on uninstall — so a fresh
  // install always starts at onboarding again, never auto-routed to sign-in.
  static Future<void> saveRegistrationComplete() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool("registration_complete", true);
  }

  static Future<bool> isRegistrationComplete() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool("registration_complete") ?? false;
  }
}
