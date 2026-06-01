import 'package:flutter/material.dart';
import '../main.dart';
import '../models/activity.dart';
import '../theme/app_theme.dart';
import 'weekly_summary_screen.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});
  @override State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  int _period = 0;

  @override
  Widget build(BuildContext context) {
    final store  = StoreScope.of(context);
    final active = store.active;
    final now    = DateTime.now();

    final barData = _buildBarData(active, now);
    final pStart  = _period==0 ? _weekStart(now).subtract(const Duration(days:21)) : DateTime(now.year,now.month-11,1);
    int ts=0,tc=0;
    for (final a in active) { final s=a.statsForRange(pStart,now); ts+=s.scheduled; tc+=s.completed; }
    final overall    = ts==0?0.0:tc/ts;
    final bestStreak = active.isEmpty?0:active.map((a)=>a.currentStreak).reduce((a,b)=>a>b?a:b);
    final sorted     = [...active]..sort((a,b)=>b.completionRate(pStart,now).compareTo(a.completionRate(pStart,now)));
    final prevWs     = _weekStart(now).subtract(const Duration(days:7));

    return CustomScrollView(physics:const BouncingScrollPhysics(), slivers:[
      SliverToBoxAdapter(child:Padding(padding:EdgeInsets.fromLTRB(20,MediaQuery.of(context).padding.top+20,20,16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Text('Estatísticas',style:TextStyle(fontSize:30,fontWeight:FontWeight.w800,color:AppTheme.textPrimary,letterSpacing:-0.5)),
        const Text('Seu progresso ao longo do tempo',style:TextStyle(fontSize:13,color:AppTheme.textMuted)),
      ]))),

      SliverToBoxAdapter(child:Padding(padding:const EdgeInsets.fromLTRB(20,0,20,16),child:_ToggleBar(
        selected:_period, onSelect:(i)=>setState(()=>_period=i),
        tabs:const ['4 Semanas','12 Meses'],
      ))),

      SliverToBoxAdapter(child:Padding(padding:const EdgeInsets.fromLTRB(16,0,16,16),child:Row(children:[
        _StatCard('$tc','concluídas',AppTheme.success,'✅'),
        const SizedBox(width:8),
        _StatCard('${(overall*100).round()}%','taxa geral',_rc(overall),'📈'),
        const SizedBox(width:8),
        _StatCard('$bestStreak','melhor sequência',AppTheme.accent,'🔥'),
      ]))),

      SliverToBoxAdapter(child:Padding(padding:const EdgeInsets.fromLTRB(16,0,16,16),child:_BarChart(data:barData))),

      if (active.isNotEmpty)
        SliverToBoxAdapter(child:Padding(padding:const EdgeInsets.fromLTRB(16,0,16,16),child:Container(
          padding:const EdgeInsets.all(20),
          decoration:BoxDecoration(color:AppTheme.surface,borderRadius:BorderRadius.circular(20),border:Border.all(color:AppTheme.border)),
          child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            const Text('Por atividade',style:TextStyle(fontSize:15,fontWeight:FontWeight.w600,color:AppTheme.textPrimary)),
            const SizedBox(height:4),
            const Text('Taxa de conclusão no período',style:TextStyle(fontSize:12,color:AppTheme.textMuted)),
            const SizedBox(height:16),
            ...sorted.asMap().entries.map((e){
              final a=e.value; final idx=e.key;
              final cat   = store.categoryFor(a.categoryId);
              final cc    = Color(cat.colorValue);
              final stats = a.statsForRange(pStart,now);
              final rate  = a.completionRate(pStart,now);
              return Padding(padding:const EdgeInsets.only(bottom:14),child:Row(children:[
                Text('${idx+1}',style:const TextStyle(fontSize:13,fontWeight:FontWeight.w700,color:AppTheme.textMuted),),
                const SizedBox(width:8),
                Container(width:36,height:36,decoration:BoxDecoration(color:cc.withOpacity(0.15),borderRadius:BorderRadius.circular(10)),alignment:Alignment.center,child:Text(a.icon,style:const TextStyle(fontSize:16))),
                const SizedBox(width:10),
                Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                  Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
                    Text(a.name,style:const TextStyle(fontSize:13,fontWeight:FontWeight.w600,color:AppTheme.textPrimary)),
                    Text('${stats.completed}/${stats.scheduled}',style:const TextStyle(fontSize:11,color:AppTheme.textMuted)),
                  ]),
                  const SizedBox(height:5),
                  ClipRRect(borderRadius:BorderRadius.circular(4),child:LinearProgressIndicator(value:rate,minHeight:4,backgroundColor:AppTheme.surfaceHigh,valueColor:AlwaysStoppedAnimation(cc))),
                ])),
                const SizedBox(width:10),
                Text('${(rate*100).round()}%',style:TextStyle(fontSize:13,fontWeight:FontWeight.w800,color:_rc(rate))),
              ]));
            }),
          ]),
        ))),

      SliverToBoxAdapter(child:Padding(padding:const EdgeInsets.fromLTRB(16,0,16,16),child:GestureDetector(
        onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>WeeklySummaryScreen(activities:active,weekStart:prevWs))),
        child:Container(
          padding:const EdgeInsets.all(16),
          decoration:BoxDecoration(
            gradient:LinearGradient(colors:[AppTheme.accent.withOpacity(0.18),AppTheme.accentLight.withOpacity(0.06)],begin:Alignment.topLeft,end:Alignment.bottomRight),
            borderRadius:BorderRadius.circular(16),
            border:Border.all(color:AppTheme.accent.withOpacity(0.3)),
          ),
          child:Row(children:[
            Container(width:40,height:40,decoration:BoxDecoration(color:AppTheme.accent.withOpacity(0.2),borderRadius:BorderRadius.circular(11)),alignment:Alignment.center,child:const Text('📋',style:TextStyle(fontSize:20))),
            const SizedBox(width:12),
            const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text('Resumo da semana passada',style:TextStyle(fontSize:14,fontWeight:FontWeight.w700,color:AppTheme.textPrimary)),
              Text('Ver análise completa',style:TextStyle(fontSize:12,color:AppTheme.textMuted)),
            ])),
            const Icon(Icons.arrow_forward_ios_rounded,size:14,color:AppTheme.accent),
          ]),
        ),
      ))),

      const SliverPadding(padding:EdgeInsets.only(bottom:100)),
    ]);
  }

  List<({String label,int scheduled,int completed})> _buildBarData(List<Activity> active, DateTime now) {
    if (_period==0) {
      return List.generate(4,(i){
        final offset=3-i;
        final ws=_weekStart(now).subtract(Duration(days:offset*7));
        final we=ws.add(const Duration(days:6));
        int s=0,c=0;
        for(final a in active){final st=a.statsForRange(ws,we);s+=st.scheduled;c+=st.completed;}
        return (label:'S${i+1}',scheduled:s,completed:c);
      });
    }
    const months=['Jan','Fev','Mar','Abr','Mai','Jun','Jul','Ago','Set','Out','Nov','Dez'];
    return List.generate(12,(i){
      final m=DateTime(now.year,now.month-(11-i),1);
      final me=DateTime(m.year,m.month+1,0);
      int s=0,c=0;
      for(final a in active){final st=a.statsForRange(m,me);s+=st.scheduled;c+=st.completed;}
      return (label:months[m.month-1],scheduled:s,completed:c);
    });
  }

  DateTime _weekStart(DateTime d) => d.subtract(Duration(days:d.weekday-1));
  Color _rc(double r) => r>=0.8?AppTheme.success:r>=0.5?AppTheme.warning:r>0?AppTheme.danger:AppTheme.textFaint;
}

class _StatCard extends StatelessWidget {
  final String value,label,icon; final Color color;
  const _StatCard(this.value,this.label,this.color,this.icon);
  @override Widget build(BuildContext ctx) => Expanded(child:Container(
    padding:const EdgeInsets.all(14),
    decoration:BoxDecoration(color:AppTheme.surface,borderRadius:BorderRadius.circular(14),border:Border.all(color:AppTheme.border)),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(icon,style:const TextStyle(fontSize:18)),const SizedBox(height:6),
      Text(value,style:TextStyle(fontSize:22,fontWeight:FontWeight.w800,color:color,letterSpacing:-0.5)),
      Text(label,style:const TextStyle(fontSize:11,color:AppTheme.textMuted)),
    ]),
  ));
}

class _ToggleBar extends StatelessWidget {
  final List<String> tabs; final int selected; final ValueChanged<int> onSelect;
  const _ToggleBar({required this.tabs,required this.selected,required this.onSelect});
  @override Widget build(BuildContext ctx) => Container(
    height:40,padding:const EdgeInsets.all(3),
    decoration:BoxDecoration(color:AppTheme.surface,borderRadius:BorderRadius.circular(11),border:Border.all(color:AppTheme.border)),
    child:Row(children:List.generate(tabs.length,(i)=>Expanded(child:GestureDetector(
      onTap:()=>onSelect(i),
      child:AnimatedContainer(duration:const Duration(milliseconds:180),
        decoration:BoxDecoration(color:selected==i?AppTheme.accent:Colors.transparent,borderRadius:BorderRadius.circular(8)),
        alignment:Alignment.center,
        child:Text(tabs[i],style:TextStyle(fontSize:13,fontWeight:FontWeight.w700,color:selected==i?Colors.white:AppTheme.textMuted)),
      ),
    )))),
  );
}

class _BarChart extends StatelessWidget {
  final List<({String label,int scheduled,int completed})> data;
  const _BarChart({required this.data});

  Color _rc(double r) => r>=0.8?AppTheme.success:r>=0.5?AppTheme.warning:r>0?AppTheme.danger:AppTheme.border;

  @override Widget build(BuildContext ctx) {
    final maxVal=data.fold(0,(m,d)=>d.scheduled>m?d.scheduled:m);
    return Container(
      padding:const EdgeInsets.all(20),
      decoration:BoxDecoration(color:AppTheme.surface,borderRadius:BorderRadius.circular(20),border:Border.all(color:AppTheme.border)),
      child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Text('Atividades por período',style:TextStyle(fontSize:15,fontWeight:FontWeight.w600,color:AppTheme.textPrimary)),
        const Text('Agendado vs concluído',style:TextStyle(fontSize:12,color:AppTheme.textMuted)),
        const SizedBox(height:20),
        SizedBox(height:140,child:Row(crossAxisAlignment:CrossAxisAlignment.end,children:data.map((d){
          final rate=d.scheduled==0?0.0:d.completed/d.scheduled;
          final totalH=maxVal==0?0.0:(d.scheduled/maxVal)*110;
          final doneH =maxVal==0?0.0:(d.completed/maxVal)*110;
          final color=_rc(rate);
          return Expanded(child:Padding(padding:const EdgeInsets.symmetric(horizontal:3),child:Column(mainAxisAlignment:MainAxisAlignment.end,children:[
            SizedBox(height:110,child:Stack(alignment:Alignment.bottomCenter,children:[
              Container(height:totalH,decoration:BoxDecoration(color:AppTheme.surfaceHigh,borderRadius:BorderRadius.circular(4))),
              Container(height:doneH,decoration:BoxDecoration(color:color,borderRadius:BorderRadius.circular(4))),
            ])),
            const SizedBox(height:5),
            Text(d.label,style:const TextStyle(fontSize:9,color:AppTheme.textMuted,fontWeight:FontWeight.w600)),
            if (d.scheduled>0) Text('${(rate*100).round()}%',style:TextStyle(fontSize:8,color:color,fontWeight:FontWeight.w700))
            else const SizedBox(height:11),
          ])));
        }).toList())),
        const SizedBox(height:12),
        Row(children:[
          _leg(AppTheme.surfaceHigh,'Agendado'),
          const SizedBox(width:16),
          _leg(AppTheme.success,'Concluído'),
        ]),
      ]),
    );
  }
  Widget _leg(Color c,String l) => Row(children:[Container(width:10,height:10,decoration:BoxDecoration(color:c,borderRadius:BorderRadius.circular(3))),const SizedBox(width:6),Text(l,style:const TextStyle(fontSize:11,color:AppTheme.textMuted))]);
}
