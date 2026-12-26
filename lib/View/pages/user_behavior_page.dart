import 'package:flutter/material.dart';

import '../../Service/admin_dashboard_api.dart';
import '../theme.dart';
import '../widgets/charts.dart';
import '../widgets/panels.dart';

class UserBehaviorPage extends StatelessWidget {
  const UserBehaviorPage({super.key, required this.api});

  final AdminDashboardApi api;

  @override
  Widget build(BuildContext context) => OverviewPage<AdminUserBehaviorOverviewData>(
        fetch: api.fetchUserBehaviorOverview,
        builder: (context, data) => [
          StatStrip(items: [for (final m in data.metrics) (m.label, m.value)]),
          Columns(children: [
            Panel(
              title: '기능별 도달 사용자',
              note: '로그인한 사용자 중 해당 기능을 한 번이라도 쓴 비율',
              child: BarList(max: 100, rows: [
                for (final f in data.funnelSteps)
                  BarRow(f.label, f.rate, display: '${f.rate}% (${comma(f.count)}명)')
              ]),
            ),
            Panel(
                title: '기능별 이용 횟수',
                note: '전체 기간',
                child: BarList(rows: [
                  for (final f in data.featureFrequency)
                    BarRow(f.label, f.count, display: '${comma(f.count)}회')
                ])),
          ]),
          Columns(children: [
            Panel(
                title: '요일별 이용 사용자',
                note: '해당 요일에 이용한 적 있는 사용자 수',
                child: ColumnChart(points: [
                  for (final d in data.weeklyActiveUsers) ColumnPoint(d.label, [d.primary])
                ], unit: '명')),
            Panel(
                title: '요일별 활동 수',
                note: '로그인과 기능 이용을 모두 더한 수',
                child: ColumnChart(points: [
                  for (final d in data.weeklyActiveUsers) ColumnPoint(d.label, [d.secondary])
                ], unit: '건')),
          ]),
          Columns(minWidth: 280, children: [
            Panel(
                title: '재방문',
                note: data.returnInsight,
                child: BarList(rows: [
                  for (final r in data.returnPatterns)
                    BarRow(r.label, r.count, display: '${r.percentage ?? 0}% (${comma(r.count)}명)')
                ])),
            Panel(
                title: '하루 이용 시간',
                note: '같은 날 첫 활동부터 마지막 활동까지',
                child: BarList(rows: [
                  for (final s in data.sessionDurations)
                    BarRow(s.label, s.count, display: '${comma(s.count)}회')
                ])),
            Panel(
                title: '알림',
                child: BarList(rows: [
                  for (final n in data.notificationStats)
                    BarRow(n.label, n.percentage, display: '${comma(n.count)}건 (${n.percentage}%)')
                ], max: 100)),
          ]),
        ],
      );
}
