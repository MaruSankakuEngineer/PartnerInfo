import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/girlfriend_profile.dart';
import '../services/data_service.dart';
import 'edit_profile_screen.dart';
import 'category_screen.dart';
import 'memo_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  GirlfriendProfile? profile;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final loadedProfile = await DataService.instance.loadProfile();
    setState(() {
      profile = loadedProfile;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (profile == null) {
      return _buildWelcomeScreen();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('PartnerInfo'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _navigateToEdit(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildProfileCard(),
            const SizedBox(height: 20),
            _buildCategoryGrid(),
            const SizedBox(height: 20),
            _buildRecentMemos(),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeScreen() {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.favorite,
                size: 80,
                color: Colors.pink,
              ),
              const SizedBox(height: 24),
              Text(
                'PartnerInfo',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'パートナーの好みや性格を記録して\nより深い関係を築きましょう',
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              FilledButton.icon(
                onPressed: () => _navigateToEdit(),
                icon: const Icon(Icons.add),
                label: const Text('プロフィールを作成'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.pink.shade100,
                  backgroundImage: profile!.imagePath != null
                      ? NetworkImage(profile!.imagePath!)
                      : null,
                  child: profile!.imagePath == null
                      ? const Icon(Icons.person, size: 40, color: Colors.pink)
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile!.name,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      if (profile!.age != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          '${profile!.age}歳',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                      if (profile!.birthday != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          '誕生日: ${DateFormat('M月d日').format(profile!.birthday!)}',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (_getRecentTags().isNotEmpty) ...[
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: _getRecentTags()
                    .take(6)
                    .map((tag) => Chip(
                          label: Text(tag),
                          backgroundColor: Colors.pink.shade50,
                        ))
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryGrid() {
    // categoryOrderに従って、実際に設定されているカテゴリのみを順序通りに取得
    final categories = profile!.categoryOrder
        .where((category) => profile!.preferences.containsKey(category))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'カテゴリ',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.5,
          ),
          itemCount: categories.length + 1,
          itemBuilder: (context, index) {
            if (index == categories.length) {
              return _buildAddCategoryCard();
            }
            return _buildCategoryCard(categories[index]);
          },
        ),
      ],
    );
  }

  Widget _buildCategoryCard(String category) {
    final itemCount = profile!.preferences[category]?.length ?? 0;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _navigateToCategory(category),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                category,
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Text(
                '$itemCount個の項目',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey.shade600,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddCategoryCard() {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _showAddCategoryDialog(),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add, size: 32, color: Colors.grey),
            SizedBox(height: 8),
            Text(
              'カテゴリを追加',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentMemos() {
    if (profile!.memos.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text(
                'メモ',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Text(
                'まだメモがありません',
                style: TextStyle(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => _navigateToMemo(),
                icon: const Icon(Icons.add),
                label: const Text('メモを追加'),
              ),
            ],
          ),
        ),
      );
    }

    final recentMemos = profile!.memos
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'メモ',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                TextButton(
                  onPressed: () => _navigateToMemo(),
                  child: const Text('すべて見る'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...recentMemos.take(3).map((memo) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    memo.content,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                )),
          ],
        ),
      ),
    );
  }

  List<String> _getRecentTags() {
    List<String> allTags = [];
    allTags.addAll(profile!.personalityTags);
    allTags.addAll(profile!.characterTags);
    return allTags;
  }

  void _navigateToEdit() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(profile: profile),
      ),
    );
    if (result == true) {
      _loadProfile();
    }
  }

  void _navigateToCategory(String category) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CategoryScreen(
          profile: profile!,
          category: category,
        ),
      ),
    );
    if (result == true) {
      _loadProfile();
    }
  }

  void _navigateToMemo() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MemoScreen(profile: profile!),
      ),
    );
    if (result == true) {
      _loadProfile();
    }
  }

  void _showAddCategoryDialog() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('新しいカテゴリ'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'カテゴリ名を入力',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                await DataService.instance
                    .addCategory(profile!, controller.text);
                if (mounted) {
                  Navigator.pop(context);
                  _loadProfile();
                }
              }
            },
            child: const Text('追加'),
          ),
        ],
      ),
    );
  }
}
