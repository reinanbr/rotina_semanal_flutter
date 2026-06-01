import 'package:flutter/material.dart';
import '../main.dart';
import '../models/category.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';

class CategoryEditorScreen extends StatefulWidget {
  final AppCategory? existing;
  const CategoryEditorScreen({super.key, this.existing});

  @override
  State<CategoryEditorScreen> createState() => _CategoryEditorScreenState();
}

class _CategoryEditorScreenState extends State<CategoryEditorScreen> {
  late TextEditingController _labelCtrl;
  late String _emoji;
  late Color _color;

  static const _emojis = [
    '💪','💼','📚','🎮','👥','✨','🏃','🧘','📖','💻',
    '🎹','🎸','🎨','🌿','☕','🏊','🚴','🧩','🎯','🌙',
    '🍳','🛒','📷','🌅','🐶','💊','🏋️','🎭','🧹','🎁',
  ];

  static const _palette = [
    Color(0xFF4ADE80), Color(0xFF60A5FA), Color(0xFFFBBF24),
    Color(0xFFF472B6), Color(0xFFA78BFA), Color(0xFF34D399),
    Color(0xFFF87171), Color(0xFF38BDF8), Color(0xFFFB923C),
    Color(0xFFE879F9), Color(0xFF4ADE80), Color(0xFF818CF8),
    Color(0xFFFF6B6B), Color(0xFF4ECDC4), Color(0xFFFFE66D),
    Color(0xFF6BCB77), Color(0xFF4D96FF), Color(0xFFFF9F1C),
  ];

  @override
  void initState() {
    super.initState();
    _labelCtrl = TextEditingController(text: widget.existing?.label ?? '');
    _emoji     = widget.existing?.emoji ?? '✨';
    _color     = widget.existing != null
        ? Color(widget.existing!.colorValue)
        : _palette.first;
  }

  @override
  void dispose() { _labelCtrl.dispose(); super.dispose(); }

  bool get _valid => _labelCtrl.text.trim().isNotEmpty;

  void _save() {
    if (!_valid) return;
    final store = StoreScope.of(context);
    final cat = AppCategory(
      id: widget.existing?.id ?? 'cat_${DateTime.now().millisecondsSinceEpoch}',
      label: _labelCtrl.text.trim(),
      emoji: _emoji,
      colorValue: _color.value,
      isBuiltIn: widget.existing?.isBuiltIn ?? false,
    );
    store.upsertCategory(cat);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: Column(children: [
        // ── Top bar
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(children: [
              _CloseBtn(onTap: () => Navigator.pop(context)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  widget.existing != null ? 'Editar categoria' : 'Nova categoria',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                ),
              ),
              GestureDetector(
                onTap: _valid ? _save : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                  decoration: BoxDecoration(
                    color: _valid ? AppTheme.accent : AppTheme.surfaceHigh,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Text('Salvar',
                      style: TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w700,
                        color: _valid ? Colors.white : AppTheme.textFaint,
                      )),
                ),
              ),
            ]),
          ),
        ),

        // ── Body
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 60),
            children: [
              // Preview chip
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: _color.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _color.withOpacity(0.4)),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(_emoji, style: const TextStyle(fontSize: 22)),
                    const SizedBox(width: 10),
                    Text(
                      _labelCtrl.text.isEmpty ? 'Prévia' : _labelCtrl.text,
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _color),
                    ),
                  ]),
                ),
              ),
              const SizedBox(height: 28),

              // Name field
              _EditorLabel('Nome'),
              _TextField(_labelCtrl, 'Ex: Fitness', onChanged: (_) => setState(() {})),
              const SizedBox(height: 24),

              // Emoji picker
              _EditorLabel('Ícone'),
              Wrap(
                spacing: 8, runSpacing: 8,
                children: _emojis.map((e) {
                  final sel = _emoji == e;
                  return GestureDetector(
                    onTap: () => setState(() => _emoji = e),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 120),
                      width: 46, height: 46,
                      decoration: BoxDecoration(
                        color: sel ? AppTheme.accent.withOpacity(0.2) : AppTheme.surface,
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(
                          color: sel ? AppTheme.accent : AppTheme.border,
                          width: sel ? 2 : 1,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(e, style: const TextStyle(fontSize: 20)),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // Color palette
              _EditorLabel('Cor'),
              Wrap(
                spacing: 10, runSpacing: 10,
                children: _palette.map((c) {
                  final sel = _color.value == c.value;
                  return GestureDetector(
                    onTap: () => setState(() => _color = c),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 120),
                      width: 36, height: 36,
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: sel
                            ? Border.all(color: Colors.white, width: 3)
                            : null,
                        boxShadow: sel
                            ? [BoxShadow(color: c.withOpacity(0.6), blurRadius: 8)]
                            : null,
                      ),
                      child: sel
                          ? const Icon(Icons.check_rounded, color: Colors.white, size: 16)
                          : null,
                    ),
                  );
                }).toList(),
              ),

              if (widget.existing?.isBuiltIn == true) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.warning.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.warning.withOpacity(0.3)),
                  ),
                  child: Row(children: [
                    const Icon(Icons.info_outline_rounded, color: AppTheme.warning, size: 16),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Esta é uma categoria padrão. Você pode editar o nome, ícone e cor, mas não pode excluí-la.',
                        style: TextStyle(fontSize: 12, color: AppTheme.warning),
                      ),
                    ),
                  ]),
                ),
              ],
            ],
          ),
        ),
      ]),
    );
  }
}

// ─── Categories list screen ───────────────────────────────────────────────────

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final cats  = store.categories;

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: Column(children: [
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(children: [
              _BackBtn(onTap: () => Navigator.pop(context)),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Categorias', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
                  Text('Edite ou crie categorias', style: TextStyle(fontSize: 12, color: AppTheme.textMuted)),
                ]),
              ),
              GestureDetector(
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const CategoryEditorScreen())),
                child: Container(
                  width: 38, height: 38,
                  decoration: BoxDecoration(
                    color: AppTheme.accent,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(Icons.add, color: Colors.white, size: 20),
                ),
              ),
            ]),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 60),
            itemCount: cats.length,
            itemBuilder: (ctx, i) {
              final cat = cats[i];
              final color = Color(cat.colorValue);
              final usedBy = store.activities.where((a) => a.categoryId == cat.id).length;

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    leading: Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: Text(cat.emoji, style: const TextStyle(fontSize: 20)),
                    ),
                    title: Text(cat.label,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                    subtitle: Text(
                      '$usedBy atividade${usedBy != 1 ? 's' : ''}',
                      style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                    ),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      Container(
                        width: 12, height: 12,
                        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 8),
                      PopupMenuButton<String>(
                        color: AppTheme.surfaceHigh,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        icon: const Icon(Icons.more_vert_rounded, color: AppTheme.textMuted, size: 20),
                        onSelected: (v) {
                          if (v == 'edit') {
                            Navigator.push(context, MaterialPageRoute(
                                builder: (_) => CategoryEditorScreen(existing: cat)));
                          } else if (v == 'delete') {
                            _confirmDelete(ctx, store, cat);
                          }
                        },
                        itemBuilder: (_) => [
                          const PopupMenuItem(value: 'edit', child: _MenuRow(icon: Icons.edit_rounded, label: 'Editar', color: AppTheme.textSecondary)),
                          if (!cat.isBuiltIn)
                            const PopupMenuItem(value: 'delete', child: _MenuRow(icon: Icons.delete_rounded, label: 'Excluir', color: AppTheme.danger)),
                        ],
                      ),
                    ]),
                  ),
                ),
              );
            },
          ),
        ),
      ]),
    );
  }

  void _confirmDelete(BuildContext ctx, store, AppCategory cat) {
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surfaceHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Excluir categoria?', style: TextStyle(color: AppTheme.textPrimary)),
        content: Text(
          'As atividades em "${cat.label}" serão movidas para "Pessoal".',
          style: const TextStyle(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar', style: TextStyle(color: AppTheme.textMuted))),
          TextButton(
            onPressed: () { Navigator.pop(ctx); store.deleteCategory(cat.id); },
            child: const Text('Excluir', style: TextStyle(color: AppTheme.danger, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

// ─── Helpers ─────────────────────────────────────────────────────────────────

class _EditorLabel extends StatelessWidget {
  final String text;
  const _EditorLabel(this.text);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
  );
}

class _TextField extends StatelessWidget {
  final TextEditingController ctrl;
  final String hint;
  final ValueChanged<String>? onChanged;
  const _TextField(this.ctrl, this.hint, {this.onChanged});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.border)),
    child: TextField(
      controller: ctrl,
      onChanged: onChanged,
      style: const TextStyle(color: AppTheme.textPrimary, fontSize: 15),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppTheme.textFaint),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        border: InputBorder.none,
      ),
    ),
  );
}

class _MenuRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _MenuRow({required this.icon, required this.label, required this.color});
  @override
  Widget build(BuildContext ctx) => Row(children: [
    Icon(icon, size: 16, color: color),
    const SizedBox(width: 10),
    Text(label, style: TextStyle(color: color)),
  ]);
}

class _CloseBtn extends StatelessWidget {
  final VoidCallback onTap;
  const _CloseBtn({required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 32, height: 32,
      decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(9), border: Border.all(color: AppTheme.border)),
      alignment: Alignment.center,
      child: const Icon(Icons.close_rounded, color: AppTheme.textSecondary, size: 17),
    ),
  );
}

class _BackBtn extends StatelessWidget {
  final VoidCallback onTap;
  const _BackBtn({required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 32, height: 32,
      decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(9), border: Border.all(color: AppTheme.border)),
      alignment: Alignment.center,
      child: const Icon(Icons.arrow_back_ios_new_rounded, color: AppTheme.textSecondary, size: 15),
    ),
  );
}
