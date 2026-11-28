import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/project_model.dart';
import '../providers/project_provider.dart';
import 'dimension_print_screen.dart';

class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  double _threshold = 0.5;
  double _strokeWidth = 2.0;
  bool _invert = false;
  bool _smooth = true;
  bool _isBridgeMode = false;

  @override
  void initState() {
    super.initState();
    final project = Provider.of<ProjectProvider>(context, listen: false).currentProject;
    if (project != null) {
      _threshold = project.threshold;
      _strokeWidth = project.strokeWidth;
      _invert = project.invertColors;
      _smooth = project.smoothEdges;
    }
  }

  Future<void> _applyChanges() async {
    // We would need original image bytes. For safe fallback we use current if needed.
    // In this robust implementation, we trigger the provider processor.
    final provider = Provider.of<ProjectProvider>(context, listen: false);
    if (provider.currentImageBytes == null) return;

    await provider.updateImageProcessing(
      threshold: _threshold,
      strokeWidth: _strokeWidth,
      invert: _invert,
      smooth: _smooth,
      originalBytes: provider.currentImageBytes!,
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProjectProvider>(context);
    final project = provider.currentProject;
    final bytes = provider.currentImageBytes;

    if (project == null || bytes == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('المحرر')),
        body: const Center(child: Text('لا يوجد مشروع نشط')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(project.title),
        actions: [
          IconButton(
            icon: Icon(_isBridgeMode ? Icons.edit : Icons.carpenter),
            tooltip: _isBridgeMode ? 'إلغاء وضع الجسور' : 'إضافة جسور الربط',
            onPressed: () {
              setState(() => _isBridgeMode = !_isBridgeMode);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(_isBridgeMode
                      ? 'تم تفعيل وضع جسور الربط: انقر على الصورة لإضافة جسر'
                      : 'تم إيقاف وضع جسور الربط'),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.arrow_forward),
            tooltip: 'ضبط المقاسات والطباعة',
            onPressed: () async {
              await provider.saveCurrentProject();
              if (!context.mounted) return;
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DimensionPrintScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          if (_isBridgeMode)
            Container(
              color: Colors.amber[100],
              padding: const EdgeInsets.all(8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('انقر على التصميم لوضع جسر ربط لمنع سقوط الأجزاء'),
                  const SizedBox(width: 10),
                  TextButton.icon(
                    onPressed: () => provider.removeLastBridge(),
                    icon: const Icon(Icons.undo, size: 16),
                    label: const Text('حذف آخر جسر'),
                  ),
                ],
              ),
            ),
          Expanded(
            child: Center(
              child: provider.isLoading
                  ? const CircularProgressIndicator()
                  : GestureDetector(
                      onTapUp: (details) {
                        if (!_isBridgeMode) return;
                        final RenderBox box = context.findRenderObject() as RenderBox;
                        final localOffset = box.globalToLocal(details.globalPosition);
                        // Approximate normalized position
                        provider.addBridge(BridgePoint(
                          x: localOffset.dx / box.size.width,
                          y: localOffset.dy / box.size.height,
                        ));
                      },
                      child: InteractiveViewer(
                        maxScale: 5.0,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Image.memory(bytes),
                            // Render bridge points
                            ...project.bridges.map((b) {
                              return Positioned(
                                left: b.x * 300, // visual indicator approx
                                top: b.y * 300,
                                child: Container(
                                  width: 12,
                                  height: 12,
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('أدوات التباين والحواف', style: TextStyle(fontWeight: FontWeight.bold)),
                Row(
                  children: [
                    const Text('العتبة (Threshold):'),
                    Expanded(
                      child: Slider(
                        value: _threshold,
                        min: 0.1,
                        max: 0.9,
                        divisions: 8,
                        onChanged: (val) {
                          setState(() => _threshold = val);
                        },
                        onChangeEnd: (_) => _applyChanges(),
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    FilterChip(
                      label: const Text('عكس الألوان'),
                      selected: _invert,
                      onSelected: (val) {
                        setState(() => _invert = val);
                        _applyChanges();
                      },
                    ),
                    FilterChip(
                      label: const Text('تنعيم الحواف'),
                      selected: _smooth,
                      onSelected: (val) {
                        setState(() => _smooth = val);
                        _applyChanges();
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
