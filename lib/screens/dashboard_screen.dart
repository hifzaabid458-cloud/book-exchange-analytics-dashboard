import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../models/dashboard_data.dart';
import '../services/api_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<DashboardSummary> summary;
  late Future<List<MonthlyRequest>> monthlyRequests;
  late Future<List<GenreBookCount>> genreBooks;
  late Future<List<RequestStatusCount>> requestStatusCounts;
  late Future<List<LocationRequestCount>> locationRequests;
  late Future<List<BookRequestCount>> books;
  late Future<List<UserRequestCount>> activeUsers;
  late Future<CompletionTimeData> completionTime;

  @override
  void initState() {
    super.initState();

    summary = ApiService.getSummary();
    monthlyRequests = ApiService.getMonthlyRequests();
    genreBooks = ApiService.getGenres();
    requestStatusCounts = ApiService.getRequestStatusCounts();
    locationRequests = ApiService.getLocations();
    books = ApiService.getBooks();
    activeUsers = ApiService.getActiveUsers();
    completionTime = ApiService.getCompletionTime();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,

        leading: const Padding(
          padding: EdgeInsets.all(10),
          child: CircleAvatar(child: Icon(Icons.menu_book)),
        ),

        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Book Exchange',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              'Analytics Dashboard',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),

        actions: [
          IconButton(
            tooltip: 'Refresh Dashboard',
            onPressed: () {
              setState(() {
                summary = ApiService.getSummary();
                monthlyRequests = ApiService.getMonthlyRequests();
                genreBooks = ApiService.getGenres();
                requestStatusCounts = ApiService.getRequestStatusCounts();
                locationRequests = ApiService.getLocations();
                books = ApiService.getBooks();
                activeUsers = ApiService.getActiveUsers();
                completionTime = ApiService.getCompletionTime();
              });
            },
            icon: const Icon(Icons.refresh),
          ),

          const SizedBox(width: 8),
        ],
      ),

      body: FutureBuilder<DashboardSummary>(
        future: summary,

        builder: (context, snapshot) {
          // Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // Error
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Failed to load dashboard data:\n\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          // No data
          if (!snapshot.hasData) {
            return const Center(child: Text('No dashboard data available.'));
          }

          final data = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                // ------------------------------------------------
                // HEADER
                // ------------------------------------------------
                const Text(
                  'Overview',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Real-time analytics from the Book Exchange API',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),

                const SizedBox(height: 24),

                // ------------------------------------------------
                // DASHBOARD INTRO
                // ------------------------------------------------
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  margin: const EdgeInsets.only(bottom: 24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome to Book Exchange Analytics',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        'Monitor exchange activity, popular genres, '
                        'user engagement, and platform performance '
                        'through interactive analytics.',
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.grey.shade600,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),

                // ------------------------------------------------
                // KPI CARDS
                // ------------------------------------------------
                LayoutBuilder(
                  builder: (context, constraints) {
                    int columns = 1;

                    if (constraints.maxWidth >= 1100) {
                      columns = 4;
                    } else if (constraints.maxWidth >= 700) {
                      columns = 2;
                    }

                    return GridView.count(
                      crossAxisCount: columns,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 2.4,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),

                      children: [
                        _buildCard(
                          'Total Users',
                          data.totalUsers.toString(),
                          Icons.people,
                        ),

                        _buildCard(
                          'Total Books',
                          data.totalBooks.toString(),
                          Icons.menu_book,
                        ),

                        _buildCard(
                          'Exchange Requests',
                          data.totalRequests.toString(),
                          Icons.swap_horiz,
                        ),

                        _buildCard(
                          'Completion Rate',
                          '${data.completionRate.toStringAsFixed(2)}%',
                          Icons.check_circle,
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 24),

                // ------------------------------------------------
                // MONTHLY REQUESTS CHART
                // ------------------------------------------------
                FutureBuilder<List<MonthlyRequest>>(
                  future: monthlyRequests,

                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Card(
                        child: SizedBox(
                          height: 380,
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      );
                    }

                    if (snapshot.hasError) {
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Text(
                            'Failed to load monthly requests:\n${snapshot.error}',
                          ),
                        ),
                      );
                    }

                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Card(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Text('No monthly request data available.'),
                        ),
                      );
                    }

                    final monthlyData = snapshot.data!;

                    return Card(
                      elevation: 0,
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: Colors.grey.shade200),
                      ),

                      child: Padding(
                        padding: const EdgeInsets.all(24),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            const Text(
                              'Monthly Exchange Requests',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 6),

                            const Text(
                              'Exchange request activity over time',
                              style: TextStyle(color: Colors.grey),
                            ),

                            const SizedBox(height: 24),

                            SizedBox(
                              height: 320,

                              child: LineChart(
                                LineChartData(
                                  minY: 0,

                                  gridData: const FlGridData(show: true),

                                  borderData: FlBorderData(show: true),

                                  titlesData: FlTitlesData(
                                    topTitles: const AxisTitles(
                                      sideTitles: SideTitles(showTitles: false),
                                    ),

                                    rightTitles: const AxisTitles(
                                      sideTitles: SideTitles(showTitles: false),
                                    ),

                                    leftTitles: const AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,
                                        reservedSize: 45,
                                      ),
                                    ),

                                    bottomTitles: AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,
                                        interval: 3,

                                        getTitlesWidget: (value, meta) {
                                          final index = value.toInt();

                                          if (index < 0 ||
                                              index >= monthlyData.length) {
                                            return const SizedBox();
                                          }

                                          return Padding(
                                            padding: const EdgeInsets.only(
                                              top: 8,
                                            ),
                                            child: Text(
                                              monthlyData[index].month,
                                              style: const TextStyle(
                                                fontSize: 10,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),

                                  lineBarsData: [
                                    LineChartBarData(
                                      isCurved: true,

                                      spots: List.generate(monthlyData.length, (
                                        index,
                                      ) {
                                        return FlSpot(
                                          index.toDouble(),
                                          monthlyData[index].requestCount
                                              .toDouble(),
                                        );
                                      }),

                                      dotData: const FlDotData(show: true),

                                      barWidth: 3,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 24),

                // ------------------------------------------------
                // BOOKS BY GENRE
                // ------------------------------------------------
                FutureBuilder<List<GenreBookCount>>(
                  future: genreBooks,

                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Card(
                        child: SizedBox(
                          height: 420,
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      );
                    }

                    if (snapshot.hasError) {
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Text(
                            'Failed to load genre data:\n${snapshot.error}',
                          ),
                        ),
                      );
                    }

                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Card(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Text('No genre data available.'),
                        ),
                      );
                    }

                    final genreData = snapshot.data!;

                    return Card(
                      elevation: 0,
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: Colors.grey.shade200),
                      ),

                      child: Padding(
                        padding: const EdgeInsets.all(24),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            const Text(
                              'Books by Genre',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 6),

                            const Text(
                              'Number of books listed in each genre',
                              style: TextStyle(color: Colors.grey),
                            ),

                            const SizedBox(height: 24),

                            SizedBox(
                              height: 380,

                              child: BarChart(
                                BarChartData(
                                  maxY:
                                      genreData
                                          .map((item) => item.bookCount)
                                          .reduce((a, b) => a > b ? a : b)
                                          .toDouble() +
                                      50,

                                  gridData: const FlGridData(show: true),

                                  borderData: FlBorderData(show: true),

                                  titlesData: FlTitlesData(
                                    topTitles: const AxisTitles(
                                      sideTitles: SideTitles(showTitles: false),
                                    ),

                                    rightTitles: const AxisTitles(
                                      sideTitles: SideTitles(showTitles: false),
                                    ),

                                    leftTitles: const AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,
                                        reservedSize: 45,
                                      ),
                                    ),

                                    bottomTitles: AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,

                                        getTitlesWidget: (value, meta) {
                                          final index = value.toInt();

                                          if (index < 0 ||
                                              index >= genreData.length) {
                                            return const SizedBox();
                                          }

                                          return Padding(
                                            padding: const EdgeInsets.only(
                                              top: 8,
                                            ),

                                            child: RotatedBox(
                                              quarterTurns: 1,
                                              child: Text(
                                                genreData[index].genre,
                                                style: const TextStyle(
                                                  fontSize: 10,
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),

                                  barGroups: List.generate(genreData.length, (
                                    index,
                                  ) {
                                    return BarChartGroupData(
                                      x: index,

                                      barRods: [
                                        BarChartRodData(
                                          toY: genreData[index].bookCount
                                              .toDouble(),

                                          width: 25,

                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                      ],
                                    );
                                  }),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 24),

                // ------------------------------------------------
                // REQUEST STATUS DISTRIBUTION
                // ------------------------------------------------
                FutureBuilder<List<RequestStatusCount>>(
                  future: requestStatusCounts,

                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Card(
                        child: SizedBox(
                          height: 420,
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      );
                    }

                    if (snapshot.hasError) {
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Text(
                            'Failed to load request status data:\n${snapshot.error}',
                          ),
                        ),
                      );
                    }

                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Card(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Text('No request status data available.'),
                        ),
                      );
                    }

                    final statusData = snapshot.data!;

                    final total = statusData.fold<int>(
                      0,
                      (sum, item) => sum + item.count,
                    );

                    return Card(
                      elevation: 0,
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: Colors.grey.shade200),
                      ),

                      child: Padding(
                        padding: const EdgeInsets.all(24),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            const Text(
                              'Exchange Requests by Status',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 6),

                            const Text(
                              'Distribution of request outcomes',
                              style: TextStyle(color: Colors.grey),
                            ),

                            const SizedBox(height: 24),

                            SizedBox(
                              height: 320,

                              child: Row(
                                children: [
                                  Expanded(
                                    child: PieChart(
                                      PieChartData(
                                        centerSpaceRadius: 70,

                                        sectionsSpace: 3,

                                        sections: List.generate(
                                          statusData.length,
                                          (index) {
                                            final item = statusData[index];

                                            final percentage =
                                                (item.count / total) * 100;

                                            return PieChartSectionData(
                                              value: item.count.toDouble(),

                                              title:
                                                  '${percentage.toStringAsFixed(1)}%',

                                              radius: 90,

                                              titleStyle: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(width: 20),

                                  Expanded(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,

                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,

                                      children: List.generate(
                                        statusData.length,
                                        (index) {
                                          final item = statusData[index];

                                          return Padding(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 7,
                                            ),

                                            child: Row(
                                              children: [
                                                Container(
                                                  width: 14,
                                                  height: 14,
                                                  decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    color:
                                                        Colors.primaries[index %
                                                            Colors
                                                                .primaries
                                                                .length],
                                                  ),
                                                ),

                                                const SizedBox(width: 10),

                                                Expanded(
                                                  child: Text(
                                                    item.status,
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                ),

                                                Text(
                                                  item.count.toString(),
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 24),

                // ------------------------------------------------
                // REQUESTS BY LOCATION
                // ------------------------------------------------
                FutureBuilder<List<LocationRequestCount>>(
                  future: locationRequests,

                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Card(
                        child: SizedBox(
                          height: 420,
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      );
                    }

                    if (snapshot.hasError) {
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Text(
                            'Failed to load location data:\n${snapshot.error}',
                          ),
                        ),
                      );
                    }

                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Card(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Text('No location data available.'),
                        ),
                      );
                    }

                    final locationData = snapshot.data!;

                    final maxValue = locationData
                        .map((item) => item.requestCount)
                        .reduce((a, b) => a > b ? a : b)
                        .toDouble();

                    return Card(
                      elevation: 0,
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: Colors.grey.shade200),
                      ),

                      child: Padding(
                        padding: const EdgeInsets.all(24),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            const Text(
                              'Requests by Location',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 6),

                            const Text(
                              'Exchange request activity by city',
                              style: TextStyle(color: Colors.grey),
                            ),

                            const SizedBox(height: 24),

                            SizedBox(
                              height: 400,

                              child: BarChart(
                                BarChartData(
                                  maxY: maxValue + 50,

                                  gridData: const FlGridData(show: true),

                                  borderData: FlBorderData(show: true),

                                  titlesData: FlTitlesData(
                                    topTitles: const AxisTitles(
                                      sideTitles: SideTitles(showTitles: false),
                                    ),

                                    rightTitles: const AxisTitles(
                                      sideTitles: SideTitles(showTitles: false),
                                    ),

                                    leftTitles: const AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,
                                        reservedSize: 45,
                                      ),
                                    ),

                                    bottomTitles: AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,

                                        getTitlesWidget: (value, meta) {
                                          final index = value.toInt();

                                          if (index < 0 ||
                                              index >= locationData.length) {
                                            return const SizedBox();
                                          }

                                          return Padding(
                                            padding: const EdgeInsets.only(
                                              top: 8,
                                            ),

                                            child: RotatedBox(
                                              quarterTurns: 1,

                                              child: Text(
                                                locationData[index].location,
                                                style: const TextStyle(
                                                  fontSize: 10,
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),

                                  barGroups: List.generate(
                                    locationData.length,
                                    (index) {
                                      return BarChartGroupData(
                                        x: index,

                                        barRods: [
                                          BarChartRodData(
                                            toY: locationData[index]
                                                .requestCount
                                                .toDouble(),

                                            width: 25,

                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 24),

                // ------------------------------------------------
                // TOP REQUESTED BOOKS
                // ------------------------------------------------
                FutureBuilder<List<BookRequestCount>>(
                  future: books,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Card(
                        child: SizedBox(
                          height: 450,
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      );
                    }

                    if (snapshot.hasError) {
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Text(
                            'Failed to load book data:\n${snapshot.error}',
                          ),
                        ),
                      );
                    }

                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Card(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Text('No book data available.'),
                        ),
                      );
                    }

                    final topBooks = [
                      ...snapshot.data!,
                    ]..sort((a, b) => b.requestCount.compareTo(a.requestCount));

                    final top10 = topBooks.take(10).toList();

                    final maxValue = top10
                        .map((book) => book.requestCount)
                        .reduce((a, b) => a > b ? a : b)
                        .toDouble();

                    return Card(
                      elevation: 0,
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: Colors.grey.shade200),
                      ),

                      child: Padding(
                        padding: const EdgeInsets.all(24),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Top 10 Requested Books',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 6),

                            const Text(
                              'Books with the highest number of exchange requests',
                              style: TextStyle(color: Colors.grey),
                            ),

                            const SizedBox(height: 24),

                            SizedBox(
                              height: 450,
                              child: BarChart(
                                BarChartData(
                                  maxY: maxValue + 2,

                                  alignment: BarChartAlignment.spaceAround,

                                  gridData: const FlGridData(show: true),

                                  borderData: FlBorderData(show: true),

                                  titlesData: FlTitlesData(
                                    topTitles: const AxisTitles(
                                      sideTitles: SideTitles(showTitles: false),
                                    ),

                                    rightTitles: const AxisTitles(
                                      sideTitles: SideTitles(showTitles: false),
                                    ),

                                    leftTitles: const AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,
                                        reservedSize: 40,
                                      ),
                                    ),

                                    bottomTitles: AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,

                                        reservedSize: 70,

                                        getTitlesWidget: (value, meta) {
                                          final index = value.toInt();

                                          if (index < 0 ||
                                              index >= top10.length) {
                                            return const SizedBox();
                                          }

                                          return Padding(
                                            padding: const EdgeInsets.only(
                                              top: 8,
                                            ),

                                            child: SizedBox(
                                              width: 70,

                                              child: Text(
                                                top10[index].title,
                                                textAlign: TextAlign.center,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 9,
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),

                                  barGroups: List.generate(top10.length, (
                                    index,
                                  ) {
                                    return BarChartGroupData(
                                      x: index,

                                      barRods: [
                                        BarChartRodData(
                                          toY: top10[index].requestCount
                                              .toDouble(),

                                          width: 28,

                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                      ],
                                    );
                                  }),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 24),

                // ------------------------------------------------
                // TOP 10 MOST ACTIVE USERS
                // ------------------------------------------------
                FutureBuilder<List<UserRequestCount>>(
                  future: activeUsers,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Card(
                        child: SizedBox(
                          height: 450,
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      );
                    }

                    if (snapshot.hasError) {
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Text(
                            'Failed to load active user data:\n${snapshot.error}',
                          ),
                        ),
                      );
                    }

                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Card(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Text('No active user data available.'),
                        ),
                      );
                    }

                    final topUsers = snapshot.data!.take(10).toList();

                    final maxValue = topUsers
                        .map((user) => user.requestCount)
                        .reduce((a, b) => a > b ? a : b)
                        .toDouble();

                    return Card(
                      elevation: 0,
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: Colors.grey.shade200),
                      ),

                      child: Padding(
                        padding: const EdgeInsets.all(24),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Top 10 Most Active Users',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 6),

                            const Text(
                              'Users with the highest number of exchange requests',
                              style: TextStyle(color: Colors.grey),
                            ),

                            const SizedBox(height: 24),

                            SizedBox(
                              height: 450,
                              child: BarChart(
                                BarChartData(
                                  maxY: maxValue + 2,

                                  alignment: BarChartAlignment.spaceAround,

                                  gridData: const FlGridData(show: true),

                                  borderData: FlBorderData(show: true),

                                  titlesData: FlTitlesData(
                                    topTitles: const AxisTitles(
                                      sideTitles: SideTitles(showTitles: false),
                                    ),

                                    rightTitles: const AxisTitles(
                                      sideTitles: SideTitles(showTitles: false),
                                    ),

                                    leftTitles: const AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,
                                        reservedSize: 40,
                                      ),
                                    ),

                                    bottomTitles: AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,
                                        reservedSize: 45,

                                        getTitlesWidget: (value, meta) {
                                          final index = value.toInt();

                                          if (index < 0 ||
                                              index >= topUsers.length) {
                                            return const SizedBox();
                                          }

                                          return Padding(
                                            padding: const EdgeInsets.only(
                                              top: 8,
                                            ),

                                            child: Text(
                                              'User ${topUsers[index].userId}',
                                              style: const TextStyle(
                                                fontSize: 10,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),

                                  barGroups: List.generate(topUsers.length, (
                                    index,
                                  ) {
                                    return BarChartGroupData(
                                      x: index,

                                      barRods: [
                                        BarChartRodData(
                                          toY: topUsers[index].requestCount
                                              .toDouble(),

                                          width: 28,

                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                      ],
                                    );
                                  }),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 24),

                // ------------------------------------------------
                // COMPLETION TIME ANALYSIS
                // ------------------------------------------------
                FutureBuilder<CompletionTimeData>(
                  future: completionTime,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Card(
                        child: SizedBox(
                          height: 220,
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      );
                    }

                    if (snapshot.hasError) {
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Text(
                            'Failed to load completion data:\n${snapshot.error}',
                          ),
                        ),
                      );
                    }

                    if (!snapshot.hasData) {
                      return const Card(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Text('No completion data available.'),
                        ),
                      );
                    }

                    final data = snapshot.data!;

                    return Card(
                      elevation: 0,
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: Colors.grey.shade200),
                      ),

                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Completion Time Analysis',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 6),

                            const Text(
                              'Average time required to complete an exchange',
                              style: TextStyle(color: Colors.grey),
                            ),

                            const SizedBox(height: 24),

                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: Colors.grey.shade200,
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Average Completion Time',
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.grey,
                                          ),
                                        ),

                                        const SizedBox(height: 8),

                                        Text(
                                          '${data.averageDays.toStringAsFixed(2)} days',
                                          style: const TextStyle(
                                            fontSize: 28,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 16),

                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: Colors.grey.shade200,
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Completed Exchanges',
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.grey,
                                          ),
                                        ),

                                        const SizedBox(height: 8),

                                        Text(
                                          data.completedRequests.toString(),
                                          style: const TextStyle(
                                            fontSize: 28,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 24),

                // ------------------------------------------------
                // AVERAGE COMPLETION TIME
                // ------------------------------------------------
                Card(
                  elevation: 0,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: Colors.grey.shade200),
                  ),

                  child: Padding(
                    padding: const EdgeInsets.all(24),

                    child: Row(
                      children: [
                        const Icon(Icons.timer, size: 40),

                        const SizedBox(width: 16),

                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            const Text(
                              'Average Completion Time',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),

                            const SizedBox(height: 4),

                            Text(
                              '${data.averageCompletionTimeDays.toStringAsFixed(2)} days',

                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ------------------------------------------------
  // KPI CARD
  // ------------------------------------------------

  Widget _buildCard(String title, String value, IconData icon) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: Theme.of(
                  context,
                ).colorScheme.primary.withValues(alpha: 0.10),
              ),
              child: Icon(
                icon,
                size: 27,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),

            const SizedBox(width: 16),

            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
