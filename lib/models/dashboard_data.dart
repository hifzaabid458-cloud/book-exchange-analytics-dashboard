class DashboardSummary {
  final int totalUsers;
  final int totalBooks;
  final int totalRequests;
  final int completedExchanges;
  final double completionRate;
  final double averageCompletionTimeDays;

  DashboardSummary({
    required this.totalUsers,
    required this.totalBooks,
    required this.totalRequests,
    required this.completedExchanges,
    required this.completionRate,
    required this.averageCompletionTimeDays,
  });

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    return DashboardSummary(
      totalUsers: json['total_users'],
      totalBooks: json['total_books'],
      totalRequests: json['total_requests'],
      completedExchanges: json['completed_exchanges'],
      completionRate: (json['completion_rate'] as num).toDouble(),
      averageCompletionTimeDays: (json['average_completion_time_days'] as num)
          .toDouble(),
    );
  }
}

class MonthlyRequest {
  final String month;
  final int requestCount;

  MonthlyRequest({required this.month, required this.requestCount});

  factory MonthlyRequest.fromJson(Map<String, dynamic> json) {
    return MonthlyRequest(
      month: json['month'].toString(),
      requestCount: (json['request_count'] as num).toInt(),
    );
  }
}

class GenreBookCount {
  final String genre;
  final int bookCount;

  GenreBookCount({required this.genre, required this.bookCount});

  factory GenreBookCount.fromJson(Map<String, dynamic> json) {
    return GenreBookCount(
      genre: json['genre'].toString(),
      bookCount: (json['book_count'] as num).toInt(),
    );
  }
}

class RequestStatusCount {
  final String status;
  final int count;

  RequestStatusCount({required this.status, required this.count});
}

class LocationRequestCount {
  final String location;
  final int requestCount;

  LocationRequestCount({required this.location, required this.requestCount});

  factory LocationRequestCount.fromJson(Map<String, dynamic> json) {
    return LocationRequestCount(
      location: json['location'].toString(),
      requestCount: (json['request_count'] as num).toInt(),
    );
  }
}

class BookRequestCount {
  final int bookId;
  final String title;
  final String genre;
  final String condition;
  final String status;
  final int requestCount;

  BookRequestCount({
    required this.bookId,
    required this.title,
    required this.genre,
    required this.condition,
    required this.status,
    required this.requestCount,
  });

  factory BookRequestCount.fromJson(Map<String, dynamic> json) {
    return BookRequestCount(
      bookId: (json['book_id'] as num).toInt(),
      title: json['title'].toString(),
      genre: json['genre'].toString(),
      condition: json['condition'].toString(),
      status: json['status'].toString(),
      requestCount: (json['request_count'] as num).toInt(),
    );
  }
}

class UserRequestCount {
  final int userId;
  final int requestCount;

  UserRequestCount({required this.userId, required this.requestCount});
}

class CompletionTimeData {
  final double averageDays;
  final int completedRequests;

  CompletionTimeData({
    required this.averageDays,
    required this.completedRequests,
  });
}
