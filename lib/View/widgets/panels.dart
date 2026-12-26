import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../VM/overview_viewmodel.dart';
import '../theme.dart';

class Panel extends StatelessWidget {
  const Panel({super.key, this.title, this.note, required this.child});

  final String? title;
  final String? note;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: line)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (title != null) Text(title!, style: text.titleLarge),
        if (note != null)
          Padding(
              padding: const EdgeInsets.only(top: 3), child: Text(note!, style: text.bodySmall)),
        if (title != null) const SizedBox(height: 18),
        child,
      ]),
    );
  }
}

/// 넓으면 여러 칸, 좁으면 한 칸으로 놓습니다.
class Columns extends StatelessWidget {
  const Columns({super.key, required this.children, this.flex, this.minWidth = 340});

  final List<Widget> children;
  final List<int>? flex;
  final double minWidth;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        const gap = 16.0;
        if (box.maxWidth < minWidth * children.length + gap * (children.length - 1)) {
          return Column(children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(height: gap),
              children[i]
            ],
          ]);
        }
        return IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(width: gap),
              Expanded(flex: flex?[i] ?? 1, child: children[i]),
            ],
          ]),
        );
      });
}

/// 핵심 숫자 묶음. 한 상자 안에서 구분선으로만 나눕니다.
class StatStrip extends StatelessWidget {
  const StatStrip({super.key, required this.items});

  final List<(String, String)> items;

  @override
  Widget build(BuildContext context) => Panel(
        child: LayoutBuilder(builder: (context, box) {
          final perRow = math.max(1, math.min(items.length, box.maxWidth ~/ 150));
          final width = box.maxWidth / perRow;
          return Wrap(runSpacing: 20, children: [
            for (final (label, value) in items)
              SizedBox(
                width: width,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(label, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 2),
                  Text(value,
                      style: TextStyle(
                          fontSize: value.length > 8 ? 19 : 26,
                          height: 1.35,
                          fontWeight: FontWeight.w800,
                          color: ink,
                          letterSpacing: -.6)),
                ]),
              ),
          ]);
        }),
      );
}

class Tag extends StatelessWidget {
  const Tag(this.label, this.color, {super.key});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
            color: color.withValues(alpha: .1), borderRadius: BorderRadius.circular(7)),
        child:
            Text(label, style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w800)),
      );
}

class Notice extends StatelessWidget {
  const Notice(this.text, {super.key, this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 46),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration:
            BoxDecoration(color: const Color(0xfffff6e3), borderRadius: BorderRadius.circular(12)),
        child: Row(children: [
          const Icon(Icons.info_outline, size: 18, color: Color(0xff7a4b00)),
          const SizedBox(width: 9),
          Expanded(
              child: Text(text, style: const TextStyle(fontSize: 13.5, color: Color(0xff5c3900)))),
          if (action != null) action!,
        ]),
      );
}

/// 불러오기·오류·이전 자료 상태를 한곳에서 처리하는 화면 틀.
class OverviewPage<T> extends StatelessWidget {
  const OverviewPage({super.key, required this.fetch, required this.builder});

  final Future<T> Function() fetch;
  final List<Widget> Function(BuildContext context, T data) builder;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (context) => OverviewViewModel<T>(fetch, shell: context.read()),
        child: Consumer<OverviewViewModel<T>>(builder: (context, vm, _) {
          if (vm.isLoading) return const Center(child: CircularProgressIndicator());
          final data = vm.data;
          if (data == null) return _LoadError(message: vm.errorMessage!, onRetry: vm.load);
          final children = builder(context, data);
          final side = MediaQuery.sizeOf(context).width < 700 ? 16.0 : 28.0;
          return ListView(padding: EdgeInsets.fromLTRB(side, 4, side, 40), children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1240),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  if (vm.isStale) ...[
                    Notice('새 자료를 받지 못해 이전 자료를 보여 드려요. ${vm.errorMessage}',
                        action: TextButton(onPressed: vm.load, child: const Text('다시 시도'))),
                    const SizedBox(height: 16),
                  ],
                  for (var i = 0; i < children.length; i++) ...[
                    if (i > 0) const SizedBox(height: 16),
                    children[i]
                  ],
                ]),
              ),
            ),
          ]);
        }),
      );
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.cloud_off_outlined, size: 40, color: muted),
            const SizedBox(height: 12),
            Text('자료를 불러오지 못했어요', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(message,
                textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 18),
            FilledButton(onPressed: onRetry, child: const Text('다시 시도')),
          ]),
        ),
      );
}
