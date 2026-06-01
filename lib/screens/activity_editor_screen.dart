import 'package:flutter/material.dart';
import '../main.dart';
import '../models/activity.dart';
import '../theme/app_theme.dart';

class ActivityEditorScreen extends StatefulWidget {
  final Activity? existing;
  const ActivityEditorScreen({super.key, this.existing});

  @override
  State<ActivityEditorScreen> createState() => _ActivityEditorScreenState();
}

class _ActivityEditorScreenState extends State<ActivityEditorScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _descCtrl;
  late String _categoryId;
  late String _icon;
  late List<int> _weekDays;
  late int _targetMinutes;
  late int _weeklyGoal;
  String? _timeOfDay;

  static const _icons = [
    '🏃','🧘','📖','💻','💧','🥗','🏋️','🚴','🎯','🎸',
    '🎹','🧹','🛁','🛒','✉️','📝','🎨','🍳','🌿','💊',
    '🏊','🎭','📷','🌅','☕','🐶','🎮','🧩','💪','🌙',
  ];

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl      = TextEditingController(text: e?.name ?? '');
    _descCtrl      = TextEditingController(text: e?.description ?? '');
    _categoryId    = e?.categoryId ?? 'pessoal';
    _icon          = e?.icon ?? '✨';
    _weekDays      = e != null ? List.from(e.weekDays) : [1,2,3,4,5];
    _targetMinutes = e?.targetMinutes ?? 30;
    _weeklyGoal    = e?.weeklyGoal ?? 3;
    _timeOfDay     = e?.timeOfDay;
  }

  @override
  void dispose() { _nameCtrl.dispose(); _descCtrl.dispose(); super.dispose(); }

  bool get _valid => _nameCtrl.text.trim().isNotEmpty && _weekDays.isNotEmpty;
  int  get _maxGoal => _weekDays.length.clamp(1, 7);

  void _save() {
    if (!_valid) return;
    final store = StoreScope.of(context);
    final a = Activity(
      id: widget.existing?.id ?? 'a_${DateTime.now().millisecondsSinceEpoch}',
      name: _nameCtrl.text.trim(),
      description: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
      categoryId: _categoryId,
      icon: _icon,
      weekDays: List.from(_weekDays)..sort(),
      timeOfDay: _timeOfDay,
      targetMinutes: _targetMinutes,
      weeklyGoal: _weeklyGoal.clamp(1, _maxGoal),
      isActive: widget.existing?.isActive ?? true,
      completions: widget.existing?.completions,
    );
    store.upsertActivity(a);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final store      = StoreScope.of(context);
    final categories = store.categories;

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: Column(children: [
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(children: [
              _iconBtn(Icons.close_rounded, () => Navigator.pop(context)),
              const SizedBox(width: 12),
              Expanded(child: Text(
                widget.existing != null ? 'Editar atividade' : 'Nova atividade',
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
              )),
              GestureDetector(
                onTap: _valid ? _save : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                  decoration: BoxDecoration(
                    gradient: _valid ? const LinearGradient(colors: [AppTheme.accent, AppTheme.accentLight]) : null,
                    color: _valid ? null : AppTheme.surfaceHigh,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Text('Salvar', style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w700,
                    color: _valid ? Colors.white : AppTheme.textFaint,
                  )),
                ),
              ),
            ]),
          ),
        ),

        Expanded(child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 80),
          children: [
            // ── Icon picker
            _lbl('Ícone'),
            SizedBox(
              height: 54,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _icons.length,
                itemBuilder: (_, i) {
                  final ic = _icons[i]; final sel = _icon == ic;
                  return GestureDetector(
                    onTap: () => setState(() => _icon = ic),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 120),
                      width: 48, height: 48, margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        color: sel ? AppTheme.accent.withOpacity(0.2) : AppTheme.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: sel ? AppTheme.accent : AppTheme.border, width: sel ? 2 : 1),
                      ),
                      alignment: Alignment.center,
                      child: Text(ic, style: const TextStyle(fontSize: 22)),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),

            // ── Name
            _lbl('Nome da atividade'),
            _tf(_nameCtrl, 'Ex: Correr 5km', onChanged: (_) => setState(() {})),
            const SizedBox(height: 16),

            // ── Description
            _lbl('Descrição (opcional)'),
            _tf(_descCtrl, 'Detalhes...', maxLines: 2),
            const SizedBox(height: 20),

            // ── Category
            _lbl('Categoria'),
            Wrap(
              spacing: 8, runSpacing: 8,
              children: categories.map((cat) {
                final sel = _categoryId == cat.id;
                final color = Color(cat.colorValue);
                return GestureDetector(
                  onTap: () => setState(() => _categoryId = cat.id),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 120),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    decoration: BoxDecoration(
                      color: sel ? color.withOpacity(0.18) : AppTheme.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: sel ? color : AppTheme.border, width: sel ? 1.5 : 1),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text(cat.emoji, style: const TextStyle(fontSize: 14)),
                      const SizedBox(width: 6),
                      Text(cat.label, style: TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600,
                        color: sel ? color : AppTheme.textSecondary,
                      )),
                    ]),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // ── Days
            _lbl('Dias da semana'),
            _DayPicker(
              selected: _weekDays,
              onToggle: (d) => setState(() {
                if (_weekDays.contains(d)) _weekDays.remove(d); else _weekDays.add(d);
                if (_weeklyGoal > _maxGoal) _weeklyGoal = _maxGoal;
              }),
            ),
            const SizedBox(height: 20),

            // ── Weekly goal
            _lbl('Meta semanal — $_weeklyGoal× por semana'),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: AppTheme.accent,
                  inactiveTrackColor: AppTheme.border,
                  thumbColor: AppTheme.accent,
                  overlayColor: AppTheme.accent.withOpacity(0.15),
                  trackHeight: 4,
                ),
                child: Slider(
                  value: _weeklyGoal.clamp(1, _maxGoal).toDouble(),
                  min: 1, max: _maxGoal.toDouble(),
                  divisions: (_maxGoal - 1).clamp(1, 6),
                  onChanged: (v) => setState(() => _weeklyGoal = v.round()),
                ),
              ),
              Row(children: [
                Wrap(spacing: 4, children: List.generate(_maxGoal, (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 100),
                  width: 20, height: 6,
                  decoration: BoxDecoration(
                    color: i < _weeklyGoal ? AppTheme.accent : AppTheme.surfaceHigh,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ))),
                const SizedBox(width: 10),
                Text('$_weeklyGoal×/sem', style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
              ]),
            ]),
            const SizedBox(height: 20),

            // ── Time + Duration
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _lbl('Horário'),
                GestureDetector(
                  onTap: () async {
                    final p = await showTimePicker(
                      context: context,
                      initialTime: _timeOfDay != null
                          ? TimeOfDay(
                              hour: int.parse(_timeOfDay!.split(':')[0]),
                              minute: int.parse(_timeOfDay!.split(':')[1]))
                          : TimeOfDay.now(),
                      builder: (ctx, child) => Theme(
                        data: ThemeData.dark().copyWith(
                          colorScheme: const ColorScheme.dark(primary: AppTheme.accent, surface: AppTheme.surfaceHigh)),
                        child: child!,
                      ),
                    );
                    if (p != null) setState(() =>
                        _timeOfDay = '${p.hour.toString().padLeft(2,'0')}:${p.minute.toString().padLeft(2,'0')}');
                  },
                  child: Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.border)),
                    child: Row(children: [
                      const Icon(Icons.schedule_rounded, color: AppTheme.accent, size: 18),
                      const SizedBox(width: 8),
                      Expanded(child: Text(_timeOfDay ?? 'Definir',
                          style: TextStyle(fontSize: 14, color: _timeOfDay != null ? AppTheme.textPrimary : AppTheme.textMuted))),
                      if (_timeOfDay != null)
                        GestureDetector(
                          onTap: () => setState(() => _timeOfDay = null),
                          child: const Icon(Icons.close_rounded, color: AppTheme.textMuted, size: 16),
                        ),
                    ]),
                  ),
                ),
              ])),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _lbl('Duração: $_targetMinutes min'),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.border)),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    _stepBtn(Icons.remove_rounded,
                        () => setState(() => _targetMinutes = (_targetMinutes - 5).clamp(5, 180))),
                    Text('$_targetMinutes min', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                    _stepBtn(Icons.add_rounded,
                        () => setState(() => _targetMinutes = (_targetMinutes + 5).clamp(5, 180))),
                  ]),
                ),
              ])),
            ]),
          ],
        )),
      ]),
    );
  }

  Widget _lbl(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(t, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
  );

  Widget _tf(TextEditingController c, String hint, {int maxLines = 1, ValueChanged<String>? onChanged}) =>
      Container(
        decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.border)),
        child: TextField(
          controller: c, maxLines: maxLines, onChanged: onChanged,
          style: const TextStyle(color: AppTheme.textPrimary, fontSize: 15),
          decoration: InputDecoration(hintText: hint, hintStyle: const TextStyle(color: AppTheme.textFaint),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13), border: InputBorder.none),
        ),
      );

  Widget _iconBtn(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 32, height: 32,
      decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(9), border: Border.all(color: AppTheme.border)),
      alignment: Alignment.center,
      child: Icon(icon, color: AppTheme.textSecondary, size: 17),
    ),
  );

  Widget _stepBtn(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 28, height: 28,
      decoration: BoxDecoration(color: AppTheme.surfaceHigh, borderRadius: BorderRadius.circular(8)),
      alignment: Alignment.center,
      child: Icon(icon, size: 16, color: AppTheme.textSecondary),
    ),
  );
}

// ─── Day picker ───────────────────────────────────────────────────────────────

class _DayPicker extends StatelessWidget {
  final List<int> selected;
  final ValueChanged<int> onToggle;
  const _DayPicker({required this.selected, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    const labels = ['Seg','Ter','Qua','Qui','Sex','Sáb','Dom'];
    return Row(children: List.generate(7, (i) {
      final day = i + 1;
      final sel = selected.contains(day);
      return Expanded(child: GestureDetector(
        onTap: () => onToggle(day),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            height: 44,
            decoration: BoxDecoration(
              color: sel ? AppTheme.accent.withOpacity(0.18) : AppTheme.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: sel ? AppTheme.accent : AppTheme.border, width: sel ? 1.5 : 1),
            ),
            alignment: Alignment.center,
            child: Text(labels[i][0], style: TextStyle(
              fontSize: 13, fontWeight: FontWeight.w800,
              color: sel ? AppTheme.accent : AppTheme.textMuted,
            )),
          ),
        ),
      ));
    }));
  }
}
