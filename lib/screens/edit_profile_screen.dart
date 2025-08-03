import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/girlfriend_profile.dart';
import '../services/data_service.dart';

class EditProfileScreen extends StatefulWidget {
  final GirlfriendProfile? profile;

  const EditProfileScreen({super.key, this.profile});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _personalityTagController = TextEditingController();
  final _characterTagController = TextEditingController();
  DateTime? _selectedBirthday;

  late GirlfriendProfile _profile;
  bool _isNew = false;

  @override
  void initState() {
    super.initState();
    _isNew = widget.profile == null;

    if (_isNew) {
      _profile = GirlfriendProfile(
        name: '',
        preferences: PresetCategories.getDefaultPreferences(),
        categoryOrder: PresetCategories.defaultCategories.toList(),
      );
    } else {
      _profile = widget.profile!;
      _nameController.text = _profile.name;
      _selectedBirthday = _profile.birthday;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? 'プロフィール作成' : 'プロフィール編集'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveProfile,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBasicInfoSection(),
              const SizedBox(height: 24),
              _buildPersonalityTagsSection(),
              const SizedBox(height: 24),
              _buildCharacterTagsSection(),
              const SizedBox(height: 24),
              _buildCategoriesSection(),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saveProfile,
                  child: Text(_isNew ? 'プロフィールを作成' : 'プロフィールを更新'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBasicInfoSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '基本情報',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: '名前',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return '名前を入力してください';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: _selectBirthday,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: '誕生日',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                child: Text(
                  _selectedBirthday != null
                      ? DateFormat('yyyy年M月d日').format(_selectedBirthday!)
                      : '誕生日を選択',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalityTagsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '性格タグ',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _profile.personalityTags
                  .map((tag) => Chip(
                        label: Text(tag),
                        onDeleted: () {
                          setState(() {
                            _profile.personalityTags.remove(tag);
                          });
                        },
                        deleteIcon: const Icon(
                          Icons.cancel,
                          size: 20,
                          color: Colors.red,
                        ),
                        backgroundColor: Colors.blue.shade50,
                      ))
                  .toList(),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _personalityTagController,
                    decoration: const InputDecoration(
                      hintText: '性格タグを入力',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () {
                    if (_personalityTagController.text.isNotEmpty) {
                      setState(() {
                        _profile.personalityTags
                            .add(_personalityTagController.text);
                        _personalityTagController.clear();
                      });
                    }
                  },
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCharacterTagsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '特徴タグ',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _profile.characterTags
                  .map((tag) => Chip(
                        label: Text(tag),
                        onDeleted: () {
                          setState(() {
                            _profile.characterTags.remove(tag);
                          });
                        },
                        deleteIcon: const Icon(
                          Icons.cancel,
                          size: 20,
                          color: Colors.red,
                        ),
                        backgroundColor: Colors.green.shade50,
                      ))
                  .toList(),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _characterTagController,
                    decoration: const InputDecoration(
                      hintText: '特徴タグを入力',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () {
                    if (_characterTagController.text.isNotEmpty) {
                      setState(() {
                        _profile.characterTags
                            .add(_characterTagController.text);
                        _characterTagController.clear();
                      });
                    }
                  },
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoriesSection() {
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
                  'カテゴリ管理',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                IconButton(
                  onPressed: _showAddCategoryDialog,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 400, // 高さを固定
              child: ReorderableListView.builder(
                itemCount: _profile.categoryOrder.length,
                onReorder: (oldIndex, newIndex) {
                  setState(() {
                    if (newIndex > oldIndex) {
                      newIndex -= 1;
                    }
                    final item = _profile.categoryOrder.removeAt(oldIndex);
                    _profile.categoryOrder.insert(newIndex, item);
                  });
                },
                itemBuilder: (context, index) {
                  final category = _profile.categoryOrder[index];
                  return Card(
                    key: ValueKey(category),
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: const Icon(Icons.drag_handle),
                      title: Text(category),
                      trailing: Switch(
                        value: _profile.preferences.containsKey(category),
                        onChanged: (value) {
                          setState(() {
                            if (value) {
                              _profile.preferences[category] = [];
                            } else {
                              _profile.preferences.remove(category);
                            }
                          });
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _selectBirthday() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedBirthday ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _selectedBirthday = picked;
      });
    }
  }

  void _showAddCategoryDialog() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('カスタムカテゴリ追加'),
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
            onPressed: () {
              if (controller.text.isNotEmpty) {
                setState(() {
                  _profile.preferences[controller.text] = [];
                  // カスタムカテゴリを順序リストに追加
                  if (!_profile.categoryOrder.contains(controller.text)) {
                    _profile.categoryOrder.add(controller.text);
                  }
                });
                Navigator.pop(context);
              }
            },
            child: const Text('追加'),
          ),
        ],
      ),
    );
  }

  void _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      final updatedProfile = _profile.copyWith(
        name: _nameController.text,
        birthday: _selectedBirthday,
      );

      await DataService.instance.saveProfile(updatedProfile);

      if (mounted) {
        Navigator.pop(context, true);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _personalityTagController.dispose();
    _characterTagController.dispose();
    super.dispose();
  }
}
