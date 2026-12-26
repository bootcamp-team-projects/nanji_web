import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../VM/admin_auth_viewmodel.dart';
import '../VM/admin_shell_viewmodel.dart';
import 'pages/activity_log_page.dart';
import 'pages/admin_dashboard_page.dart';
import 'pages/parking_analysis_page.dart';
import 'pages/prediction_analysis_page.dart';
import 'pages/user_behavior_page.dart';
import 'theme.dart';
import 'widgets/panels.dart';

class AdminShell extends StatelessWidget {
  const AdminShell({super.key});

  @override
  Widget build(BuildContext context) =>
      ChangeNotifierProvider(create: (_) => AdminShellViewModel(), child: const _ShellView());
}

class _ShellView extends StatelessWidget {
  const _ShellView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AdminShellViewModel>();
    final auth = context.watch<AdminAuthViewModel>();
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 1000;
    final side = width < 700 ? 16.0 : 28.0;
    final item = adminNavItems[vm.selectedIndex];
    final page = switch (vm.selectedIndex) {
      0 => AdminDashboardPage(api: auth.api),
      1 => UserBehaviorPage(api: auth.api),
      2 => ParkingAnalysisPage(api: auth.api),
      3 => PredictionAnalysisPage(api: auth.api),
      _ => ActivityLogPage(api: auth.api),
    };
    final content = SafeArea(
      child: Column(children: [
        Padding(
          padding: EdgeInsets.fromLTRB(side, 20, side, 14),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1240),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(item.label, style: Theme.of(context).textTheme.headlineSmall),
                    Text(
                        [
                          item.subtitle,
                          if (vm.lastLoadedAt != null && !auth.isDemo)
                            '${clock(vm.lastLoadedAt!)} 조회'
                        ].join(' · '),
                        style: Theme.of(context).textTheme.bodySmall),
                  ]),
                ),
                if (!auth.isDemo) ...[
                  if (width >= 700) const Text('1분마다 새로고침'),
                  Semantics(
                      label: '1분마다 자동 새로고침',
                      child:
                          Switch(value: vm.autoRefresh, onChanged: (_) => vm.toggleAutoRefresh())),
                  IconButton(
                      tooltip: '지금 새로고침',
                      onPressed: vm.refreshNow,
                      icon: const Icon(Icons.refresh)),
                ],
                if (!wide)
                  IconButton(
                      tooltip: auth.isDemo ? '예시 화면 나가기' : '로그아웃',
                      onPressed: auth.signOut,
                      icon: const Icon(Icons.logout_rounded)),
              ]),
            ),
          ),
        ),
        if (auth.isDemo)
          Padding(
            padding: EdgeInsets.fromLTRB(side, 0, side, 14),
            child: const Center(
              child: SizedBox(
                  width: 1240, child: Notice('예시 데이터예요. 가상의 이용 기록으로 만들었으며 실제 운영 수치가 아닙니다.')),
            ),
          ),
        Expanded(child: KeyedSubtree(key: ValueKey(vm.selectedIndex), child: page)),
      ]),
    );
    if (wide) {
      return Scaffold(
          body: Row(children: [_Sidebar(vm: vm, auth: auth), Expanded(child: content)]));
    }
    return Scaffold(
      body: content,
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        selectedIndex: vm.selectedIndex,
        onDestinationSelected: vm.selectTab,
        destinations: [
          for (final n in adminNavItems) NavigationDestination(icon: Icon(n.icon), label: n.label)
        ],
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.vm, required this.auth});

  final AdminShellViewModel vm;
  final AdminAuthViewModel auth;

  @override
  Widget build(BuildContext context) => Container(
        width: 216,
        decoration: const BoxDecoration(
            color: Colors.white, border: Border(right: BorderSide(color: line))),
        padding: const EdgeInsets.fromLTRB(12, 24, 12, 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(10, 0, 10, 24),
            child: Row(children: [
              Icon(Icons.local_parking_rounded, color: brand),
              SizedBox(width: 6),
              Text('자리난지',
                  style: TextStyle(
                      fontSize: 19, fontWeight: FontWeight.w800, letterSpacing: -.4, color: ink)),
              SizedBox(width: 6),
              Text('관리자', style: TextStyle(fontSize: 13, color: muted)),
            ]),
          ),
          for (var i = 0; i < adminNavItems.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Material(
                color: i == vm.selectedIndex ? const Color(0xffe4f1fb) : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => vm.selectTab(i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
                    child: Row(children: [
                      Icon(adminNavItems[i].icon,
                          size: 20, color: i == vm.selectedIndex ? brand : muted),
                      const SizedBox(width: 11),
                      Text(adminNavItems[i].label,
                          style: TextStyle(
                              fontSize: 15,
                              color: i == vm.selectedIndex ? ink : muted,
                              fontWeight:
                                  i == vm.selectedIndex ? FontWeight.w800 : FontWeight.w400)),
                    ]),
                  ),
                ),
              ),
            ),
          const Spacer(),
          if (auth.adminName != null)
            Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
                child: Text(auth.adminName!, style: Theme.of(context).textTheme.bodySmall)),
          TextButton.icon(
            style: TextButton.styleFrom(alignment: Alignment.centerLeft, foregroundColor: muted),
            onPressed: auth.signOut,
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: Text(auth.isDemo ? '예시 화면 나가기' : '로그아웃'),
          ),
        ]),
      );
}
