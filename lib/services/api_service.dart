import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/dashboard_data.dart';

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000';

  // Get dashboard summary
  static Future<DashboardSummary> getSummary() async {
    final response = await http.get(Uri.parse('$baseUrl/api/summary'));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      return DashboardSummary.fromJson(data);
    } else {
      throw Exception('Failed to load dashboard summary');
    }
  }

  // Get monthly exchange requests
  static Future<List<MonthlyRequest>> getMonthlyRequests() async {
    final response = await http.get(Uri.parse('$baseUrl/api/monthly-trends'));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data.map((item) => MonthlyRequest.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load monthly requests');
    }
  }

  static Future<List<GenreBookCount>> getGenres() async {
    final response = await http.get(Uri.parse('$baseUrl/api/genres'));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data.map((item) => GenreBookCount.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load genre data');
    }
  }

  static Future<List<RequestStatusCount>> getRequestStatusCounts() async {
    final response = await http.get(Uri.parse('$baseUrl/api/requests'));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      final Map<String, int> counts = {
        'Pending': 0,
        'Accepted': 0,
        'Rejected': 0,
        'Completed': 0,
      };

      for (final item in data) {
        final status = item['status'].toString();

        if (counts.containsKey(status)) {
          counts[status] = counts[status]! + 1;
        }
      }

      return counts.entries
          .map(
            (entry) =>
                RequestStatusCount(status: entry.key, count: entry.value),
          )
          .toList();
    } else {
      throw Exception('Failed to load request status data');
    }
  }

  static Future<List<LocationRequestCount>> getLocations() async {
    final response = await http.get(Uri.parse('$baseUrl/api/locations'));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data.map((item) => LocationRequestCount.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load location data');
    }
  }

  static Future<List<BookRequestCount>> getBooks() async {
    final response = await http.get(Uri.parse('$baseUrl/api/books'));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data.map((item) => BookRequestCount.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load book data');
    }
  }

  static Future<List<UserRequestCount>> getActiveUsers() async {
    final response = await http.get(Uri.parse('$baseUrl/api/requests'));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      final Map<int, int> userCounts = {};

      for (final item in data) {
        final userId = (item['requester_id'] as num).toInt();

        userCounts[userId] = (userCounts[userId] ?? 0) + 1;
      }

      final result = userCounts.entries
          .map(
            (entry) =>
                UserRequestCount(userId: entry.key, requestCount: entry.value),
          )
          .toList();

      result.sort((a, b) => b.requestCount.compareTo(a.requestCount));

      return result;
    } else {
      throw Exception('Failed to load active user data');
    }
  }

  static Future<CompletionTimeData> getCompletionTime() async {
    final response = await http.get(Uri.parse('$baseUrl/api/requests'));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      final List<int> completionDays = [];

      for (final item in data) {
        if (item['status'] == 'Completed' &&
            item['completion_date'] != null &&
            item['request_date'] != null) {
          final requestDate = DateTime.parse(item['request_date']);

          final completionDate = DateTime.parse(item['completion_date']);

          final days = completionDate.difference(requestDate).inDays;

          completionDays.add(days);
        }
      }

      if (completionDays.isEmpty) {
        return CompletionTimeData(averageDays: 0, completedRequests: 0);
      }

      final totalDays = completionDays.fold<int>(0, (sum, days) => sum + days);

      final averageDays = totalDays / completionDays.length;

      return CompletionTimeData(
        averageDays: averageDays,
        completedRequests: completionDays.length,
      );
    } else {
      throw Exception('Failed to load completion time data');
    }
  }
}
