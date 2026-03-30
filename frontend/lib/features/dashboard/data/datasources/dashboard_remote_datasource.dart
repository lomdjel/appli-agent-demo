import 'dart:convert';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/dashboard_stats.dart';

class DashboardRemoteDataSource {
  final ApiClient apiClient;

  DashboardRemoteDataSource({required this.apiClient});

  Future<DashboardStats> getStats() async {
    // Fetch counts from multiple endpoints in parallel
    final results = await Future.wait([
      _getCount('/sportifs'),
      _getCount('/contrats'),
      _getCount('/events'),
      _getCount('/mandats'),
      _getUnreadMessages(),
      _getCount('/agences'),
      _getCount('/news'),
    ]);

    return DashboardStats(
      sportifsCount: results[0],
      contratsCount: results[1],
      eventsCount: results[2],
      mandatsCount: results[3],
      unreadMessagesCount: results[4],
      agencesCount: results[5],
      newsCount: results[6],
    );
  }

  Future<int> _getCount(String endpoint) async {
    try {
      final response = await apiClient.get(endpoint);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is List) return data.length;
      }
      return 0;
    } catch (_) {
      return 0;
    }
  }

  Future<int> _getUnreadMessages() async {
    try {
      final response = await apiClient.get('/messaging/conversations');
      if (response.statusCode == 200) {
        final List<dynamic> conversations = jsonDecode(response.body);
        int total = 0;
        for (final conv in conversations) {
          total += (conv['unread_count'] as int?) ?? 0;
        }
        return total;
      }
      return 0;
    } catch (_) {
      return 0;
    }
  }
}
