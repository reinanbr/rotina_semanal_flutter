import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'store/app_store.dart';
import 'services/storage_service.dart';
import 'screens/week_screen.dart';
import 'screens/stats_screen.dart';
import 'screens/config_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const RotinaSemanalApp());
}

class StoreScope extends InheritedNotifier<AppStore> {
  const StoreScope({super.key, required AppStore store, required super.child})
      : super(notifier: store);
  static AppStore of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<StoreScope>()!.notifier!;
  }
}

class RotinaSemanalApp extends StatefulWidget {
  const RotinaSemanalApp({super.key});
  @override
  State<RotinaSemanalApp> createState() => _RotinaSemanalAppState();
}

class _RotinaSemanalAppState extends State<RotinaSemanalApp> {
  final AppStore _store = AppStore();

  @override
  void initState() {
    super.initState();
    final data = StorageService.load();
    _store.init(data.activities, data.categories);
    _store.onPersist = () => StorageService.save(_store);
  }

  @override
  void dispose() { _store.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => StoreScope(
    store: _store,
    child: MaterialApp(
      title: 'Rotina Semanal',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const AppShell(),
    ),
  );
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [const WeekScreen(), const StatsScreen(), const ConfigScreen()];
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        transitionBuilder: (child, anim) => FadeTransition(opacity: anim, child: child),
        child: KeyedSubtree(key: ValueKey(_tab), child: screens[_tab]),
      ),
      bottomNavigationBar: _BottomNav(current: _tab, onTap: (i) => setState(() => _tab = i)),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final int current;
  final ValueChanged<int> onTap;
  const _BottomNav({required this.current, required this.onTap});

  @override
  Widget build(BuildContext context) {
    const items = [
      (icon: Icons.calendar_view_week_rounded, label: 'Semana'),
      (icon: Icons.bar_chart_rounded,          label: 'Estatísticas'),
      (icon: Icons.tune_rounded,               label: 'Configurar'),
    ];
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(top: BorderSide(color: AppTheme.border)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (i) {
              final sel = current == i;
              return GestureDetector(
                onTap: () => onTap(i),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
                  decoration: BoxDecoration(
                    color: sel ? AppTheme.accent.withOpacity(0.14) : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(items[i].icon, color: sel ? AppTheme.accent : AppTheme.textMuted, size: 22),
                    const SizedBox(height: 3),
                    Text(items[i].label, style: TextStyle(
                      fontSize: 10,
                      fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
                      color: sel ? AppTheme.accent : AppTheme.textMuted,
                    )),
                  ]),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
