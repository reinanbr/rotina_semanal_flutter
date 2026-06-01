# 📅 Rotina Semanal — Flutter

App focado em **atividades semanais** com dias fixos, grade visual, sequências e resumo semanal.

## Arquitetura de telas

```
Telas principais (bottom nav)
├── 📅 Semana (WeekScreen)
│   ├── Aba: Hoje         → lista de atividades do dia selecionado
│   └── Aba: Grade semanal → grid atividades × dias
│       └── → toca atividade → ActivityDetailScreen
│               ├── Streak atual / taxa mês / total
│               ├── Histórico da semana (toggle por dia)
│               ├── Heatmap 10 semanas
│               └── Card de meta semanal
│
├── 📊 Estatísticas (StatsScreen)
│   ├── Toggle: 4 semanas / 12 meses
│   ├── Cards resumo (concluídas, taxa, melhor sequência)
│   ├── Gráfico de barras animado
│   ├── Ranking de atividades com barras de progresso
│   └── → Resumo da semana passada → WeeklySummaryScreen
│           ├── Score geral (RateRing) + delta vs semana anterior
│           ├── Melhor / pior atividade
│           ├── Gráfico por dia da semana
│           └── Breakdown de todas as atividades
│
└── ⚙️ Configurar (ConfigScreen)
    ├── Lista de atividades ativas (com sequência inline)
    ├── Lista de atividades pausadas
    └── → Nova / editar → ActivityEditorScreen
            ├── Seletor de ícone (scroll horizontal, 30 emojis)
            ├── Nome + descrição
            ├── Categoria (6 opções com cor)
            ├── Seletor de dias da semana (toggle individual)
            ├── Meta semanal (slider visual com indicadores)
            ├── Horário (time picker nativo)
            └── Duração (+/- stepper)
```

## Estrutura de arquivos

```
lib/
├── main.dart                         ← app entry + AppShell + BottomNav
├── theme/
│   └── app_theme.dart                ← cores, tema, helpers
├── models/
│   └── activity.dart                 ← Activity model + DateKey + samples
├── services/
│   └── storage_service.dart          ← JSON in-memory (swap por shared_prefs)
├── widgets/
│   └── shared_widgets.dart           ← SectionLabel, PillBadge, DayChips, RateRing,
│                                        AnimatedBar, ActivityIcon, StatCard, SurfaceCard
└── screens/
    ├── week_screen.dart              ← tira de dias, aba hoje, aba grade
    ├── activity_detail_screen.dart   ← detalhe / streak / heatmap
    ├── stats_screen.dart             ← gráficos + ranking
    ├── weekly_summary_screen.dart    ← resumo semanal detalhado
    ├── config_screen.dart            ← lista e gestão de atividades
    └── activity_editor_screen.dart   ← criar / editar atividade
```

## Como rodar

```bash
# 1. Criar projeto Flutter novo
flutter create rotina_semanal
cd rotina_semanal

# 2. Substituir lib/ e pubspec.yaml pelos arquivos fornecidos

# 3. Instalar dependências
flutter pub get

# 4. Rodar
flutter run
```

## Diferenciais vs app anterior

| Feature | App anterior | Rotina Semanal |
|---|---|---|
| Foco | Dia a dia | Semana completa |
| Grade semanal | ✗ | ✅ (aba dedicada) |
| Navegação entre semanas | ✗ | ✅ (< >) |
| Meta semanal (N×/sem) | ✗ | ✅ (slider visual) |
| Heatmap histórico | ✗ | ✅ (10 semanas) |
| Sequência por atividade | ✗ | ✅ (streak atual + recorde) |
| Resumo semanal | ✗ | ✅ (tela dedicada) |
| Detalhe por atividade | ✗ | ✅ (tela dedicada) |
| Editor | Bottom sheet | Tela completa |
| Sub-telas | 0 | 3 (detalhe, editor, resumo) |
