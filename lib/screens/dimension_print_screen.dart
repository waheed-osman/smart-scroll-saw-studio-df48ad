import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:printing/printing.dart';
import '../providers/project_provider.dart';

class DimensionPrintScreen extends StatefulWidget {
  const DimensionPrintScreen({super.key});

  @override
  State<DimensionPrintScreen> createState() => _DimensionPrintScreenState();
}

class _DimensionPrintScreenState extends State<DimensionPrintScreen> {
  late TextEditingController _widthController;
  late TextEditingController _heightController;
  late TextEditingController _titleController;
  bool _isGeneratingPdf = false;

  @override
  void initState() {
    super.initState();
    final project = Provider.of<ProjectProvider>(context, listen: false).currentProject!;
    _widthController = TextEditingController(text: project.widthCm.toStringAsFixed(1));
    _heightController = TextEditingController(text: project.heightCm.toStringAsFixed(1));
    _titleController = TextEditingController(text: project.title);
  }

  void _saveDimensions() {
    final w = double.tryParse(_widthController.text) ?? 20.0;
    final h = double.tryParse(_heightController.text) ?? 20.0;
    final provider = Provider.of<ProjectProvider>(context, listen: false);
    provider.updateDimensions(w, h);
    provider.updateTitle(_titleController.text);
    provider.saveCurrentProject();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم حفظ الأبعاد والمقاس بنجاح')),
    );
  }

  Future<void> _printOrExport() async {
    setState(() => _isGeneratingPdf = true);
    try {
      final provider = Provider.of<ProjectProvider>(context, listen: false);
      _saveDimensions();
      Uint8List? pdfBytes = await provider.generatePdfBytes();

      if (pdfBytes == null) return;
      await Printing.layoutPdf(
        onLayout: (_) async => pdfBytes,
        name: '${_titleController.text}_pattern.pdf',
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطأ في تصدير PDF: $e')),
      );
    } finally {
      if (mounted) setState(() => _isGeneratingPdf = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final project = Provider.of<ProjectProvider>(context).currentProject!;
    
    // A4 dimensions calculation
    const double a4W = 19.0;
    const double a4H = 27.0;
    int cols = (project.widthCm / a4W).ceil();
    int rows = (project.heightCm / a4H).ceil();
    if (cols < 1) cols = 1;
    if (rows < 1) rows = 1;

    return Scaffold(
      appBar: AppBar(title: const Text('ضبط المقاسات وتقسيم A4')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'عنوان المشروع',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _widthController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'العرض (سم)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    controller: _heightController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'الارتفاع (سم)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _saveDimensions,
              child: const Text('تحديث الأبعاد وحفظ'),
            ),
            const SizedBox(height: 24),
            Card(
              color: Colors.amber[50],
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('معاينة شبكة تقسيم A4 للطباعة الحقيقية (1:1)',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    Text('• العرض الكلي: ${project.widthCm.toStringAsFixed(1)} سم'),
                    Text('• الارتفاع الكلي: ${project.heightCm.toStringAsFixed(1)} سم'),
                    Text('• عدد أوراق A4 المطلوبة: ${cols * rows} صفحة (${cols} أعمدة × ${rows} صفوف)'),
                    const SizedBox(height: 12),
                    Container(
                      height: 160,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.brown),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: cols > 0 ? cols : 1,
                        ),
                        itemCount: cols * rows,
                        itemBuilder: (ctx, index) {
                          return Container(
                            margin: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.brown.withValues(alpha: 0.1),
                              border: Border.all(color: Colors.brown, width: 1.5),
                            ),
                            child: Center(
                              child: Text(
                                'A4\n#${index + 1}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            _isGeneratingPdf
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton.icon(
                    onPressed: _printOrExport,
                    icon: const Icon(Icons.print),
                    label: const Text('طباعة وتصدير PDF متعدد الصفحات'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: const Color(0xFF4A2E1B),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
