import 'dart:io';
import 'package:flutter/material.dart';
import '../models/item.dart';
import '../services/api_service.dart';

class ResultScreen extends StatefulWidget {
  final Map<String, dynamic> data;
  final void Function(String, {dynamic params}) onNavigate;

  const ResultScreen({super.key, required this.data, required this.onNavigate});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  late Item _item;
  static const _categories = ['衣橱', '办公用品', '厨具', '电子设备', '书籍', '其他'];

  @override
  void initState() {
    super.initState();
    _item = Item(
      name: widget.data['name'] ?? '',
      category: widget.data['category'] ?? '其他',
      subCategory: widget.data['sub_category'] ?? '',
      price: (widget.data['estimated_price'] ?? widget.data['price'] ?? 0).toDouble(),
      imageUrl: widget.data['image_url'] ?? '',
      note: widget.data['note'] ?? '',
    );
  }

  Future<void> _handleSave() async {
    await api.createItem(_item);
    widget.onNavigate('home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 60, bottom: 120),
        child: Column(
          children: [
            // Top bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => widget.onNavigate('camera'),
                    child: const CircleAvatar(
                      backgroundColor: Colors.transparent,
                      child: Icon(Icons.close, color: Colors.grey),
                    ),
                  ),
                  const Text(
                    '识别结果',
                    style: TextStyle(
                      color: Color(0xFFFFB778),
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                  const CircleAvatar(
                    backgroundColor: Colors.transparent,
                    child: Icon(Icons.share, color: Colors.grey),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Image
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(32),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Container(
                        color: const Color(0xFFE2E8F0),
                        child: _buildImage(),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 16,
                    right: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_circle, color: Color(0xFFFFB778), size: 16),
                          SizedBox(width: 6),
                          Text(
                            'AI ANALYZED',
                            style: TextStyle(
                              color: Color(0xFFFFB778),
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Name field
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: _CardField(
                label: 'ITEM NAME',
                child: Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        initialValue: _item.name,
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                        onChanged: (v) => _item = _item.copyWith(name: v),
                      ),
                    ),
                    const Icon(Icons.edit, color: Color(0xFFFFB778), size: 20),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Category & Price
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  Expanded(
                    child: _CardField(
                      label: 'CATEGORY',
                      child: DropdownButtonFormField<String>(
                        value: _categories.contains(_item.category) ? _item.category : '其他',
                        items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _item = _item.copyWith(category: v));
                        },
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _CardField(
                      label: 'PRICE',
                      child: TextFormField(
                        initialValue: _item.price.toString(),
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                        style: const TextStyle(fontSize: 16),
                        onChanged: (v) => _item = _item.copyWith(price: double.tryParse(v) ?? 0),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Description
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: _CardField(
                label: 'DESCRIPTION',
                child: TextFormField(
                  initialValue: _item.note ?? '',
                  maxLines: 4,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  style: const TextStyle(fontSize: 14),
                  onChanged: (v) => _item = _item.copyWith(note: v),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _handleSave,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFB778),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                elevation: 4,
              ),
              child: const Text('保存 (Save)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImage() {
    final url = _item.imageUrl ?? '';
    if (url.isEmpty) return const Icon(Icons.inventory_2, size: 64, color: Colors.grey);
    if (url.startsWith('http')) {
      return Image.network(url, fit: BoxFit.cover);
    }
    final file = File(url);
    if (file.existsSync()) return Image.file(file, fit: BoxFit.cover);
    return const Icon(Icons.inventory_2, size: 64, color: Colors.grey);
  }
}

class _CardField extends StatelessWidget {
  final String label;
  final Widget child;

  const _CardField({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}
