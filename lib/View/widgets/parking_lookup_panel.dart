import 'package:flutter/material.dart';
import '../../Model/admin_models.dart';

/// Uses the existing backend results; never substitutes zero for missing data.
class ParkingLookupPanel extends StatefulWidget {
  const ParkingLookupPanel({super.key, required this.rows});
  final List<ParkingAnalysisLotRow> rows;

  @override
  State<ParkingLookupPanel> createState() => _ParkingLookupPanelState();
}

class _ParkingLookupPanelState extends State<ParkingLookupPanel> {
  String _query = '';
  bool _liveOnly = false;

  @override
  Widget build(BuildContext context) {
    final rows = widget.rows.where((row) =>
        row.displayName.toLowerCase().contains(_query.trim().toLowerCase()) &&
        (!_liveOnly || row.hasRealtimeData)).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            labelText: '주차장 이름 검색',
            border: OutlineInputBorder(),
          ),
          onChanged: (text) => setState(() => _query = text),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilterChip(
              label: const Text('실시간 정보 있는 곳만'),
              selected: _liveOnly,
              onSelected: (value) => setState(() => _liveOnly = value),
            ),
            Text('${rows.length}개 / 전체 ${widget.rows.length}개'),
          ],
        ),
        const SizedBox(height: 12),
        if (rows.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: Text('검색 조건에 맞는 주차장이 없습니다.')),
          ),
        for (final row in rows) ...[
          Card(
            elevation: 0,
            color: const Color(0xFFF7F9FC),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(row.displayName, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      Text('전체 ${row.totalSpaces}면'),
                      Text(row.hasRealtimeData ? '빈자리 ${row.availableSpaces}면' : '빈자리 확인 불가'),
                      Text(row.hasRealtimeData ? row.statusLabel : '실시간 정보 미확인'),
                      if (row.supportsPrediction) const Text('예측 지원'),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
        ],
      ],
    );
  }
}
