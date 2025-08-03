import 'dart:math';

class GirlfriendProfile {
  String id;
  String name;
  DateTime? birthday;
  String? imagePath;

  // カテゴリ別の好み（動的カテゴリ）
  Map<String, List<String>> preferences; // カテゴリ名 → 項目リスト
  List<String> categoryOrder; // カテゴリの表示順序

  // タグ（性格・特徴）
  List<String> personalityTags; // 性格タグ
  List<String> characterTags; // 特徴タグ

  // メモ
  List<Memo> memos;

  DateTime createdAt;
  DateTime updatedAt;

  GirlfriendProfile({
    String? id,
    required this.name,
    this.birthday,
    this.imagePath,
    Map<String, List<String>>? preferences,
    List<String>? categoryOrder,
    List<String>? personalityTags,
    List<String>? characterTags,
    List<Memo>? memos,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : id = id ?? _generateId(),
        preferences = preferences ?? {},
        categoryOrder =
            categoryOrder ?? PresetCategories.defaultCategories.toList(),
        personalityTags = personalityTags ?? [],
        characterTags = characterTags ?? [],
        memos = memos ?? [],
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  // 年齢を計算
  int? get age {
    if (birthday == null) return null;
    final now = DateTime.now();
    int age = now.year - birthday!.year;
    if (now.month < birthday!.month ||
        (now.month == birthday!.month && now.day < birthday!.day)) {
      age--;
    }
    return age;
  }

  // JSONシリアライゼーション
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'birthday': birthday?.toIso8601String(),
      'imagePath': imagePath,
      'preferences': preferences,
      'categoryOrder': categoryOrder,
      'personalityTags': personalityTags,
      'characterTags': characterTags,
      'memos': memos.map((memo) => memo.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory GirlfriendProfile.fromJson(Map<String, dynamic> json) {
    return GirlfriendProfile(
      id: json['id'],
      name: json['name'],
      birthday:
          json['birthday'] != null ? DateTime.parse(json['birthday']) : null,
      imagePath: json['imagePath'],
      preferences: Map<String, List<String>>.from(json['preferences']
              ?.map((key, value) => MapEntry(key, List<String>.from(value))) ??
          {}),
      categoryOrder: List<String>.from(
          json['categoryOrder'] ?? PresetCategories.defaultCategories),
      personalityTags: List<String>.from(json['personalityTags'] ?? []),
      characterTags: List<String>.from(json['characterTags'] ?? []),
      memos:
          (json['memos'] as List?)?.map((m) => Memo.fromJson(m)).toList() ?? [],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  GirlfriendProfile copyWith({
    String? name,
    DateTime? birthday,
    String? imagePath,
    Map<String, List<String>>? preferences,
    List<String>? categoryOrder,
    List<String>? personalityTags,
    List<String>? characterTags,
    List<Memo>? memos,
  }) {
    return GirlfriendProfile(
      id: id,
      name: name ?? this.name,
      birthday: birthday ?? this.birthday,
      imagePath: imagePath ?? this.imagePath,
      preferences: preferences ?? this.preferences,
      categoryOrder: categoryOrder ?? this.categoryOrder,
      personalityTags: personalityTags ?? this.personalityTags,
      characterTags: characterTags ?? this.characterTags,
      memos: memos ?? this.memos,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}

class Memo {
  String id;
  String content;
  DateTime createdAt;
  List<String> tags; // メモに関連するタグ

  Memo({
    String? id,
    required this.content,
    DateTime? createdAt,
    List<String>? tags,
  })  : id = id ?? _generateId(),
        createdAt = createdAt ?? DateTime.now(),
        tags = tags ?? [];

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'tags': tags,
    };
  }

  factory Memo.fromJson(Map<String, dynamic> json) {
    return Memo(
      id: json['id'],
      content: json['content'],
      createdAt: DateTime.parse(json['createdAt']),
      tags: List<String>.from(json['tags'] ?? []),
    );
  }
}

// プリセットカテゴリの定義
class PresetCategories {
  static const List<String> defaultCategories = [
    '好きな食べ物',
    '音楽・映画',
    'ファッション',
    '場所・旅行',
    '色・香り',
    '花・動物',
    '飲み物',
    'デートスポット',
    '季節・天気',
    '苦手なもの',
  ];

  static Map<String, List<String>> getDefaultPreferences() {
    return {for (String category in defaultCategories) category: <String>[]};
  }
}

// 簡易ID生成関数
String _generateId() {
  final random = Random();
  return DateTime.now().millisecondsSinceEpoch.toString() +
      random.nextInt(10000).toString();
}
