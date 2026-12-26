import 'package:flutter/material.dart';

import '../../Service/admin_dashboard_api.dart';
import '../theme.dart';
import '../widgets/charts.dart';
import '../widgets/panels.dart';
import '../widgets/parking_lookup_panel.dart';

class ParkingAnalysisPage extends StatelessWidget {
  const ParkingAnalysisPage({super.key, required this.api});

  final AdminDashboardApi api;

  @override
  Widget build(BuildContext context) => OverviewPage<AdminParkingAnalysisOverviewData>(
        fetch: api.fetchParkingAnalysisOverview,
        builder: (context, data) {
          final offline = data.lotRows.where((r) => !r.hasRealtimeData).toList();
          final crowded =
              data.lotRows.where((r) => r.hasRealtimeData && r.occupancyRate >= 90).toList();
          return [
            if (offline.isNotEmpty || crowded.isNotEmpty)
              Notice([
                if (crowded.isNotEmpty)
                  '90% 이상 찬 곳: ${crowded.map((r) => r.displayName).join(', ')}',
                if (offline.isNotEmpty)
                  '실시간 정보가 없는 곳: ${offline.map((r) => r.displayName).join(', ')}',
              ].join('  ·  ')),
            StatStrip(items: [for (final m in data.metrics) (m.label, m.value)]),
            Panel(title: '주차장 현황', note: '많이 찬 순서', child: ParkingLookupPanel(rows: data.lotRows)),
            Columns(minWidth: 280, children: [
              Panel(
                  title: '주차장별 이용 기록',
                  note: '현황, 예측, 지도 등 모든 활동',
                  child: BarList(rows: _sorted(data.selectionData))),
              Panel(title: '주차장별 지도 조회', child: BarList(rows: _sorted(data.mapUsageData))),
              Panel(
                  title: '즐겨찾기 상위 5곳',
                  child: BarList(rows: [
                    for (final f in data.favoriteRanking)
                      BarRow('${f.rank}. ${f.name}', f.count, display: '${comma(f.count)}명')
                  ])),
            ]),
            Panel(
              title: '요일별 상위 3곳의 이용 기록',
              note: '요일마다 가장 많이 찾은 주차장 순서라 순위의 주차장은 요일별로 다를 수 있어요.',
              child: ColumnChart(
                points: [
                  for (final d in data.weeklyParkingData)
                    ColumnPoint(d.label, [d.primary, d.secondary, d.tertiary])
                ],
                names: const ['1위', '2위', '3위'],
                colors: const [brand, brandMid, brandSoft],
                unit: '건',
              ),
            ),
          ];
        },
      );

  List<BarRow> _sorted(List<AdminParkingAnalysisDistributionData> items) {
    final rows = [for (final i in items) BarRow(i.label, i.count, display: '${comma(i.count)}건')];
    return rows..sort((a, b) => b.value.compareTo(a.value));
  }
}
