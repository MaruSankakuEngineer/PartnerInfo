import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/girlfriend_profile.dart';

class DataService {
  static const String _profileKey = 'girlfriend_profile';

  static DataService? _instance;
  static DataService get instance => _instance ??= DataService._();
  DataService._();

  // プロフィールを保存
  Future<void> saveProfile(GirlfriendProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    final profileJson = jsonEncode(profile.toJson());
    await prefs.setString(_profileKey, profileJson);
  }

  // プロフィールを読み込み
  Future<GirlfriendProfile?> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final profileJson = prefs.getString(_profileKey);

    if (profileJson == null) return null;

    try {
      final profileMap = jsonDecode(profileJson) as Map<String, dynamic>;
      return GirlfriendProfile.fromJson(profileMap);
    } catch (e) {
      print('プロフィール読み込みエラー: $e');
      return null;
    }
  }

  // プロフィールを削除
  Future<void> deleteProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_profileKey);
  }

  // プロフィールが存在するかチェック
  Future<bool> hasProfile() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_profileKey);
  }

  // カテゴリに項目を追加
  Future<void> addItemToCategory(
      GirlfriendProfile profile, String category, String item) async {
    if (!profile.preferences.containsKey(category)) {
      profile.preferences[category] = [];
    }
    profile.preferences[category]!.add(item);
    await saveProfile(profile);
  }

  // カテゴリから項目を削除
  Future<void> removeItemFromCategory(
      GirlfriendProfile profile, String category, String item) async {
    profile.preferences[category]?.remove(item);
    await saveProfile(profile);
  }

  // カテゴリを追加
  Future<void> addCategory(GirlfriendProfile profile, String category) async {
    profile.preferences[category] = [];
    await saveProfile(profile);
  }

  // カテゴリを削除
  Future<void> removeCategory(
      GirlfriendProfile profile, String category) async {
    profile.preferences.remove(category);
    await saveProfile(profile);
  }

  // メモを追加
  Future<void> addMemo(GirlfriendProfile profile, Memo memo) async {
    profile.memos.add(memo);
    await saveProfile(profile);
  }

  // メモを削除
  Future<void> removeMemo(GirlfriendProfile profile, String memoId) async {
    profile.memos.removeWhere((memo) => memo.id == memoId);
    await saveProfile(profile);
  }

  // タグを追加
  Future<void> addPersonalityTag(GirlfriendProfile profile, String tag) async {
    if (!profile.personalityTags.contains(tag)) {
      profile.personalityTags.add(tag);
      await saveProfile(profile);
    }
  }

  Future<void> addCharacterTag(GirlfriendProfile profile, String tag) async {
    if (!profile.characterTags.contains(tag)) {
      profile.characterTags.add(tag);
      await saveProfile(profile);
    }
  }

  // 検索機能
  List<String> searchInCategories(GirlfriendProfile profile, String query) {
    List<String> results = [];

    profile.preferences.forEach((category, items) {
      for (String item in items) {
        if (item.toLowerCase().contains(query.toLowerCase())) {
          results.add('$category: $item');
        }
      }
    });

    return results;
  }
}
