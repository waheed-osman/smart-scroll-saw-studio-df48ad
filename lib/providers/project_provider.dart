import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/project_model.dart';
import '../services/image_processor.dart';
import '../services/storage_service.dart';
import '../services/pdf_generator.dart';

class ProjectProvider extends ChangeNotifier {
  List<ProjectModel> _projects = [];
  ProjectModel? _currentProject;
  Uint8List? _currentImageBytes;
  bool _isLoading = false;

  List<ProjectModel> get projects => _projects;
  ProjectModel? get currentProject => _currentProject;
  Uint8List? get currentImageBytes => _currentImageBytes;
  bool get isLoading => _isLoading;

  Future<void> loadProjects() async {
    _isLoading = true;
    notifyListeners();
    try {
      _projects = await StorageService.loadProjects();
    } catch (_) {
      _projects = [];
    }
    _isLoading = false;
    notifyListeners();
  }

  void startNewProject({
    required String title,
    required Uint8List imageBytes,
    required double widthCm,
    required double heightCm,
  }) {
    final id = const Uuid().v4();
    _currentImageBytes = imageBytes;
    final base64Image = 'data:image/png;base64,${base64Encode(imageBytes)}';

    _currentProject = ProjectModel(
      id: id,
      title: title,
      imagePath: base64Image,
      widthCm: widthCm,
      heightCm: heightCm,
      threshold: 0.5,
      strokeWidth: 2.0,
      invertColors: false,
      smoothEdges: true,
      bridges: [],
      updatedAt: DateTime.now(),
    );
    notifyListeners();
  }

  void openProject(ProjectModel project, Uint8List? imageBytes) {
    _currentProject = project;
    if (imageBytes != null) {
      _currentImageBytes = imageBytes;
    } else if (project.imagePath.startsWith('data:image')) {
      try {
        final commaIdx = project.imagePath.indexOf(',');
        if (commaIdx != -1) {
          _currentImageBytes = base64Decode(project.imagePath.substring(commaIdx + 1));
        }
      } catch (_) {
        _currentImageBytes = null;
      }
    }
    notifyListeners();
  }

  Future<void> updateImageProcessing({
    required double threshold,
    required double strokeWidth,
    required bool invert,
    required bool smooth,
    required Uint8List originalBytes,
  }) async {
    if (_currentProject == null) return;
    _isLoading = true;
    notifyListeners();

    try {
      final processedBytes = await ImageProcessor.processImageBytes(
        inputBytes: originalBytes,
        threshold: threshold,
        invert: invert,
        smooth: smooth,
      );

      _currentImageBytes = processedBytes;
      final base64Image = 'data:image/png;base64,${base64Encode(processedBytes)}';

      _currentProject = _currentProject!.copyWith(
        threshold: threshold,
        strokeWidth: strokeWidth,
        invertColors: invert,
        smoothEdges: smooth,
        imagePath: base64Image,
      );

      await StorageService.saveProject(_currentProject!);
    } catch (_) {}

    _isLoading = false;
    notifyListeners();
  }

  void updateDimensions(double widthCm, double heightCm) {
    if (_currentProject == null) return;
    _currentProject = _currentProject!.copyWith(
      widthCm: widthCm,
      heightCm: heightCm,
    );
    notifyListeners();
  }

  void updateTitle(String title) {
    if (_currentProject == null) return;
    _currentProject = _currentProject!.copyWith(title: title);
    notifyListeners();
  }

  void addBridge(BridgePoint point) {
    if (_currentProject == null) return;
    final updatedBridges = List<BridgePoint>.from(_currentProject!.bridges)..add(point);
    _currentProject = _currentProject!.copyWith(bridges: updatedBridges);
    saveCurrentProject();
    notifyListeners();
  }

  void removeLastBridge() {
    if (_currentProject == null || _currentProject!.bridges.isEmpty) return;
    final updatedBridges = List<BridgePoint>.from(_currentProject!.bridges)..removeLast();
    _currentProject = _currentProject!.copyWith(bridges: updatedBridges);
    saveCurrentProject();
    notifyListeners();
  }

  Future<void> saveCurrentProject() async {
    if (_currentProject == null) return;
    await StorageService.saveProject(_currentProject!);
    await loadProjects();
  }

  Future<void> deleteProject(String id) async {
    await StorageService.deleteProject(id);
    if (_currentProject?.id == id) {
      _currentProject = null;
      _currentImageBytes = null;
    }
    await loadProjects();
  }

  Future<Uint8List?> generatePdfBytes() async {
    if (_currentProject == null || _currentImageBytes == null) return null;
    return await PdfGenerator.generatePatternPdf(_currentProject!, _currentImageBytes!);
  }
}
