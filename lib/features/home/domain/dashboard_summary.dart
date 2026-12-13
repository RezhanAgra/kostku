class DashboardSummary {
  const DashboardSummary({
    required this.totalRooms,
    required this.occupiedRooms,
    required this.emptyRooms,
    required this.incomeMonth,
    required this.overdueAmount,
  });

  final int totalRooms;
  final int occupiedRooms;
  final int emptyRooms;
  final num incomeMonth;
  final num overdueAmount;

  int get occupancyPercent =>
      totalRooms == 0 ? 0 : (occupiedRooms * 100 / totalRooms).round();

  factory DashboardSummary.fromJson(Map<String, dynamic> json) =>
      DashboardSummary(
        totalRooms: json['total_rooms'] as int,
        occupiedRooms: json['occupied_rooms'] as int,
        emptyRooms: json['empty_rooms'] as int,
        incomeMonth: num.parse(json['income_month'].toString()),
        overdueAmount: num.parse(json['overdue_amount'].toString()),
      );
}
