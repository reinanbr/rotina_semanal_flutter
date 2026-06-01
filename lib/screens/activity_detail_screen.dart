import 'package:flutter/material.dart';
import '../main.dart';
import '../models/activity.dart';
import '../theme/app_theme.dart';

const _dayLabels = ['Seg','Ter','Qua','Qui','Sex','Sáb','Dom'];

class ActivityDetailScreen extends StatelessWidget {
  final String activityId;
  final DateTime weekStart;
  final void Function(String, DateTime) onToggle;

  const ActivityDetailScreen({super.key, required this.activityId, required this.weekStart, required this.onToggle});

  String _dk(DateTime d) => '${d.year}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';

  @override
  Widget build(BuildContext context) {
    final store    = StoreScope.of(context);
    final activity = store.findActivity(activityId);
    if (activity == null) { WidgetsBinding.instance.addPostFrameCallback((_) => Navigator.pop(context)); return const SizedBox.shrink(); }
    final cat      = store.categoryFor(activity.categoryId);
    final catColor = Color(cat.colorValue);
    final today    = DateTime.now();
    final monthStart = DateTime(today.year, today.month, 1);
    final monthRate  = activity.completionRate(monthStart, today);
    final totalDone  = activity.completions.values.where((v)=>v).length;
    final ws = weekStart; final we = weekStart.add(const Duration(days:6));
    final goalStats = activity.statsForRange(ws, we);
    final goalProgress = activity.weeklyGoal==0?0.0:(goalStats.completed/activity.weeklyGoal).clamp(0.0,1.0);
    final goalReached  = goalStats.completed>=activity.weeklyGoal;

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: CustomScrollView(physics:const BouncingScrollPhysics(), slivers:[
        SliverAppBar(
          backgroundColor: AppTheme.bg, pinned: true,
          leading: GestureDetector(onTap:()=>Navigator.pop(context),
            child: Container(margin:const EdgeInsets.all(8),decoration:BoxDecoration(color:AppTheme.surface,borderRadius:BorderRadius.circular(10),border:Border.all(color:AppTheme.border)),
              child:const Icon(Icons.arrow_back_ios_new_rounded,color:AppTheme.textSecondary,size:16))),
          title: Text(activity.name,style:const TextStyle(fontSize:17,fontWeight:FontWeight.w700,color:AppTheme.textPrimary)),
          actions:[Padding(padding:const EdgeInsets.only(right:16),child:Container(
            padding:const EdgeInsets.symmetric(horizontal:8,vertical:3),
            decoration:BoxDecoration(color:catColor.withOpacity(0.15),borderRadius:BorderRadius.circular(8),border:Border.all(color:catColor.withOpacity(0.3),width:0.5)),
            child:Text(cat.label,style:TextStyle(fontSize:11,fontWeight:FontWeight.w700,color:catColor))))],
        ),
        SliverPadding(padding:const EdgeInsets.all(16),sliver:SliverList(delegate:SliverChildListDelegate([
          // Header
          Row(children:[
            Container(width:56,height:56,decoration:BoxDecoration(color:catColor.withOpacity(0.15),borderRadius:BorderRadius.circular(16)),alignment:Alignment.center,child:Text(activity.icon,style:const TextStyle(fontSize:28))),
            const SizedBox(width:14),
            Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text(activity.name,style:const TextStyle(fontSize:20,fontWeight:FontWeight.w800,color:AppTheme.textPrimary)),
              const SizedBox(height:4),
              Row(children:[
                if (activity.timeOfDay!=null)...[const Icon(Icons.schedule_rounded,size:12,color:AppTheme.textMuted),const SizedBox(width:3),Text(activity.timeOfDay!,style:const TextStyle(fontSize:12,color:AppTheme.textMuted)),const SizedBox(width:8)],
                const Icon(Icons.timer_outlined,size:12,color:AppTheme.textMuted),const SizedBox(width:3),Text('${activity.targetMinutes} min',style:const TextStyle(fontSize:12,color:AppTheme.textMuted)),
              ]),
              const SizedBox(height:6),
              _DayChips(activeDays:activity.weekDays,color:catColor),
            ])),
          ]),
          const SizedBox(height:16),

          // Stats
          Row(children:[
            _StatCard('${activity.currentStreak}','sequência',AppTheme.accent,'🔥'),
            const SizedBox(width:8),
            _StatCard('${(monthRate*100).round()}%','taxa mês',_rateColor(monthRate),'📅'),
            const SizedBox(width:8),
            _StatCard('$totalDone','total feitas',catColor,'🏆'),
          ]),
          const SizedBox(height:16),

          // Week history card
          _Card(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            const Text('Esta semana',style:TextStyle(fontSize:14,fontWeight:FontWeight.w700,color:AppTheme.textPrimary)),
            const SizedBox(height:14),
            Row(children:List.generate(7,(i){
              final day   = weekStart.add(Duration(days:i));
              final isT   = _dk(day)==_dk(today);
              final sched = activity.isScheduledOn(day);
              final done  = sched&&activity.isCompletedOn(day);
              final isPast= !day.isAfter(today);
              final bg    = !sched?Colors.transparent:done?AppTheme.success.withOpacity(0.15):isPast?AppTheme.danger.withOpacity(0.10):AppTheme.surfaceHigh;
              final bc    = !sched?Colors.transparent:done?AppTheme.success.withOpacity(0.4):isPast?AppTheme.danger.withOpacity(0.3):AppTheme.border;
              return Expanded(child:GestureDetector(onTap:sched?()=>onToggle(activity.id,day):null,child:Column(children:[
                Text(_dayLabels[i],style:TextStyle(fontSize:10,color:isT?AppTheme.accent:AppTheme.textMuted,fontWeight:isT?FontWeight.w700:FontWeight.w400)),
                const SizedBox(height:5),
                AnimatedContainer(duration:const Duration(milliseconds:200),width:32,height:32,
                  decoration:BoxDecoration(color:bg,borderRadius:BorderRadius.circular(8),border:Border.all(color:bc,width:isT?1.5:1)),
                  alignment:Alignment.center,
                  child:sched?(done?const Icon(Icons.check_rounded,color:AppTheme.success,size:15):isPast?const Icon(Icons.close_rounded,color:AppTheme.danger,size:12):null):Container(width:4,height:4,decoration:const BoxDecoration(color:AppTheme.textFaint,shape:BoxShape.circle)),
                ),
              ])));
            })),
          ])),
          const SizedBox(height:16),

          // Heatmap
          _Card(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
              const Text('Histórico 10 semanas',style:TextStyle(fontSize:14,fontWeight:FontWeight.w700,color:AppTheme.textPrimary)),
              Text('melhor: ${activity.longestStreak} dias',style:const TextStyle(fontSize:11,color:AppTheme.textMuted)),
            ]),
            const SizedBox(height:12),
            Row(children:List.generate(10,(w){
              final wStart=_toWeekStart(today).subtract(Duration(days:(9-w)*7));
              return Expanded(child:Column(children:List.generate(7,(d){
                final date = wStart.add(Duration(days:d));
                final isFuture=date.isAfter(today);
                final notSched=!activity.isScheduledOn(date);
                final done=!isFuture&&!notSched&&activity.isCompletedOn(date);
                final missed=!isFuture&&!notSched&&!done;
                return Container(margin:const EdgeInsets.all(1.5),width:double.infinity,height:12,
                  decoration:BoxDecoration(
                    color:isFuture||notSched?Colors.transparent:done?catColor.withOpacity(0.7):AppTheme.surfaceHigh,
                    borderRadius:BorderRadius.circular(3),
                    border:missed?Border.all(color:AppTheme.border,width:0.5):null,
                  ));
              })));
            })),
          ])),
          const SizedBox(height:16),

          // Goal card
          if (activity.weeklyGoal>0) _Card(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Row(children:[
              const Text('Meta semanal',style:TextStyle(fontSize:14,fontWeight:FontWeight.w700,color:AppTheme.textPrimary)),
              const Spacer(),
              Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:3),
                decoration:BoxDecoration(color:(goalReached?AppTheme.success:catColor).withOpacity(0.15),borderRadius:BorderRadius.circular(8)),
                child:Text(goalReached?'Atingida!':'${goalStats.completed}/${activity.weeklyGoal}×',
                  style:TextStyle(fontSize:11,fontWeight:FontWeight.w700,color:goalReached?AppTheme.success:catColor))),
            ]),
            const SizedBox(height:12),
            ClipRRect(borderRadius:BorderRadius.circular(6),child:LinearProgressIndicator(
              value:goalProgress,minHeight:6,backgroundColor:AppTheme.border,
              valueColor:AlwaysStoppedAnimation(goalReached?AppTheme.success:catColor),
            )),
            const SizedBox(height:8),
            Text(goalReached?'🎉 Meta da semana atingida!':'Faltam ${activity.weeklyGoal-goalStats.completed} vez(es) esta semana.',
              style:TextStyle(fontSize:12,color:goalReached?AppTheme.success:AppTheme.textMuted)),
          ])),
          const SizedBox(height:80),
        ]))),
      ]),
    );
  }

  DateTime _toWeekStart(DateTime d) => d.subtract(Duration(days:d.weekday-1));
  Color _rateColor(double r) => r>=0.8?AppTheme.success:r>=0.5?AppTheme.warning:r>0?AppTheme.danger:AppTheme.textFaint;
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

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});
  @override Widget build(BuildContext ctx) => Container(
    padding:const EdgeInsets.all(16),
    decoration:BoxDecoration(color:AppTheme.surface,borderRadius:BorderRadius.circular(16),border:Border.all(color:AppTheme.border)),
    child:child,
  );
}

class _DayChips extends StatelessWidget {
  final List<int> activeDays; final Color color;
  const _DayChips({required this.activeDays,required this.color});
  @override Widget build(BuildContext ctx) {
    const l=['S','T','Q','Q','S','S','D'];
    return Row(children:List.generate(7,(i){
      final on=activeDays.contains(i+1);
      return Padding(padding:const EdgeInsets.only(right:4),child:Container(
        width:26,height:22,
        decoration:BoxDecoration(color:on?color.withOpacity(0.18):AppTheme.surfaceHigh,borderRadius:BorderRadius.circular(6),border:Border.all(color:on?color.withOpacity(0.4):AppTheme.border)),
        alignment:Alignment.center,
        child:Text(l[i],style:TextStyle(fontSize:10,fontWeight:FontWeight.w700,color:on?color:AppTheme.textFaint)),
      ));
    }));
  }
}
