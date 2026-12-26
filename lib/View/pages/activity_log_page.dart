import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../Service/admin_dashboard_api.dart';
import '../theme.dart';
import '../widgets/panels.dart';

class ActivityLogPage extends StatelessWidget {
  const ActivityLogPage({super.key, required this.api});

  final AdminDashboardApi api;

  @override
  Widget build(BuildContext context) => OverviewPage<AdminActivityLogOverviewData>(
        fetch: api.fetchActivityLogOverview,
        builder: (context, data) => [
          StatStrip(items: [for (final i in data.insights) (i.title, i.value)]),
          Panel(
              title: '최근 활동',
              note: '가장 최근 ${data.activities.length}건',
              child: ActivityTable(rows: data.activities)),
        ],
      );
}

/// 표를 엑셀이나 시트에 바로 붙여 넣을 수 있는 형식으로 바꿉니다.
String activityToTsv(List<AdminActivityLogData> rows) {
  String clean(String s) {
    final flat = s.replaceAll(RegExp(r'[\t\r\n]+'), ' ');
    // 수식으로 실행되지 않도록 = + - @ 로 시작하는 값은 글자로 표시
    return RegExp(r'^[=+\-@]').hasMatch(flat) && flat != '-' ? "'$flat" : flat;
  }

  return [
    '시각\t사용자\t활동\t내용',
    for (final r in rows) [r.time, r.user, r.action, r.detail].map(clean).join('\t'),
  ].join('\n');
}

class ActivityTable extends StatefulWidget {
  const ActivityTable({super.key, required this.rows});

  final List<AdminActivityLogData> rows;

  @override
  State<ActivityTable> createState() => _ActivityTableState();
}

class _ActivityTableState extends State<ActivityTable> {
  String _query = '';
  String? _action;

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final actions = <String, int>{};
    for (final r in widget.rows) {
      actions.update(r.action, (n) => n + 1, ifAbsent: () => 1);
    }
    final selected = actions.containsKey(_action) ? _action : null;
    final rows = widget.rows
        .where((r) =>
            (selected == null || r.action == selected) &&
            (q.isEmpty || '${r.user} ${r.detail}'.toLowerCase().contains(q)))
        .toList();
    final small = Theme.of(context).textTheme.bodySmall;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Wrap(spacing: 8, runSpacing: 10, crossAxisAlignment: WrapCrossAlignment.center, children: [
        SizedBox(
          width: 250,
          child: TextField(
            decoration: InputDecoration(
              isDense: true,
              prefixIcon: const Icon(Icons.search),
              hintText: '사용자나 내용 검색',
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: line)),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        ChoiceChip(
            label: Text('전체 ${widget.rows.length}'),
            selected: selected == null,
            showCheckmark: false,
            onSelected: (_) => setState(() => _action = null)),
        for (final e in actions.entries)
          ChoiceChip(
              label: Text('${e.key} ${e.value}'),
              selected: selected == e.key,
              showCheckmark: false,
              onSelected: (_) => setState(() => _action = e.key)),
        TextButton.icon(
          onPressed: rows.isEmpty
              ? null
              : () async {
                  final messenger = ScaffoldMessenger.of(context);
                  await Clipboard.setData(ClipboardData(text: activityToTsv(rows)));
                  messenger.showSnackBar(
                      SnackBar(content: Text('${rows.length}건을 복사했어요. 엑셀이나 시트에 붙여 넣으세요.')));
                },
          icon: const Icon(Icons.copy_rounded, size: 18),
          label: const Text('표 복사'),
        ),
      ]),
      const SizedBox(height: 14),
      if (rows.isEmpty)
        const Padding(
            padding: EdgeInsets.symmetric(vertical: 28),
            child: Center(child: Text('조건에 맞는 활동이 없어요.'))),
      LayoutBuilder(
        builder: (context, box) => Column(children: [
          for (final r in rows)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 11),
              decoration: const BoxDecoration(border: Border(top: BorderSide(color: line))),
              child: box.maxWidth < 620
                  ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Expanded(
                            child: Text(r.action, style: Theme.of(context).textTheme.titleMedium)),
                        Text(r.time, style: small),
                      ]),
                      Text('${r.user} · ${r.detail}', style: small),
                    ])
                  : Row(children: [
                      SizedBox(width: 170, child: Text(r.time, style: small)),
                      SizedBox(width: 140, child: Text(r.user, overflow: TextOverflow.ellipsis)),
                      SizedBox(
                          width: 130,
                          child: Text(r.action, style: Theme.of(context).textTheme.titleMedium)),
                      Expanded(child: Text(r.detail, style: small)),
                    ]),
            ),
        ]),
      ),
    ]);
  }
}
