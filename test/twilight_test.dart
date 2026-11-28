import 'package:flutter_test/flutter_test.dart';
import 'package:smart_scroll_saw_studio/models/project_model.dart';

void main() {
  test('ProjectModel JSON serialization test', () {
    final now = DateTime.now();
    final project = ProjectModel(
      id: '123',
      title: 'اختبار مشروع الأركت',
      imagePath: '',
      widthCm: 20.0,
      heightCm: 30.0,
      threshold: 0.5,
      strokeWidth: 2.0,
      invertColors: false,
      smoothEdges: true,
      bridges: [BridgePoint(x: 0.5, y: 0.5)],
      updatedAt: now,
    );

    final json = project.toJson();
    final decoded = ProjectModel.fromJson(json);

    expect(decoded.id, '123');
    expect(decoded.title, 'اختبار مشروع الأركت');
    expect(decoded.widthCm, 20.0);
    expect(decoded.bridges.length, 1);
    expect(decoded.bridges[0].x, 0.5);
  });
}
