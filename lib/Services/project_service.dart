import 'api_service.dart';

class ProjectService {
  static Future<List<Map<String, dynamic>>> getProjects(int userId) async {
    try {
      final data = await ApiService.get('/project/$userId');
      return ApiService.unwrapList(data)
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } on ApiException catch (e) {
      final msg = e.message.toLowerCase();
      if (e.statusCode == 404 || msg.contains('empty')) return [];
      rethrow;
    }
  }
}

class NotificationService {
  static Future<List<Map<String, dynamic>>> getNotifications(int userId) async {
    try {
      final data = await ApiService.get('/notification/$userId');
      return ApiService.unwrapList(data)
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } on ApiException catch (e) {
      final msg = e.message.toLowerCase();
      if (e.statusCode == 404 || msg.contains('empty')) return [];
      rethrow;
    }
  }
}

class ProgressService {
  static Future<List<Map<String, dynamic>>> getProgress(int projectId) async {
    try {
      final data = await ApiService.get('/progress/$projectId');
      return ApiService.unwrapList(data)
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } on ApiException catch (e) {
      final msg = e.message.toLowerCase();
      if (e.statusCode == 404 || msg.contains('empty')) return [];
      rethrow;
    }
  }
}

class ScheduleService {
  static Future<List<Map<String, dynamic>>> getSchedule(int projectId) async {
    try {
      final data = await ApiService.get('/schedule/$projectId');
      return ApiService.unwrapList(data)
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } on ApiException catch (e) {
      final msg = e.message.toLowerCase();
      if (e.statusCode == 404 || msg.contains('empty')) return [];
      rethrow;
    }
  }
}
