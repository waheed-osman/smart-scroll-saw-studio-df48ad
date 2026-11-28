import 'dart:convert';

class BridgePoint {
  final double x; // 0.0 to 1.0 relative
  final double y; // 0.0 to 1.0 relative

  BridgePoint({required this.x, required this.y});

  Map<String, dynamic> toJson() => {'x': x, 'y': y};

  factory BridgePoint.fromJson(Map<String, dynamic> json) {
    return BridgePoint(
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
    );
  }
}

class ProjectModel {
  final String id;
  final String title;
  final String imagePath; // Local file path or base64 data url
  final double widthCm;
  final double heightCm;
  final double threshold;
  final double strokeWidth;
  final bool invertColors;
  final bool smoothEdges;
  final List<BridgePoint> bridges;
  final DateTime updatedAt;

  ProjectModel({
    required this.id,
    required this.title,
    required this.imagePath,
    required this.widthCm,
    required this.heightCm,
    required this.threshold,
    required this.strokeWidth,
    required this.invertColors,
    required this.smoothEdges,
    required this.bridges,
    required this.updatedAt,
  });

  ProjectModel copyWith({
    String? title,
    String? imagePath,
    double? widthCm,
    double? heightCm,
    double? threshold,
    double? strokeWidth,
    bool? invertColors,
    bool? smoothEdges,
    List<BridgePoint>? bridges,
    DateTime? updatedAt,
  }) {
    return ProjectModel(
      id: id,
      title: title ?? this.title,
      imagePath: imagePath ?? this.imagePath,
      widthCm: widthCm ?? this.widthCm,
      heightCm: heightCm ?? this.heightCm,
      threshold: threshold ?? this.threshold,
      strokeWidth: strokeWidth ?? this.strokeWidth,
      invertColors: invertColors ?? this.invertColors,
      smoothEdges: smoothEdges ?? this.smoothEdges,
      bridges: bridges ?? this.bridges,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'imagePath': imagePath,
      'widthCm': widthCm,
      'heightCm': heightCm,
      'threshold': threshold,
      'strokeWidth': strokeWidth,
      'invertColors': invertColors,
      'smoothEdges': smoothEdges,
      'bridges': bridges.map((b) => b.toJson()).toList(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory ProjectModel.fromJson(Map<String, dynamic> json) {
    return ProjectModel(
      id: json['id'] as String,
      title: json['title'] as String,
      imagePath: json['imagePath'] as String,
      widthCm: (json['widthCm'] as num).toDouble(),
      heightCm: (json['heightCm'] as num).toDouble(),
      threshold: (json['threshold'] as num).toDouble(),
      strokeWidth: (json['strokeWidth'] as num).toDouble(),
      invertColors: json['invertColors'] as bool,
      smoothEdges: json['smoothEdges'] as bool,
      bridges: (json['bridges'] as List<dynamic>?)
              ?.map((b) => BridgePoint.fromJson(b as Map<String, dynamic>))
              .toList() ??
          [],
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  String encode() => jsonEncode(toJson());

  factory ProjectModel.decode(String source) =>
      ProjectModel.fromJson(jsonDecode(source) as Map<String, dynamic>);
}
