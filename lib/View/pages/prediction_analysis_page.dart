import 'package:flutter/material.dart';

import '../../Service/admin_dashboard_api.dart';
import '../theme.dart';
import '../widgets/charts.dart';
import '../widgets/panels.dart';

class PredictionAnalysisPage extends StatelessWidget {
  const PredictionAnalysisPage({super.key, required this.api});

  final AdminDashboardApi api;

  static const _levels = ['여유', '보통', '혼잡'];
  static const _levelColors = [levelFree, brandMid, Color(0xffd98a2b)];

  @override
  Widget build(BuildContext context) => OverviewPage<AdminPredictionAnalysisOverviewData>(
        fetch: api.fetchPredictionAnalysisOverview,
        builder: (context, data) => [
          StatStrip(items: [
            // 서버의 '가장 많이 조회된 예측 시간'은 조회가 아니라 저장된 예측 수 기준이라 표시하지 않음
            for (final m in data.metrics)
              if (m.key != 'peak_prediction_hour') (m.label, m.value),
          ]),
          Panel(
            title: '시간대별 예측 결과',
            note: '저장된 예측을 도착 시각과 혼잡 단계로 나눈 수',
            child: ColumnChart(
              points: [
                for (final h in data.hourlyPattern)
                  ColumnPoint(h.label, [h.primary, h.secondary, h.tertiary])
              ],
              names: _levels,
              colors: _levelColors,
              unit: '건',
              labelEvery: 3,
            ),
          ),
          Columns(children: [
            Panel(
              title: '요일별 예측 결과',
              child: ColumnChart(
                points: [
                  for (final d in data.weeklyPrediction)
                    ColumnPoint(d.label, [d.primary, d.secondary, d.tertiary])
                ],
                names: _levels,
                colors: _levelColors,
                unit: '건',
              ),
            ),
            Panel(
              title: '모델 신뢰도',
              note: '모델이 스스로 매긴 평균 점수예요. 실제와 비교한 정확도가 아닙니다.',
              child: BarList(max: 100, rows: [
                for (final a in data.accuracyTrend)
                  BarRow('${a.label} 예측', a.accuracy,
                      display: a.usage == 0 ? '기록 없음' : '${a.accuracy}점 (${comma(a.usage)}건)')
              ]),
            ),
          ]),
          Columns(children: [
            Panel(
                title: '출발 타이밍을 확인한 시각',
                note: data.departureInsight,
                child: ColumnChart(points: [
                  for (final h in data.departureTiming) ColumnPoint(h.label, [h.count])
                ], unit: '회', labelEvery: 3)),
            Panel(
                title: '예측을 본 사용자의 다른 활동',
                note: '예측 조회 100회당 활동 수',
                child: BarList(rows: [
                  for (final p in data.postActions)
                    BarRow(p.label, p.rate,
                        display: '${p.rate.toStringAsFixed(1)}회 (총 ${comma(p.count)}회)')
                ])),
          ]),
        ],
      );
}
