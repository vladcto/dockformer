import 'package:flutter/material.dart';

import '../features/documents/presentation/documents_list_screen.dart';
import '../features/documents/presentation/preview_screen.dart';
import '../features/documents/presentation/widgets/upload_sheet.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../ui/nav/app_bottom_navigation.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> with WidgetsBindingObserver {
  AppTab _tab = AppTab.home;

  final _homeKey = GlobalKey<NavigatorState>();
  final _docsKey = GlobalKey<NavigatorState>();
  final _profileKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkLost());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _checkLost();
  }

  Future<void> _checkLost() async {
    final picked = await recoverLostImage();
    if (picked == null || !mounted) return;
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(builder: (_) => PreviewScreen(picked: picked)),
    );
  }

  GlobalKey<NavigatorState> _keyFor(AppTab t) {
    switch (t) {
      case AppTab.home:
        return _homeKey;
      case AppTab.docs:
        return _docsKey;
      case AppTab.profile:
        return _profileKey;
    }
  }

  Widget _build(AppTab t, Widget child) {
    return Navigator(
      key: _keyFor(t),
      onGenerateRoute: (_) => MaterialPageRoute(builder: (_) => child),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final nav = _keyFor(_tab).currentState;
        if (nav != null && nav.canPop()) nav.pop();
      },
      child: Scaffold(
        body: IndexedStack(
          index: _tab.index,
          children: [
            _build(AppTab.home, const HomeScreen()),
            _build(AppTab.docs, const DocumentsListScreen()),
            _build(AppTab.profile, const ProfileScreen()),
          ],
        ),
        bottomNavigationBar: AppBottomNavigation(
          activeTab: _tab,
          onTabSelected: (t) {
            if (t == _tab) {
              _keyFor(t).currentState?.popUntil((r) => r.isFirst);
            } else {
              setState(() => _tab = t);
            }
          },
        ),
      ),
    );
  }
}
