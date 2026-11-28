import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/project_provider.dart';
import '../services/image_processor.dart';
import 'editor_screen.dart';

class TextGeneratorScreen extends StatefulWidget {
  const TextGeneratorScreen({super.key});

  @override
  State<TextGeneratorScreen> createState() => _TextGeneratorScreenState();
}

class _TextGeneratorScreenState extends State<TextGeneratorScreen> {
  final TextEditingController _textController = TextEditingController(text: 'محمد و فاطمة');
  String _selectedShape = 'text';
  bool _isLoading = false;

  final List<Map<String, String>> _shapes = [
    {'id': 'text', 'title': 'إطار نص زخرفي'},
    {'id': 'islamic_star', 'title': 'نجمة إسلامية هندسية'},
    {'id': 'geometric', 'title': 'إطار هندسي للأركت'},
  ];

  Future<void> _generate() async {
    setState(() => _isLoading = true);
    try {
      Uint8List bytes = await ImageProcessor.generatePatternCanvas(
        text: _textController.text,
        shapeType: _selectedShape,
        width: 800,
        height: 800,
      );

      if (!mounted) return;
      final provider = Provider.of<ProjectProvider>(context, listen: false);
      provider.startNewProject(
        title: _textController.text.isNotEmpty ? _textController.text : 'باترون زخرفي',
        imageBytes: bytes,
        widthCm: 30.0,
        heightCm: 30.0,
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const EditorScreen()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطأ في توليد الباترون: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('مولد النصوص والزخارف')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'اختر نوع الزخرفة أو اكتب عباراتك بخطوط مناسبة للأركت:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedShape,
              decoration: const InputDecoration(
                labelText: 'نمط التصميم',
                border: OutlineInputBorder(),
              ),
              items: _shapes.map((s) {
                return DropdownMenuItem<String>(
                  value: s['id'],
                  child: Text(s['title']!),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedShape = val);
              },
            ),
            const SizedBox(height: 20),
            if (_selectedShape == 'text') ...[
              TextField(
                controller: _textController,
                decoration: const InputDecoration(
                  labelText: 'النص المراد حفره',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'ملاحظة: سيتم توليد النص بإطار زخرفي مزدوج مناسب للتفريغ بالمنشار.',
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
            ],
            const Spacer(),
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton.icon(
                    onPressed: _generate,
                    icon: const Icon(Icons.auto_awesome),
                    label: const Text('توليد الباترون الآن'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
