import 'package:flutter/material.dart';
import '../models/girlfriend_profile.dart';
import '../services/data_service.dart';

class CategoryScreen extends StatefulWidget {
  final GirlfriendProfile profile;
  final String category;

  const CategoryScreen({
    super.key,
    required this.profile,
    required this.category,
  });

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  late GirlfriendProfile profile;
  final _itemController = TextEditingController();

  @override
  void initState() {
    super.initState();
    profile = widget.profile;
  }

  @override
  Widget build(BuildContext context) {
    final items = profile.preferences[widget.category] ?? [];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _showDeleteCategoryDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _itemController,
                    decoration: InputDecoration(
                      hintText: '${widget.category}に追加',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _addItem,
                  child: const Text('追加'),
                ),
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inbox,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'まだ項目がありません',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '上のフィールドから項目を追加してください',
                          style: TextStyle(
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text(items[index]),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit),
                                onPressed: () => _editItem(index, items[index]),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed: () => _deleteItem(index),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _addItem() async {
    if (_itemController.text.isNotEmpty) {
      await DataService.instance.addItemToCategory(
        profile,
        widget.category,
        _itemController.text,
      );

      setState(() {
        profile.preferences[widget.category]!.add(_itemController.text);
        _itemController.clear();
      });
    }
  }

  void _editItem(int index, String currentItem) {
    final controller = TextEditingController(text: currentItem);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('項目を編集'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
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
              if (controller.text.isNotEmpty &&
                  controller.text != currentItem) {
                setState(() {
                  profile.preferences[widget.category]![index] =
                      controller.text;
                });
                await DataService.instance.saveProfile(profile);
                if (mounted) Navigator.pop(context);
              }
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }

  void _deleteItem(int index) async {
    final item = profile.preferences[widget.category]![index];

    await DataService.instance.removeItemFromCategory(
      profile,
      widget.category,
      item,
    );

    setState(() {
      profile.preferences[widget.category]!.removeAt(index);
    });
  }

  void _showDeleteCategoryDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('カテゴリを削除'),
        content: Text('「${widget.category}」カテゴリを削除しますか？\nこの操作は取り消せません。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () async {
              await DataService.instance
                  .removeCategory(profile, widget.category);
              if (mounted) {
                Navigator.pop(context); // ダイアログを閉じる
                Navigator.pop(context, true); // カテゴリ画面を閉じる
              }
            },
            child: const Text('削除'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _itemController.dispose();
    super.dispose();
  }
}
