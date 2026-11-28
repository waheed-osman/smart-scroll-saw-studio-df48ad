import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import '../providers/project_provider.dart';
import '../services/image_processor.dart';
import 'editor_screen.dart';
import 'projects_screen.dart';
import 'text_generator_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _pickImage(BuildContext context) async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 90);
      if (pickedFile == null) return;
      final bytes = await pickedFile.readAsBytes();

      if (!context.mounted) return;
      final provider = Provider.of<ProjectProvider>(context, listen: false);
      provider.startNewProject(
        title: 'مشروع أركت جديد',
        imageBytes: bytes,
        widthCm: 25.0,
        heightCm: 25.0,
      );

      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const EditorScreen()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطأ في اختيار الصورة: $e')),
      );
    }
  }

  Future<void> _pickFile(BuildContext context) async {
    try {
      final result = await FilePicker.platform.pickFiles(type: FileType.image, withData: true);
      if (result == null || result.files.single.bytes == null) return;
      final bytes = result.files.single.bytes!;
      final name = result.files.single.name;

      if (!context.mounted) return;
      final provider = Provider.of<ProjectProvider>(context, listen: false);
      provider.startNewProject(
        title: name.split('.').first,
        imageBytes: bytes,
        widthCm: 25.0,
        heightCm: 25.0,
      );

      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const EditorScreen()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطأ في تحميل الملف: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ورشة الأركت الذكية'),
        actions: [
          IconButton(
            icon: const Icon(Icons.folder_shared),
            tooltip: 'المشاريع المحفوظة',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProjectsScreen()),
              );
            },
          ),
        ],
      ),
      body: Container(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Welcome Card
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    const Icon(Icons.carpenter, size: 64, color: Color(0xFF8D5B4C)),
                    const SizedBox(height: 12),
                    const Text(
                      'مرحباً بك في ورشة الأركت',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'جهز باترونات الحفر على الخشب بدقة عالية، اضبط المقاسات بالسنتيمتر، واطبع على شبكة A4 بكل سهولة.',
                      style: TextStyle(fontSize: 14, color: Colors.black54),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'البدء السريع',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  _ActionTile(
                    icon: Icons.image,
                    title: 'اختيار صورة',
                    subtitle: 'استيراد صورة من المعرض',
                    onTap: () => _pickImage(context),
                  ),
                  _ActionTile(
                    icon: Icons.file_present,
                    title: 'ملف خارجي',
                    subtitle: 'رفع مستند صورة',
                    onTap: () => _pickFile(context),
                  ),
                  _ActionTile(
                    icon: Icons.text_fields,
                    title: 'كتابة نص وزخرفة',
                    subtitle: 'إنشاء عبارات وإطارات',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const TextGeneratorScreen()),
                      );
                    },
                  ),
                  _ActionTile(
                    icon: Icons.collections_bookmark,
                    title: 'المشاريع المحفوظة',
                    subtitle: 'استعراض وعمل التعديلات',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ProjectsScreen()),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFD7CCC8)),
          boxShadow: [
            BoxShadow(
              color: Colors.brown.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: const Color(0xFF8D5B4C)),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 11, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
