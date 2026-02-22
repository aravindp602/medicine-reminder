import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:medicine_reminder/models/medicine_model.dart';
import 'package:medicine_reminder/services/notification_service.dart';

class MedicineProvider extends ChangeNotifier {
  Box<Medicine> _medicineBox = Hive.box<Medicine>('medicines');

  // Get list sorted by time
  List<Medicine> get dailyMedicines {
    List<Medicine> meds = _medicineBox.values.toList();
    meds.sort((a, b) {
      if (a.hour != b.hour) return a.hour.compareTo(b.hour);
      return a.minute.compareTo(b.minute);
    });
    return meds;
  }

  // Add Medicine
  Future<void> addMedicine(String name, int hour, int minute, String type) async {
    int id = DateTime.now().millisecondsSinceEpoch.remainder(100000);
    
    final newMed = Medicine(
      name: name,
      dosage: 1,
      type: type,
      notificationId: id,
      hour: hour,
      minute: minute,
      dateHistory: [],
    );

    await _medicineBox.add(newMed);
    
    // Schedule DAILY Alarm
    await NotificationService().scheduleDailyNotification(
      id: id,
      title: "Time for $name",
      body: "Take your medicine now",
      hour: hour,
      minute: minute,
    );

    notifyListeners();
  }

  // Mark as Taken/Untaken
  Future<void> toggleStatus(Medicine medicine) async {
    final today = DateTime.now().toString().split(' ')[0]; // "2023-10-27"
    
    if (medicine.dateHistory.contains(today)) {
      medicine.dateHistory.remove(today); // Undo
    } else {
      medicine.dateHistory.add(today); // Mark as taken
    }
    
    await medicine.save();
    notifyListeners();
  }

  // Delete
  Future<void> deleteMedicine(Medicine medicine) async {
    await NotificationService().cancelNotification(medicine.notificationId);
    await medicine.delete();
    notifyListeners();
  }
}