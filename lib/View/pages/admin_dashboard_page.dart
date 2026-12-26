import 'package:flutter/material.dart';

import '../../Service/admin_dashboard_api.dart';
import '../theme.dart';
import '../widgets/charts.dart';
import '../widgets/panels.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key, required this.api});

  final AdminDashboardApi api;

  @override
  Widget build(BuildContext context) => OverviewPage<AdminDashboardOverviewData>(
        fetch: api.fetchDashboardOverview,
        builder: (context, data) => [
          Columns(flex: const [
            2,
            3
          ], children: [
            _LotNow(data.parkingOverview),
            Panel(
              title: '시간대별 이용',
              note: '오늘 앱에서 일어난 활동 수',
              child: ColumnChart(points: [
                for (final h in data.hourlyUsage) ColumnPoint('${h.hour}시', [h.value])
              ], unit: '건', labelEvery: 3, height: 168),
            ),
          ]),
          StatStrip(items: [for (final m in data.metrics) (m.label, m.displayValue)]),
          Columns(children: [
            Panel(
                title: '기능별 이용 횟수',
                note: '오늘',
                child: BarList(rows: [
                  for (final f in data.featureUsage)
                    BarRow(f.name, f.value, display: '${comma(f.value)}회')
                ])),
            Panel(
              title: '기능별 도달 사용자',
              note: '오늘 로그인한 사용자 중 해당 기능을 쓴 비율',
              child: BarList(max: 100, rows: [
                for (final f in data.funnel)
                  BarRow(f.label, f.rate, display: '${f.rate}% (${comma(f.count)}명)')
              ]),
            ),
          ]),
          if (data.insights.isNotEmpty)
            Panel(
              title: '오늘 눈여겨볼 점',
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                for (final i in data.insights)
                  Padding(padding: const EdgeInsets.only(bottom: 8), child: Text('• ${i.message}')),
              ]),
            ),
        ],
      );
}

class _LotNow extends StatelessWidget {
  const _LotNow(this.lot);

  final AdminDashboardOverviewParkingData lot;

  @override
  Widget build(BuildContext context) {
    final live = lot.hasRealtimeData;
    final (label, color) = live ? congestionOf(lot.occupancyRate) : ('정보 없음', muted);
    return Panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(lot.parkingLotName, style: Theme.of(context).textTheme.titleLarge)),
          Tag(label, color),
        ]),
        const SizedBox(height: 24),
        Text('현재 빈자리', style: Theme.of(context).textTheme.bodySmall),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(live ? comma(lot.availableSpaces) : '—',
              style: const TextStyle(
                  fontSize: 56,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                  color: ink,
                  letterSpacing: -2)),
          Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 9),
              child: Text('면 / 전체 ${comma(lot.totalSpaces)}면')),
        ]),
        const SizedBox(height: 16),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
              value: live ? (lot.occupancyRate / 100).clamp(0, 1) : 0,
              minHeight: 12,
              color: color,
              backgroundColor: const Color(0xffedf2f6)),
        ),
        const SizedBox(height: 10),
        Text(
            live
                ? '점유율 ${lot.occupancyRate.round()}% · 주차 중 ${comma(lot.occupiedSpaces)}대'
                : '실시간 정보가 들어오지 않았어요.',
            style: Theme.of(context).textTheme.bodySmall),
      ]),
    );
  }
}
