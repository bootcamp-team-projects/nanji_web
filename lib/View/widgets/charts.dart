import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

class BarRow {
  const BarRow(this.label, this.value, {this.display, this.color = brand});

  final String label;
  final num value;
  final String? display;
  final Color color;
}

/// 이름 - 막대 - 값. [max]를 주지 않으면 가장 큰 값을 기준으로 합니다.
class BarList extends StatelessWidget {
  const BarList({super.key, required this.rows, this.max});

  final List<BarRow> rows;
  final num? max;

  @override
  Widget build(BuildContext context) {
    final top = max ?? rows.fold<num>(0, (a, r) => math.max(a, r.value));
    if (rows.isEmpty || top == 0) return const EmptyChart();
    return Column(children: [
      for (final row in rows)
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(row.label)),
              Text(row.display ?? comma(row.value), style: Theme.of(context).textTheme.titleMedium),
            ]),
            const SizedBox(height: 5),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                  value: (row.value / top).clamp(0, 1).toDouble(),
                  minHeight: 9,
                  color: row.color,
                  backgroundColor: const Color(0xffedf2f6)),
            ),
          ]),
        ),
    ]);
  }
}

class ColumnPoint {
  const ColumnPoint(this.label, this.values);

  final String label;
  final List<int> values;

  int get total => values.fold(0, (a, b) => a + b);
}

/// 세로 막대(값이 여러 개면 쌓아서 표시). 막대에 올리거나 누르면 값을 보여 줍니다.
class ColumnChart extends StatelessWidget {
  const ColumnChart(
      {super.key,
      required this.points,
      this.names = const [''],
      this.colors = const [brand],
      this.unit = '',
      this.labelEvery = 1,
      this.height = 190});

  final List<ColumnPoint> points;
  final List<String> names;
  final List<Color> colors;
  final String unit;
  final int labelEvery;
  final double height;

  @override
  Widget build(BuildContext context) {
    final top = points.fold<int>(0, (a, p) => math.max(a, p.total));
    if (top == 0) return const EmptyChart();
    final scale = niceMax(top);
    const small = TextStyle(fontSize: 12, color: muted, height: 1.2);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (names.length > 1)
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Wrap(spacing: 16, runSpacing: 6, children: [
            for (var i = 0; i < names.length; i++)
              Row(mainAxisSize: MainAxisSize.min, children: [
                Container(
                    width: 11,
                    height: 11,
                    decoration:
                        BoxDecoration(color: colors[i], borderRadius: BorderRadius.circular(3))),
                const SizedBox(width: 6),
                Text(names[i], style: Theme.of(context).textTheme.bodySmall),
              ]),
          ]),
        ),
      SizedBox(
        height: height + 24,
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
            width: 38,
            height: height,
            child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final v in [scale, scale ~/ 2, 0]) Text(comma(v), style: small),
                ]),
          ),
          for (var i = 0; i < points.length; i++)
            Expanded(
              child: Tooltip(
                triggerMode: TooltipTriggerMode.tap,
                message: names.length == 1
                    ? '${points[i].label} ${comma(points[i].total)}$unit'
                    : [
                        points[i].label,
                        for (var n = 0; n < names.length; n++)
                          '${names[n]} ${comma(points[i].values[n])}$unit'
                      ].join('\n'),
                child: Column(children: [
                  Container(
                    height: height,
                    alignment: Alignment.bottomCenter,
                    padding: EdgeInsets.symmetric(horizontal: points.length > 12 ? 2 : 9),
                    decoration:
                        const BoxDecoration(border: Border(bottom: BorderSide(color: line))),
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                      child: Column(
                          mainAxisSize: MainAxisSize.min,
                          verticalDirection: VerticalDirection.up,
                          children: [
                            for (var n = 0; n < points[i].values.length; n++)
                              Container(
                                  height: (height - 6) * points[i].values[n] / scale,
                                  color: colors[n]),
                          ]),
                    ),
                  ),
                  const SizedBox(height: 7),
                  if (i % labelEvery == 0)
                    Text(points[i].label,
                        style: small, maxLines: 1, softWrap: false, overflow: TextOverflow.visible),
                ]),
              ),
            ),
        ]),
      ),
    ]);
  }
}

/// 축 끝값을 읽기 쉬운 짝수로 올립니다. 예: 37 → 40, 713 → 800
int niceMax(int value) {
  if (value <= 4) return value <= 2 ? 2 : 4;
  final unit = math.pow(10, value.toString().length - 1).toInt();
  for (final step in [1, 2, 3, 4, 6, 8, 10]) {
    if (value <= step * unit) return step * unit;
  }
  return value;
}

class EmptyChart extends StatelessWidget {
  const EmptyChart({super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 26),
        child: Center(child: Text('아직 모인 기록이 없어요.', style: Theme.of(context).textTheme.bodySmall)),
      );
}
