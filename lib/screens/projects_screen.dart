import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/project_provider.dart';
import 'editor_screen.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
        Provider.of<ProjectProvider>(context, listen: false).loadProjects());
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProjectProvider>(context);
    final projects = provider.projects;

    return Scaffold(
      appBar: AppBar(title: const Text('معرض المشاريع المحفوظة')),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : projects.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.folder_open, size: 64, color: Colors.grey),
                      const SizedBox(height: 16),
                      const Text(
                        'لا توجد مشاريع محفوظة حتى الآن',
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                      const SizedBox(height: 8),
                      const Text('ابدأ بإنشاء باترون جديد أو استيراد صورة.'),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: projects.length,
                  itemBuilder: (ctx, index) {
                    final project = projects[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: const Icon(Icons.carpenter, color: Color(0xFF8D5B4C), size: 40),
                        title: Text(project.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(
                            'الأبعاد: ${project.widthCm.toStringAsFixed(1)} × ${project.heightCm.toStringAsFixed(1)} سم'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () async {
                            await provider.deleteProject(project.id);
                          },
                        ),
                        onTap: () {
                          provider.openProject(project, null);
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const EditorScreen()),
                          );
                        },
                      ),
                    );
                  },
                ),
    );
  }
}
