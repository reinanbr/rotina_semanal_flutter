import 'package:flutter/material.dart';
import '../models/activity.dart';
import '../theme/app_theme.dart';

class WeeklySummaryScreen extends StatelessWidget {
  final List<Activity> activities;
  final DateTime weekStart;
  const WeeklySummaryScreen({super.key, required this.activities, required this.weekStart});

  DateTime get _weekEnd => weekStart.add(const Duration(days: 6));

  ({int scheduled, int completed}) _weekStats() {
    int s=0,c=0;
    for (final a in activities) { final st=a.statsForRange(weekStart,_weekEnd); s+=st.scheduled; c+=st.completed; }
    return (scheduled:s,completed:c);
  }

  Color _rc(double r) => r>=0.8?AppTheme.success:r>=0.5?AppTheme.warning:r>0?AppTheme.danger:AppTheme.textFaint;

  @override
  Widget build(BuildContext context) {
    const months=['Jan','Fev','Mar','Abr','Mai','Jun','Jul','Ago','Set','Out','Nov','Dez'];
    final ws=weekStart; final we=_weekEnd;
    final weekLabel = ws.month==we.month
        ? '${ws.day}–${we.day} de ${months[ws.month-1]}'
        : '${ws.day} ${months[ws.month-1]} – ${we.day} ${months[we.month-1]}';
    final stats   = _weekStats();
    final rate    = stats.scheduled==0?0.0:stats.completed/stats.scheduled;
    final prevWs  = weekStart.subtract(const Duration(days:7));
    final prevWe  = weekStart.subtract(const Duration(days:1));
    int ps=0,pc=0;
    for (final a in activities){ final s=a.statsForRange(prevWs,prevWe); ps+=s.scheduled; pc+=s.completed; }
    final prevRate = ps==0?0.0:pc/ps;
    final delta    = (rate-prevRate)*100;

    final withStats = activities
        .map((a)=>(a:a, r:a.completionRate(weekStart,_weekEnd), s:a.statsForRange(weekStart,_weekEnd)))
        .where((x)=>x.s.scheduled>0).toList()
      ..sort((a,b)=>b.r.compareTo(a.r));

    final best  = withStats.isNotEmpty ? withStats.first : null;
    final worst = withStats.length>1   ? withStats.last  : null;

    final dayStats = List.generate(7,(i){
      final day=weekStart.add(Duration(days:i));
      final sc=activities.where((a)=>a.isScheduledOn(day)).length;
      final dc=activities.where((a)=>a.isScheduledOn(day)&&a.isCompletedOn(day)).length;
      return (sched:sc,done:dc);
    });
    final maxDay=dayStats.fold(0,(m,d)=>d.sched>m?d.sched:m);
    const daylbls=['Seg','Ter','Qua','Qui','Sex','Sáb','Dom'];

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: CustomScrollView(physics:const BouncingScrollPhysics(), slivers:[
        SliverAppBar(
          backgroundColor:AppTheme.bg, pinned:true,
          leading:GestureDetector(onTap:()=>Navigator.pop(context),child:Container(margin:const EdgeInsets.all(8),decoration:BoxDecoration(color:AppTheme.surface,borderRadius:BorderRadius.circular(10),border:Border.all(color:AppTheme.border)),child:const Icon(Icons.arrow_back_ios_new_rounded,color:AppTheme.textSecondary,size:16))),
          title:const Text('Resumo semanal',style:TextStyle(fontSize:17,fontWeight:FontWeight.w700,color:AppTheme.textPrimary)),
        ),
        SliverPadding(padding:const EdgeInsets.fromLTRB(16,0,16,100),sliver:SliverList(delegate:SliverChildListDelegate([
          // Score card
          Container(
            padding:const EdgeInsets.all(20),
            decoration:BoxDecoration(
              gradient:LinearGradient(colors:[AppTheme.accent.withOpacity(0.18),AppTheme.accentLight.withOpacity(0.06)],begin:Alignment.topLeft,end:Alignment.bottomRight),
              borderRadius:BorderRadius.circular(20),border:Border.all(color:AppTheme.accent.withOpacity(0.3)),
            ),
            child:Column(children:[
              Text(weekLabel,style:const TextStyle(fontSize:12,color:AppTheme.textMuted)),
              const SizedBox(height:12),
              SizedBox(width:90,height:90,child:Stack(alignment:Alignment.center,children:[
                CircularProgressIndicator(value:rate,strokeWidth:7,backgroundColor:AppTheme.border,valueColor:AlwaysStoppedAnimation(_rc(rate))),
                Text('${(rate*100).round()}%',style:TextStyle(fontSize:18,fontWeight:FontWeight.w800,color:_rc(rate))),
              ])),
              const SizedBox(height:12),
              Text('${stats.completed} de ${stats.scheduled} atividades concluídas',style:const TextStyle(fontSize:13,color:AppTheme.textSecondary)),
              if (delta!=0)...[
                const SizedBox(height:8),
                Container(
                  padding:const EdgeInsets.symmetric(horizontal:12,vertical:5),
                  decoration:BoxDecoration(color:(delta>0?AppTheme.success:AppTheme.danger).withOpacity(0.15),borderRadius:BorderRadius.circular(20)),
                  child:Text('${delta>=0?'+':''}${delta.round()}% vs semana anterior',
                    style:TextStyle(fontSize:12,fontWeight:FontWeight.w700,color:delta>=0?AppTheme.success:AppTheme.danger)),
                ),
              ],
            ]),
          ),
          const SizedBox(height:12),

          // Best / worst
          if (best!=null) Row(children:[
            Expanded(child:_HighCard(a:best.a,rate:best.r,positive:true)),
            if (worst!=null)...[const SizedBox(width:10),Expanded(child:_HighCard(a:worst.a,rate:worst.r,positive:false))],
          ]),
          const SizedBox(height:12),

          // Day chart
          _Card(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            const Text('Por dia',style:TextStyle(fontSize:15,fontWeight:FontWeight.w700,color:AppTheme.textPrimary)),
            const SizedBox(height:16),
            Row(crossAxisAlignment:CrossAxisAlignment.end,children:List.generate(7,(i){
              final d=dayStats[i];
              final r=d.sched==0?0.0:d.done/d.sched;
              final h=maxDay==0?0.0:(d.sched/maxDay)*80;
              final dH=d.sched==0?0.0:(d.done/d.sched)*h;
              final col=_rc(r);
              return Expanded(child:Padding(padding:const EdgeInsets.symmetric(horizontal:3),child:Column(mainAxisAlignment:MainAxisAlignment.end,children:[
                if(d.sched>0) Text('${d.done}/${d.sched}',style:TextStyle(fontSize:8,color:col,fontWeight:FontWeight.w700))
                else const SizedBox(height:11),
                const SizedBox(height:3),
                SizedBox(height:80,child:Stack(alignment:Alignment.bottomCenter,children:[
                  Container(height:h,decoration:BoxDecoration(color:AppTheme.surfaceHigh,borderRadius:BorderRadius.circular(4))),
                  Container(height:dH,decoration:BoxDecoration(color:col,borderRadius:BorderRadius.circular(4))),
                ])),
                const SizedBox(height:5),
                Text(daylbls[i],style:const TextStyle(fontSize:9,color:AppTheme.textMuted,fontWeight:FontWeight.w500)),
              ])));
            })),
          ])),
          const SizedBox(height:12),

          // All activities
          if (withStats.isNotEmpty) _Card(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            const Text('Todas as atividades',style:TextStyle(fontSize:15,fontWeight:FontWeight.w700,color:AppTheme.textPrimary)),
            const SizedBox(height:14),
            ...withStats.map((x){
              return Padding(padding:const EdgeInsets.only(bottom:12),child:Row(children:[
                Container(width:34,height:34,decoration:BoxDecoration(color:AppTheme.surfaceHigh,borderRadius:BorderRadius.circular(10)),alignment:Alignment.center,child:Text(x.a.icon,style:const TextStyle(fontSize:16))),
                const SizedBox(width:10),
                Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                  Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
                    Text(x.a.name,style:const TextStyle(fontSize:13,fontWeight:FontWeight.w600,color:AppTheme.textPrimary)),
                    Text('${x.s.completed}/${x.s.scheduled}',style:const TextStyle(fontSize:11,color:AppTheme.textMuted)),
                  ]),
                  const SizedBox(height:4),
                  ClipRRect(borderRadius:BorderRadius.circular(4),child:LinearProgressIndicator(value:x.r,minHeight:4,backgroundColor:AppTheme.surfaceHigh,valueColor:AlwaysStoppedAnimation(AppTheme.accent))),
                ])),
                const SizedBox(width:10),
                Text('${(x.r*100).round()}%',style:TextStyle(fontSize:13,fontWeight:FontWeight.w800,color:_rc(x.r))),
              ]));
            }),
          ])),
        ]))),
      ]),
    );
  }
}

class _HighCard extends StatelessWidget {
  final Activity a; final double rate; final bool positive;
  const _HighCard({required this.a,required this.rate,required this.positive});
  @override Widget build(BuildContext ctx) {
    final c=positive?AppTheme.success:AppTheme.danger;
    return Container(
      padding:const EdgeInsets.all(14),
      decoration:BoxDecoration(color:c.withOpacity(0.07),borderRadius:BorderRadius.circular(14),border:Border.all(color:c.withOpacity(0.25))),
      child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(positive?'Melhor':'A melhorar',style:TextStyle(fontSize:10,fontWeight:FontWeight.w700,color:c,letterSpacing:0.5)),
        const SizedBox(height:8),
        Row(children:[
          Text(a.icon,style:const TextStyle(fontSize:18)),const SizedBox(width:8),
          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(a.name,style:const TextStyle(fontSize:13,fontWeight:FontWeight.w600,color:AppTheme.textPrimary)),
            Text('${(rate*100).round()}%',style:TextStyle(fontSize:12,fontWeight:FontWeight.w700,color:c)),
          ])),
        ]),
      ]),
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});
  @override Widget build(BuildContext ctx) => Container(
    padding:const EdgeInsets.all(16),
    decoration:BoxDecoration(color:AppTheme.surface,borderRadius:BorderRadius.circular(16),border:Border.all(color:AppTheme.border)),
    child:child,
  );
}
