import 'package:shared_preferences/shared_preferences.dart';
import '../models/project_model.dart';

class StorageService {
  static const String _projectsKey = 'smart_scroll_saw_projects_v1';

  static Future<List<ProjectModel>> loadProjects() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? jsonList = prefs.getStringList(_projectsKey);
    if (jsonList == null) return [];
    return jsonList
        .map((str) => ProjectModel.decode(str))
        .toList();
  }

  static Future<void> saveProjects(List<ProjectModel> projects) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> jsonList = projects.map((p) => p.encode()).toList();
    await prefs.setStringList(_projectsKey, jsonList);
  }

  static Future<void> saveProject(ProjectModel project) async {
    final projects = await loadProjects();
    final index = projects.indexWhere((p) => p.id == project.id);
    if (index >= 0) {
      projects[index] = project;
    } else {
      projects.insert(0, project);
    }
    await saveProjects(projects);
  }

  static Future<void> deleteProject(String id) async {
    final projects = await loadProjects();
    projects.removeWhere((p) => p.id == id);
    await saveProjects(projects);
  }
}
