import 'dart:convert';
import 'package:mama_story_flutter/models/profiles/profile.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileStorage {
  ProfileStorage._();

  static const _storageKey = "profile_data";

  /// Get the stored profile, or null if none
  static Future<ProfileData?> getProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_storageKey);

      if (jsonString == null) {
        return null;
      }

      final json = jsonDecode(jsonString);
      final profile = ProfileData.fromJson(json);
      return profile;
    } catch (e) {
      await clearProfile();
      return null;
    }
  }

  /// Save profile data
  static Future<void> setProfile(ProfileData? profile) async {
    if (profile == null) {
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = jsonEncode(profile.toJson());
      await prefs.setString(_storageKey, jsonString);
    } catch (e) {
      // Silently fail
    }
  }

  /// Remove the stored profile
  static Future<void> clearProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_storageKey);
    } catch (e) {
      // Silently fail
    }
  }
}
