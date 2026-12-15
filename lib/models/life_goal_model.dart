import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

/// Một phần (chủ đề / thư mục) tùy chỉnh trong Mục tiêu Cuộc đời,
/// giống cơ chế chia Phần của Ghi chú Vĩnh viễn (VD: "Sự nghiệp", "Tài chính", "Du lịch"...).
class LifeGoalSectionModel {
  static const String kAllTabId = '__all__';

  static String categoryTabId(LifeGoalCategory category) =>
      '__cat_${category.firestoreValue}__';

  static LifeGoalCategory? categoryFromTabId(String tabId) {
    for (final cat in LifeGoalCategory.values) {
      if (categoryTabId(cat) == tabId) return cat;
    }
    return null;
  }

  static List<String> get builtInTabIds => <String>[
        kAllTabId,
        for (final cat in LifeGoalCategory.values) categoryTabId(cat),
      ];

  const LifeGoalSectionModel({
    required this.id,
    required this.title,
    required this.colorHex,
    this.iconKey,
    this.sortOrder,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String colorHex;
  final String? iconKey;
  final int? sortOrder;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  LifeGoalSectionModel copyWith({
    String? title,
    String? colorHex,
    String? iconKey,
    int? sortOrder,
  }) {
    return LifeGoalSectionModel(
      id: id,
      title: title ?? this.title,
      colorHex: colorHex ?? this.colorHex,
      iconKey: iconKey ?? this.iconKey,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  /// Sắp xếp danh sách Phần Mục tiêu:
  /// - Ưu tiên thứ tự kéo thả `sortOrder` tăng dần (nhỏ hơn đứng trước).
  /// - Phần tạo sau (`createdAt` mới hơn) luôn xuất hiện ở đầu.
  static List<LifeGoalSectionModel> sortSections(
    List<LifeGoalSectionModel> items,
  ) {
    final sorted = List<LifeGoalSectionModel>.from(items);
    sorted.sort((a, b) {
      final ao = a.sortOrder;
      final bo = b.sortOrder;
      if (ao != null && bo != null && ao != bo) {
        return ao.compareTo(bo);
      }
      if (ao != null && bo == null) return -1;
      if (ao == null && bo != null) return 1;
      final ac = a.createdAt;
      final bc = b.createdAt;
      if (ac != null && bc != null) {
        final cmp = bc.compareTo(ac);
        if (cmp != 0) return cmp;
      } else if (ac != null) {
        return -1;
      } else if (bc != null) {
        return 1;
      }
      return a.id.compareTo(b.id);
    });
    return sorted;
  }

  /// Hợp nhất thứ tự toàn bộ thanh Phần Mục tiêu (gồm cả 4 phần mặc định
  /// Tất cả / Trong năm / 1–3 năm / Cả đời và các Phần tùy chỉnh):
  /// - Tôn trọng thứ tự người dùng đã giữ-kéo (`savedOrder`).
  /// - Phần tùy chỉnh mới tạo chưa có trong `savedOrder` luôn xuất hiện ở đầu.
  static List<String> resolveTabOrder({
    required List<LifeGoalSectionModel> customSections,
    List<String> savedOrder = const <String>[],
  }) {
    final sortedCustom = sortSections(customSections);
    final customIds = sortedCustom.map((s) => s.id).toList();
    final builtIns = builtInTabIds;
    final validIds = <String>{...builtIns, ...customIds};

    if (savedOrder.isEmpty) {
      return <String>[...builtIns, ...customIds];
    }

    final seen = <String>{};
    final existingOrdered = <String>[];
    for (final rawId in savedOrder) {
      final id = rawId.trim();
      if (id.isNotEmpty && validIds.contains(id) && seen.add(id)) {
        existingOrdered.add(id);
      }
    }

    final newlyAddedCustom = <String>[
      for (final id in customIds)
        if (!seen.contains(id)) id,
    ];
    final missingBuiltIns = <String>[
      for (final id in builtIns)
        if (!seen.contains(id)) id,
    ];
    return <String>[
      ...newlyAddedCustom,
      ...existingOrdered,
      ...missingBuiltIns,
    ];
  }

  factory LifeGoalSectionModel.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return LifeGoalSectionModel(
      id: doc.id,
      title: (data['title'] as String? ?? '').trim(),
      colorHex: data['color'] as String? ?? '#0284C7',
      iconKey: data['icon'] as String?,
      sortOrder: (data['sortOrder'] as num?)?.toInt(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}

/// Phân loại tầm thời gian cơ bản cho Mục tiêu Cuộc đời (đã bỏ mục "Trước tuổi").
enum LifeGoalCategory {
  year(
    'YEAR',
    'Mục tiêu trong năm',
    'Trong năm',
    Color(0xFF0284C7),
    Icons.calendar_month_rounded,
  ),
  shortTerm(
    'SHORT_TERM',
    'Trung hạn (1–3 năm)',
    '1–3 năm',
    Color(0xFF10B981),
    Icons.trending_up_rounded,
  ),
  lifetime(
    'LIFETIME',
    'Mục tiêu cả đời',
    'Cả đời',
    Color(0xFF8B5CF6),
    Icons.emoji_events_rounded,
  );

  const LifeGoalCategory(
    this.firestoreValue,
    this.label,
    this.shortLabel,
    this.color,
    this.icon,
  );

  final String firestoreValue;
  final String label;
  final String shortLabel;
  final Color color;
  final IconData icon;

  static LifeGoalCategory fromFirestore(String? raw) {
    for (final c in LifeGoalCategory.values) {
      if (c.firestoreValue == raw) return c;
    }
    return LifeGoalCategory.lifetime;
  }
}

/// Một bước / chặng nhỏ bên trong Mục tiêu Cuộc đời để theo dõi tiến độ cụ thể.
class LifeGoalStep {
  const LifeGoalStep({
    required this.id,
    required this.title,
    this.isDone = false,
  });

  final String id;
  final String title;
  final bool isDone;

  LifeGoalStep copyWith({String? title, bool? isDone}) => LifeGoalStep(
        id: id,
        title: title ?? this.title,
        isDone: isDone ?? this.isDone,
      );

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'title': title.trim(),
        'isDone': isDone,
      };

  factory LifeGoalStep.fromMap(Map<String, dynamic> map) {
    return LifeGoalStep(
      id: (map['id'] as String? ?? '').trim(),
      title: (map['title'] as String? ?? '').trim(),
      isDone: map['isDone'] as bool? ?? false,
    );
  }
}

/// Mục tiêu lớn / Mục tiêu Cuộc đời dưới `users/{uid}/life_goals/{id}`.
/// - Phân loại rõ: Mục tiêu năm, Trung hạn (1–3 năm), Cả đời + Phần tùy chỉnh do người dùng tự tạo.
/// - Có thể chia thành các chặng/bước thực hiện chi tiết & tự động tính tiến độ %.
/// - Hoàn thành 1 mục tiêu lớn cộng **+50 XP**.
class LifeGoalModel {
  const LifeGoalModel({
    required this.id,
    required this.title,
    this.note,
    this.targetMilestone,
    this.category = LifeGoalCategory.lifetime,
    this.sectionId,
    this.steps = const <LifeGoalStep>[],
    required this.isCompleted,
    this.isArchived = false,
    this.isStarred = false,
    this.completedAt,
    this.createdAt,
  });

  final String id;
  final String title;
  final String? note;
  final String? targetMilestone;
  final LifeGoalCategory category;
  final String? sectionId; // null = thuộc phần mặc định theo phân loại
  final List<LifeGoalStep> steps;
  final bool isCompleted;
  final bool isArchived;
  final bool isStarred;
  final DateTime? completedAt;
  final DateTime? createdAt;

  String get normalizedSectionId => (sectionId ?? '').trim();
  int get completedStepsCount => steps.where((s) => s.isDone).length;
  double get stepProgress => steps.isEmpty
      ? (isCompleted ? 1.0 : 0.0)
      : completedStepsCount / steps.length;

  LifeGoalModel copyWith({
    bool? isStarred,
    bool? isCompleted,
    bool? isArchived,
  }) {
    return LifeGoalModel(
      id: id,
      title: title,
      note: note,
      targetMilestone: targetMilestone,
      category: category,
      sectionId: sectionId,
      steps: steps,
      isCompleted: isCompleted ?? this.isCompleted,
      isArchived: isArchived ?? this.isArchived,
      isStarred: isStarred ?? this.isStarred,
      completedAt: completedAt,
      createdAt: createdAt,
    );
  }

  factory LifeGoalModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final completedTs = data['completedAt'];
    final createdTs = data['createdAt'];
    final rawSteps = data['steps'];
    final parsedSteps = <LifeGoalStep>[];
    if (rawSteps is List) {
      for (final s in rawSteps) {
        if (s is Map) {
          final step = LifeGoalStep.fromMap(Map<String, dynamic>.from(s));
          if (step.title.isNotEmpty) parsedSteps.add(step);
        }
      }
    }
    final rawSec = (data['sectionId'] as String? ?? '').trim();
    return LifeGoalModel(
      id: doc.id,
      title: (data['title'] as String? ?? '').trim(),
      note: (data['note'] as String?)?.trim(),
      targetMilestone: (data['targetMilestone'] as String?)?.trim(),
      category: LifeGoalCategory.fromFirestore(data['category'] as String?),
      sectionId: rawSec.isEmpty ? null : rawSec,
      steps: parsedSteps,
      isCompleted: data['isCompleted'] as bool? ?? false,
      isArchived: data['isArchived'] as bool? ?? false,
      isStarred: data['isStarred'] == true,
      completedAt: completedTs is Timestamp ? completedTs.toDate() : null,
      createdAt: createdTs is Timestamp ? createdTs.toDate() : null,
    );
  }
}
