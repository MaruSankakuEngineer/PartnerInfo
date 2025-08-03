import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/girlfriend_profile.dart';
import '../services/data_service.dart';

class MemoScreen extends StatefulWidget {
  final GirlfriendProfile profile;

  const MemoScreen({super.key, required this.profile});

  @override
  State<MemoScreen> createState() => _MemoScreenState();
}

class _MemoScreenState extends State<MemoScreen> {
  late GirlfriendProfile profile;
  final _memoController = TextEditingController();
  final _tagController = TextEditingController();
  List<String> _selectedTags = [];

  @override
  void initState() {
    super.initState();
    profile = widget.profile;
  }

  @override
  Widget build(BuildContext context) {
    final sortedMemos = List<Memo>.from(profile.memos)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return Scaffold(
      appBar: AppBar(
        title: const Text('📝 メモ'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showAddMemoDialog,
          ),
        ],
      ),
      body: sortedMemos.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: sortedMemos.length,
              itemBuilder: (context, index) {
                return _buildMemoCard(sortedMemos[index]);
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddMemoDialog,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.note_add,
              size: 80,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 24),
            Text(
              'まだメモがありません',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.grey.shade600,
                  ),
            ),
            const SizedBox(height: 16),
            Text(
              'パートナーとの思い出や気づいたことを\nメモに残しましょう',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.grey.shade500,
                  ),
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: _showAddMemoDialog,
              icon: const Icon(Icons.add),
              label: const Text('最初のメモを作成'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMemoCard(Memo memo) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('yyyy年M月d日 HH:mm').format(memo.createdAt),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                ),
                PopupMenuButton(
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'edit',
                      child: const Row(
                        children: [
                          Icon(Icons.edit),
                          SizedBox(width: 8),
                          Text('編集'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: const Row(
                        children: [
                          Icon(Icons.delete, color: Colors.red),
                          SizedBox(width: 8),
                          Text('削除', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                  onSelected: (value) {
                    switch (value) {
                      case 'edit':
                        _editMemo(memo);
                        break;
                      case 'delete':
                        _deleteMemo(memo);
                        break;
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              memo.content,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            if (memo.tags.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: memo.tags
                    .map((tag) => Chip(
                          label: Text(tag),
                          backgroundColor: Colors.pink.shade50,
                          labelStyle: const TextStyle(fontSize: 12),
                        ))
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showAddMemoDialog() {
    _memoController.clear();
    _selectedTags.clear();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('新しいメモ'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _memoController,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    hintText: 'メモを入力...',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('タグ（任意）'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  children: _selectedTags
                      .map((tag) => Chip(
                            label: Text(tag),
                            onDeleted: () {
                              setDialogState(() {
                                _selectedTags.remove(tag);
                              });
                            },
                          ))
                      .toList(),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _tagController,
                        decoration: const InputDecoration(
                          hintText: 'タグを追加',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () {
                        if (_tagController.text.isNotEmpty) {
                          setDialogState(() {
                            _selectedTags.add(_tagController.text);
                            _tagController.clear();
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
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('キャンセル'),
            ),
            FilledButton(
              onPressed: () => _addMemo(),
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );
  }

  void _addMemo() async {
    if (_memoController.text.isNotEmpty) {
      final memo = Memo(
        content: _memoController.text,
        tags: List.from(_selectedTags),
      );

      await DataService.instance.addMemo(profile, memo);

      setState(() {
        profile.memos.add(memo);
      });

      if (mounted) Navigator.pop(context);
    }
  }

  void _editMemo(Memo memo) {
    _memoController.text = memo.content;
    _selectedTags = List.from(memo.tags);

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('メモを編集'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _memoController,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('タグ'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  children: _selectedTags
                      .map((tag) => Chip(
                            label: Text(tag),
                            onDeleted: () {
                              setDialogState(() {
                                _selectedTags.remove(tag);
                              });
                            },
                          ))
                      .toList(),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _tagController,
                        decoration: const InputDecoration(
                          hintText: 'タグを追加',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () {
                        if (_tagController.text.isNotEmpty) {
                          setDialogState(() {
                            _selectedTags.add(_tagController.text);
                            _tagController.clear();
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
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('キャンセル'),
            ),
            FilledButton(
              onPressed: () => _saveMemoChanges(memo),
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );
  }

  void _saveMemoChanges(Memo memo) async {
    if (_memoController.text.isNotEmpty) {
      final index = profile.memos.indexWhere((m) => m.id == memo.id);
      if (index != -1) {
        profile.memos[index] = Memo(
          id: memo.id,
          content: _memoController.text,
          createdAt: memo.createdAt,
          tags: List.from(_selectedTags),
        );

        await DataService.instance.saveProfile(profile);
        setState(() {});

        if (mounted) Navigator.pop(context);
      }
    }
  }

  void _deleteMemo(Memo memo) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('メモを削除'),
        content: const Text('このメモを削除しますか？\nこの操作は取り消せません。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await DataService.instance.removeMemo(profile, memo.id);
              setState(() {
                profile.memos.removeWhere((m) => m.id == memo.id);
              });
              if (mounted) Navigator.pop(context);
            },
            child: const Text('削除'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _memoController.dispose();
    _tagController.dispose();
    super.dispose();
  }
}
