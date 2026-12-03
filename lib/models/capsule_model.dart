class CapsuleModel {
  final String id;
  final String title;
  final String message;
  final DateTime createdAt;
  final DateTime unlockDate;
  final String? imagePath;

  CapsuleModel({
    required this.id,
    required this.title,
    required this.message,
    required this.createdAt,
    required this.unlockDate,
    this.imagePath,
  });

  bool get isUnlocked {
    return !DateTime.now().isBefore(unlockDate);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'createdAt': createdAt.toIso8601String(),
      'unlockDate': unlockDate.toIso8601String(),
      'imagePath': imagePath,
    };
  }

  factory CapsuleModel.fromJson(Map<String, dynamic> json) {
    return CapsuleModel(
      id: json['id'],
      title: json['title'],
      message: json['message'],
      createdAt: DateTime.parse(json['createdAt']),
      unlockDate: DateTime.parse(json['unlockDate']),
      imagePath: json['imagePath'],
    );
  }
}
