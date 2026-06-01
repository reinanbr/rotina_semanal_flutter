import 'package:flutter/material.dart';
import '../main.dart';
import '../models/activity.dart';
import '../theme/app_theme.dart';
import 'activity_editor_screen.dart';
import 'category_editor_screen.dart';
import 'backup_screen.dart';

class ConfigScreen extends StatelessWidget {
  const ConfigScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store    = StoreScope.of(context);
    final active   = store.activities.where((a) =>  a.isActive).toList();
    final inactive = store.activities.where((a) => !a.isActive).toList();

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        // ── Header
        SliverToBoxAdapter(child: Padding(
          padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 20, 20, 8),
          child: Row(children: [
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Configurações', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppTheme.textPrimary, letterSpacing: -0.5)),
              Text('Atividades, categorias e dados', style: TextStyle(fontSize: 13, color: AppTheme.textMuted)),
            ])),
            // Add activity button
            GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ActivityEditorScreen())),
              child: Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [AppTheme.accent, AppTheme.accentLight],
                      begin: Alignment.topLeft, end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(13),
                  boxShadow: [BoxShadow(color: AppTheme.accent.withOpacity(0.35), blurRadius: 10, offset: const Offset(0,4))],
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 22),
              ),
            ),
          ]),
        )),

        // ── Quick settings row (categories, backup)
        SliverToBoxAdapter(child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Row(children: [
            _QuickBtn(
              icon: '🏷️',
              label: 'Categorias',
              sub: '${store.categories.length} categorias',
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CategoriesScreen())),
            ),
            const SizedBox(width: 10),
            _QuickBtn(
              icon: '💾',
              label: 'Backup',
              sub: 'Exportar / Importar',
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BackupScreen())),
            ),
          ]),
        )),

        // ── Active activities
        if (active.isNotEmpty) ...[
          SliverToBoxAdapter(child: _SectionHeader(
            label: 'Ativas',
            count: active.length,
            color: AppTheme.success,
          )),
          SliverList(delegate: SliverChildBuilderDelegate(
            (_, i) => _ActivityCard(activity: active[i]),
            childCount: active.length,
          )),
        ],

        // ── Inactive activities
        if (inactive.isNotEmpty) ...[
          SliverToBoxAdapter(child: _SectionHeader(
            label: 'Pausadas',
            count: inactive.length,
            color: AppTheme.textMuted,
          )),
          SliverList(delegate: SliverChildBuilderDelegate(
            (_, i) => _ActivityCard(activity: inactive[i], muted: true),
            childCount: inactive.length,
          )),
        ],

        if (store.activities.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: _EmptyState(onAdd: () =>
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ActivityEditorScreen()))),
          ),

        const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
      ],
    );
  }
}

// ─── Activity card ────────────────────────────────────────────────────────────

class _ActivityCard extends StatelessWidget {
  final Activity activity;
  final bool muted;
  const _ActivityCard({required this.activity, this.muted = false});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final cat   = store.categoryFor(activity.categoryId);
    final color = Color(cat.colorValue);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Opacity(
        opacity: muted ? 0.65 : 1.0,
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.border),
          ),
          child: Column(children: [
            // Top row
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 6, 8),
              child: Row(children: [
                // Icon
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
                  alignment: Alignment.center,
                  child: Text(activity.icon, style: const TextStyle(fontSize: 20)),
                ),
                const SizedBox(width: 12),
                // Info
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Text(activity.name, style: TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600,
                      color: muted ? AppTheme.textMuted : AppTheme.textPrimary,
                    )),
                    if (muted) ...[
                      const SizedBox(width: 8),
                      _Pill('pausada', AppTheme.textFaint),
                    ],
                  ]),
                  const SizedBox(height: 5),
                  Wrap(spacing: 5, children: [
                    _Pill(cat.label, color),
                    if (activity.timeOfDay != null) _Pill(activity.timeOfDay!, AppTheme.textMuted),
                    _Pill('${activity.targetMinutes} min', AppTheme.textMuted),
                    if (activity.weeklyGoal > 0) _Pill('${activity.weeklyGoal}×/sem', AppTheme.accent),
                  ]),
                ])),
                // Menu
                PopupMenuButton<String>(
                  color: AppTheme.surfaceHigh,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  icon: const Icon(Icons.more_vert_rounded, color: AppTheme.textMuted, size: 20),
                  onSelected: (v) {
                    if (v == 'edit') {
                      Navigator.push(context, MaterialPageRoute(
                          builder: (_) => ActivityEditorScreen(existing: activity)));
                    } else if (v == 'toggle') {
                      store.setActivityActive(activity.id, !activity.isActive);
                    } else if (v == 'delete') {
                      _confirmDelete(context, store);
                    }
                  },
                  itemBuilder: (_) => [
                    _menuItem('edit',   Icons.edit_rounded,   'Editar',  AppTheme.textSecondary),
                    _menuItem('toggle', activity.isActive ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        activity.isActive ? 'Pausar' : 'Ativar', AppTheme.warning),
                    _menuItem('delete', Icons.delete_rounded, 'Excluir', AppTheme.danger),
                  ],
                ),
              ]),
            ),

            // Day chips row
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Row(children: [
                _DayChips(activeDays: activity.weekDays, color: muted ? AppTheme.textFaint : color),
                const Spacer(),
                // Streak
                if (!muted && activity.currentStreak > 0) ...[
                  const Text('🔥', style: TextStyle(fontSize: 12)),
                  const SizedBox(width: 3),
                  Text('${activity.currentStreak}',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.warning)),
                ],
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  PopupMenuItem<String> _menuItem(String value, IconData icon, String label, Color color) =>
      PopupMenuItem(
        value: value,
        child: Row(children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 10),
          Text(label, style: TextStyle(color: color, fontSize: 14)),
        ]),
      );

  void _confirmDelete(BuildContext context, store) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surfaceHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Excluir atividade?', style: TextStyle(color: AppTheme.textPrimary, fontSize: 17)),
        content: Text('Excluir "${activity.name}" apagará todo o histórico permanentemente.',
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar', style: TextStyle(color: AppTheme.textMuted))),
          TextButton(
            onPressed: () { Navigator.pop(context); store.deleteActivity(activity.id); },
            child: const Text('Excluir', style: TextStyle(color: AppTheme.danger, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

// ─── Quick button ─────────────────────────────────────────────────────────────

class _QuickBtn extends StatelessWidget {
  final String icon;
  final String label;
  final String sub;
  final VoidCallback onTap;
  const _QuickBtn({required this.icon, required this.label, required this.sub, required this.onTap});

  @override
  Widget build(BuildContext context) => Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.border),
        ),
        child: Row(children: [
          Text(icon, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
            Text(sub, style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
          ])),
          const Icon(Icons.chevron_right_rounded, color: AppTheme.textFaint, size: 18),
        ]),
      ),
    ),
  );
}

// ─── Section header ───────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  const _SectionHeader({required this.label, required this.count, required this.color});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
    child: Row(children: [
      Container(width: 3, height: 13, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
      const SizedBox(width: 8),
      Text(label.toUpperCase(), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.textMuted, letterSpacing: 1.1)),
      const SizedBox(width: 8),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
        child: Text('$count', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
      ),
    ]),
  );
}

// ─── Day chips ────────────────────────────────────────────────────────────────

class _DayChips extends StatelessWidget {
  final List<int> activeDays;
  final Color color;
  const _DayChips({required this.activeDays, required this.color});

  @override
  Widget build(BuildContext context) {
    const labels = ['S','T','Q','Q','S','S','D'];
    return Row(children: List.generate(7, (i) {
      final on = activeDays.contains(i + 1);
      return Padding(
        padding: const EdgeInsets.only(right: 4),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 26, height: 22,
          decoration: BoxDecoration(
            color: on ? color.withOpacity(0.18) : AppTheme.surfaceHigh,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: on ? color.withOpacity(0.4) : AppTheme.border),
          ),
          alignment: Alignment.center,
          child: Text(labels[i], style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: on ? color : AppTheme.textFaint)),
        ),
      );
    }));
  }
}

// ─── Pill badge ───────────────────────────────────────────────────────────────

class _Pill extends StatelessWidget {
  final String text;
  final Color color;
  const _Pill(this.text, this.color);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(
      color: color.withOpacity(0.12),
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: color.withOpacity(0.25), width: 0.5),
    ),
    child: Text(text, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color)),
  );
}

// ─── Empty state ──────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) => Center(
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Text('🗓️', style: TextStyle(fontSize: 52)),
      const SizedBox(height: 16),
      const Text('Nenhuma atividade', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
      const SizedBox(height: 8),
      const Text('Crie atividades e monte sua rotina semanal.', textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: AppTheme.textMuted)),
      const SizedBox(height: 24),
      GestureDetector(
        onTap: onAdd,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [AppTheme.accent, AppTheme.accentLight]),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [BoxShadow(color: AppTheme.accent.withOpacity(0.35), blurRadius: 14, offset: const Offset(0,4))],
          ),
          child: const Text('Criar atividade', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
        ),
      ),
    ]),
  );
}
