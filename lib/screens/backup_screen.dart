import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../main.dart';
import '../theme/app_theme.dart';

class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key});

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  final TextEditingController _importCtrl = TextEditingController();
  bool _showImportField = false;
  String? _lastMessage;
  bool _isSuccess = false;

  @override
  void dispose() { _importCtrl.dispose(); super.dispose(); }

  void _showMsg(String msg, {bool success = true}) {
    setState(() { _lastMessage = msg; _isSuccess = success; });
  }

  // ─── Export (copy to clipboard) ─────────────────────────────────────────

  Future<void> _exportToClipboard() async {
    final store = StoreScope.of(context);
    final json  = store.exportJson();
    await Clipboard.setData(ClipboardData(text: json));
    _showMsg('✅ JSON copiado para a área de transferência!');
  }

  // ─── Import from clipboard ──────────────────────────────────────────────

  Future<void> _importFromClipboard({bool merge = false}) async {
    final data = await Clipboard.getData('text/plain');
    if (data?.text == null || data!.text!.isEmpty) {
      _showMsg('❌ Área de transferência vazia.', success: false);
      return;
    }
    final store = StoreScope.of(context);
    final err = merge
        ? store.mergeJson(data.text!)
        : store.importJson(data.text!);
    if (err == null) {
      _showMsg(merge ? '✅ Histórico mesclado com sucesso!' : '✅ Dados importados com sucesso!');
    } else {
      _showMsg('❌ $err', success: false);
    }
  }

  // ─── Import from text field ─────────────────────────────────────────────

  void _importFromField({bool merge = false}) {
    final raw = _importCtrl.text.trim();
    if (raw.isEmpty) { _showMsg('❌ Cole o JSON no campo abaixo.', success: false); return; }
    final store = StoreScope.of(context);
    final err   = merge ? store.mergeJson(raw) : store.importJson(raw);
    if (err == null) {
      _showMsg(merge ? '✅ Histórico mesclado!' : '✅ Importado com sucesso!');
      _importCtrl.clear();
      setState(() => _showImportField = false);
    } else {
      _showMsg('❌ $err', success: false);
    }
  }

  // ─── Reset ──────────────────────────────────────────────────────────────

  void _resetToDefaults() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surfaceHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Resetar tudo?', style: TextStyle(color: AppTheme.textPrimary)),
        content: const Text(
          'Isso apagará todas as atividades e todo o histórico. Esta ação não pode ser desfeita.',
          style: TextStyle(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar', style: TextStyle(color: AppTheme.textMuted))),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              StoreScope.of(context).resetToDefaults();
              _showMsg('✅ Dados resetados para o padrão.');
            },
            child: const Text('Resetar', style: TextStyle(color: AppTheme.danger, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final actCount = store.activities.length;
    final catCount = store.categories.length;

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: Column(children: [
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 32, height: 32,
                  decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(9), border: Border.all(color: AppTheme.border)),
                  alignment: Alignment.center,
                  child: const Icon(Icons.arrow_back_ios_new_rounded, color: AppTheme.textSecondary, size: 15),
                ),
              ),
              const SizedBox(width: 12),
              const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Backup & Restauração', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
                Text('Exporte e importe seus dados', style: TextStyle(fontSize: 12, color: AppTheme.textMuted)),
              ]),
            ]),
          ),
        ),

        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 60),
            children: [

              // Status banner
              if (_lastMessage != null)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: (_isSuccess ? AppTheme.success : AppTheme.danger).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: (_isSuccess ? AppTheme.success : AppTheme.danger).withOpacity(0.3)),
                  ),
                  child: Text(_lastMessage!,
                      style: TextStyle(
                          color: _isSuccess ? AppTheme.success : AppTheme.danger,
                          fontWeight: FontWeight.w600, fontSize: 13)),
                ),

              // Summary card
              _SectionCard(
                icon: '📊',
                title: 'Resumo atual',
                child: Row(children: [
                  _StatPill('$actCount', 'atividades'),
                  const SizedBox(width: 10),
                  _StatPill('$catCount', 'categorias'),
                  const SizedBox(width: 10),
                  _StatPill(
                    '${store.activities.fold(0, (s, a) => s + a.completions.values.where((v) => v).length)}',
                    'registros',
                  ),
                ]),
              ),
              const SizedBox(height: 12),

              // Export section
              _SectionCard(
                icon: '📤',
                title: 'Exportar',
                subtitle: 'Salva todas as atividades, categorias e histórico em formato JSON',
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  _ActionBtn(
                    label: 'Copiar JSON para área de transferência',
                    icon: Icons.copy_rounded,
                    color: AppTheme.accent,
                    onTap: _exportToClipboard,
                  ),
                  const SizedBox(height: 8),
                  _ActionBtn(
                    label: 'Ver JSON (prévia)',
                    icon: Icons.code_rounded,
                    color: AppTheme.textMuted,
                    onTap: () => _showJsonPreview(store.exportJson()),
                  ),
                ]),
              ),
              const SizedBox(height: 12),

              // Import section
              _SectionCard(
                icon: '📥',
                title: 'Importar',
                subtitle: 'Restaura dados a partir de um JSON exportado anteriormente',
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  _ActionBtn(
                    label: 'Importar da área de transferência',
                    icon: Icons.paste_rounded,
                    color: AppTheme.success,
                    onTap: () => _importFromClipboard(merge: false),
                  ),
                  const SizedBox(height: 8),
                  _ActionBtn(
                    label: 'Mesclar histórico da área de transferência',
                    icon: Icons.merge_rounded,
                    color: AppTheme.warning,
                    onTap: () => _importFromClipboard(merge: true),
                  ),
                  const SizedBox(height: 8),
                  _ActionBtn(
                    label: _showImportField ? 'Cancelar campo manual' : 'Colar JSON manualmente',
                    icon: _showImportField ? Icons.close_rounded : Icons.edit_rounded,
                    color: AppTheme.textSecondary,
                    onTap: () => setState(() => _showImportField = !_showImportField),
                  ),
                  if (_showImportField) ...[
                    const SizedBox(height: 12),
                    Container(
                      height: 160,
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceHigh,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: TextField(
                        controller: _importCtrl,
                        maxLines: null,
                        expands: true,
                        style: const TextStyle(color: AppTheme.textPrimary, fontSize: 12, fontFamily: 'monospace'),
                        decoration: const InputDecoration(
                          hintText: 'Cole o JSON aqui...',
                          hintStyle: TextStyle(color: AppTheme.textFaint),
                          contentPadding: EdgeInsets.all(12),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(children: [
                      Expanded(
                        child: _ActionBtn(
                          label: 'Substituir tudo',
                          icon: Icons.restore_rounded,
                          color: AppTheme.danger,
                          onTap: () => _importFromField(merge: false),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ActionBtn(
                          label: 'Mesclar',
                          icon: Icons.merge_rounded,
                          color: AppTheme.warning,
                          onTap: () => _importFromField(merge: true),
                        ),
                      ),
                    ]),
                  ],
                ]),
              ),
              const SizedBox(height: 12),

              // Danger zone
              _SectionCard(
                icon: '⚠️',
                title: 'Zona de risco',
                child: _ActionBtn(
                  label: 'Resetar para dados padrão',
                  icon: Icons.delete_forever_rounded,
                  color: AppTheme.danger,
                  onTap: _resetToDefaults,
                ),
              ),

              const SizedBox(height: 20),
              // Format reference
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Formato JSON', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
                  const SizedBox(height: 8),
                  const Text(
                    '{ "version": 2, "exportedAt": "...",\n  "categories": [...],\n  "activities": [...] }',
                    style: TextStyle(fontSize: 11, color: AppTheme.textMuted, fontFamily: 'monospace', height: 1.5),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'O JSON é compatível com versões anteriores (v1 sem categorias também funciona).',
                    style: TextStyle(fontSize: 11, color: AppTheme.textFaint),
                  ),
                ]),
              ),
            ],
          ),
        ),
      ]),
    );
  }

  void _showJsonPreview(String json) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: const BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          Container(width: 36, height: 4, decoration: BoxDecoration(color: AppTheme.border, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 16),
          Row(children: [
            const Expanded(child: Text('Prévia JSON', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary))),
            TextButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: json));
                if (mounted) Navigator.pop(context);
                _showMsg('✅ Copiado!');
              },
              icon: const Icon(Icons.copy_rounded, size: 16, color: AppTheme.accent),
              label: const Text('Copiar', style: TextStyle(color: AppTheme.accent)),
            ),
          ]),
          const SizedBox(height: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppTheme.surfaceHigh, borderRadius: BorderRadius.circular(12)),
              child: SingleChildScrollView(
                child: Text(json, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary, fontFamily: 'monospace', height: 1.5)),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

// ─── Sub-widgets ─────────────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  final String icon;
  final String title;
  final String? subtitle;
  final Widget child;
  const _SectionCard({required this.icon, required this.title, this.subtitle, required this.child});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.border)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Text(icon, style: const TextStyle(fontSize: 18)),
        const SizedBox(width: 8),
        Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
      ]),
      if (subtitle != null) ...[
        const SizedBox(height: 4),
        Text(subtitle!, style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
      ],
      const SizedBox(height: 14),
      child,
    ]),
  );
}

class _ActionBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _ActionBtn({required this.label, required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 10),
        Expanded(child: Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color))),
      ]),
    ),
  );
}

class _StatPill extends StatelessWidget {
  final String value;
  final String label;
  const _StatPill(this.value, this.label);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(color: AppTheme.surfaceHigh, borderRadius: BorderRadius.circular(10)),
    child: Column(children: [
      Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.accent)),
      Text(label,  style: const TextStyle(fontSize: 10, color: AppTheme.textMuted)),
    ]),
  );
}
