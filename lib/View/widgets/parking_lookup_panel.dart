import 'package:flutter/material.dart';

import '../../Service/admin_dashboard_api.dart';
import '../theme.dart';
import 'panels.dart';

/// 주차장 검색 목록. 실시간 정보가 없는 곳을 0면으로 바꿔 보여 주지 않습니다.
class ParkingLookupPanel extends StatefulWidget {
  const ParkingLookupPanel({super.key, required this.rows});

  final List<AdminParkingAnalysisLotRowData> rows;

  @override
  State<ParkingLookupPanel> createState() => _ParkingLookupPanelState();
}

class _ParkingLookupPanelState extends State<ParkingLookupPanel> {
  String _query = '';
  bool _liveOnly = false;

  @override
  Widget build(BuildContext context) {
    final query = _query.trim().toLowerCase();
    final rows = widget.rows
        .where((row) =>
            row.displayName.toLowerCase().contains(query) && (!_liveOnly || row.hasRealtimeData))
        .toList()
      ..sort((a, b) => _order(b).compareTo(_order(a)));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Wrap(spacing: 12, runSpacing: 10, crossAxisAlignment: WrapCrossAlignment.center, children: [
        SizedBox(
          width: 280,
          child: TextField(
            decoration: InputDecoration(
              isDense: true,
              prefixIcon: const Icon(Icons.search),
              hintText: '주차장 이름 검색',
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: line)),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onChanged: (text) => setState(() => _query = text),
          ),
        ),
        FilterChip(
            label: const Text('실시간 정보 있는 곳만'),
            selected: _liveOnly,
            onSelected: (value) => setState(() => _liveOnly = value)),
        Text('${rows.length}곳 / 전체 ${widget.rows.length}곳',
            style: Theme.of(context).textTheme.bodySmall),
      ]),
      const SizedBox(height: 10),
      if (rows.isEmpty)
        const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: Text('검색 조건에 맞는 주차장이 없습니다.'))),
      for (final row in rows) _LotRow(row: row),
    ]);
  }

  double _order(AdminParkingAnalysisLotRowData row) => row.hasRealtimeData ? row.occupancyRate : -1;
}

class _LotRow extends StatelessWidget {
  const _LotRow({required this.row});

  final AdminParkingAnalysisLotRowData row;

  @override
  Widget build(BuildContext context) {
    final (label, color) = row.hasRealtimeData ? congestionOf(row.occupancyRate) : ('정보 없음', muted);
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: line))),
      child: Column(children: [
        Row(children: [
          Expanded(child: Text(row.displayName, style: text.titleMedium)),
          if (row.supportsPrediction)
            Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text('예측 지원', style: text.bodySmall)),
          Tag(label, color),
        ]),
        const SizedBox(height: 7),
        Row(children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                  value: row.hasRealtimeData ? row.occupancyRate / 100 : 0,
                  minHeight: 8,
                  color: color,
                  backgroundColor: const Color(0xffedf2f6)),
            ),
          ),
          SizedBox(
            width: 168,
            child: Text(
                row.hasRealtimeData
                    ? '빈자리 ${comma(row.availableSpaces)}면 / ${comma(row.totalSpaces)}면'
                    : '빈자리 확인 불가',
                textAlign: TextAlign.right,
                style: text.bodySmall),
          ),
        ]),
      ]),
    );
  }
}
