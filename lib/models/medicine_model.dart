import 'package:hive/hive.dart';

part 'medicine_model.g.dart';

@HiveType(typeId: 0)
class Medicine extends HiveObject {
  @HiveField(0)
  final String name; // Name of pill

  @HiveField(1)
  final int dosage; // e.g., 1 (pill)

  @HiveField(2)
  final String type; // Tablet, Syrup, Injection

  @HiveField(3)
  final int notificationId; // Unique ID for alarm

  @HiveField(4)
  final int hour; // 24hr format

  @HiveField(5)
  final int minute;

  @HiveField(6)
  List<String> dateHistory; // Stores dates like ["2023-10-27", "2023-10-28"]

  Medicine({
    required this.name,
    required this.dosage,
    required this.type,
    required this.notificationId,
    required this.hour,
    required this.minute,
    required this.dateHistory,
  });

  // Helper to check if taken TODAY
  bool get isTakenToday {
    final today = DateTime.now().toString().split(' ')[0]; // "2023-10-27"
    return dateHistory.contains(today);
  }
}