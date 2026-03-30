import 'package:equatable/equatable.dart';

class DashboardStats extends Equatable {
  final int sportifsCount;
  final int contratsCount;
  final int eventsCount;
  final int mandatsCount;
  final int unreadMessagesCount;
  final int agencesCount;
  final int newsCount;

  const DashboardStats({
    this.sportifsCount = 0,
    this.contratsCount = 0,
    this.eventsCount = 0,
    this.mandatsCount = 0,
    this.unreadMessagesCount = 0,
    this.agencesCount = 0,
    this.newsCount = 0,
  });

  @override
  List<Object?> get props => [
        sportifsCount, contratsCount, eventsCount,
        mandatsCount, unreadMessagesCount, agencesCount, newsCount,
      ];
}
