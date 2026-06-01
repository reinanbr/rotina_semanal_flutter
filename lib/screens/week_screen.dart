import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../main.dart';
import '../models/activity.dart';
import '../theme/app_theme.dart';
import 'activity_detail_screen.dart';

const _months  = ['Jan','Fev','Mar','Abr','Mai','Jun','Jul','Ago','Set','Out','Nov','Dez'];
const _weekdays = ['Seg','Ter','Qua','Qui','Sex','Sáb','Dom'];

class WeekScreen extends StatefulWidget {
  const WeekScreen({super.key});
  @override State<WeekScreen> createState() => _WeekScreenState();
}

class _WeekScreenState extends State<WeekScreen> with TickerProviderStateMixin {
  late DateTime _selectedDay;
  late DateTime _weekStart;
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _selectedDay = DateTime.now();
    _weekStart   = _toWeekStart(DateTime.now());
    _tabCtrl     = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() { _tabCtrl.dispose(); super.dispose(); }

  DateTime _toWeekStart(DateTime d) => d.subtract(Duration(days: d.weekday - 1));
  DateTime _dayOf(int weekday)      => _weekStart.add(Duration(days: weekday - 1));

  String get _weekLabel {
    final ws = _weekStart; final we = _weekStart.add(const Duration(days: 6));
    return ws.month == we.month
        ? '${ws.day}–${we.day} de ${_months[ws.month-1]}'
        : '${ws.day} ${_months[ws.month-1]} – ${we.day} ${_months[we.month-1]}';
  }

  ({int scheduled, int completed}) _weekStats(List<Activity> active) {
    int s=0,c=0;
    final we = _weekStart.add(const Duration(days: 6));
    for (final a in active) {
      final st = a.statsForRange(_weekStart, we);
      s += st.scheduled; c += st.completed;
    }
    return (scheduled:s, completed:c);
  }

  List<Activity> _actsFor(DateTime date, List<Activity> active) =>
      active.where((a) => a.isScheduledOn(date)).toList()
        ..sort((a,b) => (a.timeOfDay??'zz').compareTo(b.timeOfDay??'zz'));

  @override
  Widget build(BuildContext context) {
    final store  = StoreScope.of(context);
    final active = store.active;
    final ws     = _weekStats(active);
    final rate   = ws.scheduled==0 ? 0.0 : ws.completed/ws.scheduled;
    final rColor = rate>=0.8 ? AppTheme.success : rate>=0.5 ? AppTheme.warning : rate>0 ? AppTheme.danger : AppTheme.textFaint;

    return Column(children: [
      // Header
      Container(
        color: AppTheme.bg,
        padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top+16, 20, 0),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Esta semana', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppTheme.textPrimary, letterSpacing: -0.5)),
            Text(_weekLabel, style: const TextStyle(fontSize: 13, color: AppTheme.textMuted)),
          ])),
          Row(children: [
            _navBtn(Icons.chevron_left_rounded, () => setState(() { _weekStart=_weekStart.subtract(const Duration(days:7)); _selectedDay=_weekStart; })),
            const SizedBox(width:6),
            _navBtn(Icons.chevron_right_rounded, () {
              final next=_weekStart.add(const Duration(days:7));
              if (!next.isAfter(_toWeekStart(DateTime.now()))) setState(() { _weekStart=next; _selectedDay=next; });
            }),
          ]),
        ]),
      ),
      // Day strip
      Container(
        color: AppTheme.bg,
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Row(children: List.generate(7, (i) {
          final day   = _dayOf(i+1);
          final today = DateTime.now();
          final isToday  = _dk(day)==_dk(today);
          final isSel    = _dk(day)==_dk(_selectedDay);
          final isPast   = day.isBefore(today) && !isToday;
          final acts     = _actsFor(day, active);
          final done     = acts.where((a) => a.isCompletedOn(day)).length;
          final total    = acts.length;
          final allDone  = total>0 && done==total;
          final hadMiss  = isPast && total>0 && done<total;
          final bg = isSel ? AppTheme.accent : allDone ? AppTheme.success.withOpacity(0.13) : hadMiss ? AppTheme.danger.withOpacity(0.13) : AppTheme.surfaceHigh;
          final tx = isSel ? Colors.white : allDone ? AppTheme.success : hadMiss ? AppTheme.danger : isToday ? AppTheme.accent : AppTheme.textMuted;
          return Expanded(child: GestureDetector(
            onTap: () => setState(() => _selectedDay=day),
            child: Column(children: [
              Text(_weekdays[i][0], style: const TextStyle(fontSize:10,color:AppTheme.textMuted,fontWeight:FontWeight.w500)),
              const SizedBox(height:4),
              AnimatedContainer(
                duration: const Duration(milliseconds:180),
                width:32, height:32,
                decoration: BoxDecoration(
                  color: bg, shape: BoxShape.circle,
                  border: isToday&&!isSel ? Border.all(color:AppTheme.accent,width:1.5) : null,
                ),
                alignment: Alignment.center,
                child: Column(mainAxisAlignment:MainAxisAlignment.center, children: [
                  Text('${day.day}', style: TextStyle(fontSize:11,fontWeight:FontWeight.w700,color:tx)),
                  if (total>0&&!isSel) Row(mainAxisAlignment:MainAxisAlignment.center, children: List.generate(total.clamp(0,4),(j)=>Container(
                    width:3,height:3,margin:const EdgeInsets.symmetric(horizontal:0.5),
                    decoration: BoxDecoration(shape:BoxShape.circle, color:j<done?tx:tx.withOpacity(0.3)),
                  ))),
                ]),
              ),
            ]),
          ));
        })),
      ),
      // Progress bar
      Padding(
        padding: const EdgeInsets.fromLTRB(20,0,20,8),
        child: Column(crossAxisAlignment:CrossAxisAlignment.start, children: [
          Row(children: [
            Text('${ws.completed}/${ws.scheduled} concluídas', style: const TextStyle(fontSize:12,color:AppTheme.textSecondary,fontWeight:FontWeight.w500)),
            const SizedBox(width:8),
            Text('${(rate*100).round()}%', style: TextStyle(fontSize:12,fontWeight:FontWeight.w700,color:rColor)),
          ]),
          const SizedBox(height:6),
          ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(
            value: rate, backgroundColor: AppTheme.border, minHeight: 4,
            valueColor: AlwaysStoppedAnimation(rColor),
          )),
        ]),
      ),
      // Tab bar
      Padding(
        padding: const EdgeInsets.fromLTRB(20,0,20,6),
        child: Container(
          height: 38, padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(color:AppTheme.surface,borderRadius:BorderRadius.circular(10),border:Border.all(color:AppTheme.border)),
          child: TabBar(
            controller: _tabCtrl,
            dividerColor: Colors.transparent,
            indicator: BoxDecoration(color:AppTheme.accent,borderRadius:BorderRadius.circular(7)),
            labelColor: Colors.white, unselectedLabelColor: AppTheme.textMuted,
            labelStyle: const TextStyle(fontSize:12,fontWeight:FontWeight.w700),
            tabs: const [Tab(text:'Hoje'), Tab(text:'Grade semanal')],
          ),
        ),
      ),
      // Content
      Expanded(child: TabBarView(controller:_tabCtrl, physics: const BouncingScrollPhysics(), children: [
        _DayList(acts: _actsFor(_selectedDay,active), date: _selectedDay,
          onToggle: (id) { HapticFeedback.lightImpact(); StoreScope.of(context).toggleCompletion(id, _selectedDay); },
          onDetail: (a) => Navigator.push(context, MaterialPageRoute(builder:(_)=>ActivityDetailScreen(activityId:a.id, weekStart:_weekStart, onToggle:(id,d)=>StoreScope.of(context).toggleCompletion(id,d)))),
        ),
        _WeekGrid(active: active, weekStart: _weekStart,
          onToggle: (id,d) { HapticFeedback.lightImpact(); StoreScope.of(context).toggleCompletion(id,d); }),
      ])),
    ]);
  }

  String _dk(DateTime d) => '${d.year}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';

  Widget _navBtn(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(width:32,height:32,
      decoration: BoxDecoration(color:AppTheme.surface,borderRadius:BorderRadius.circular(9),border:Border.all(color:AppTheme.border)),
      alignment: Alignment.center,
      child: Icon(icon,color:AppTheme.textSecondary,size:18),
    ),
  );
}

class _DayList extends StatelessWidget {
  final List<Activity> acts;
  final DateTime date;
  final ValueChanged<String> onToggle;
  final ValueChanged<Activity> onDetail;
  const _DayList({required this.acts,required this.date,required this.onToggle,required this.onDetail});

  @override
  Widget build(BuildContext context) {
    if (acts.isEmpty) return Center(child: Column(mainAxisAlignment:MainAxisAlignment.center, children:[
      const Text('🌴',style:TextStyle(fontSize:48)),
      const SizedBox(height:16),
      const Text('Dia livre!',style:TextStyle(fontSize:20,fontWeight:FontWeight.w700,color:AppTheme.textPrimary)),
      const SizedBox(height:6),
      const Text('Nenhuma atividade para hoje.',style:TextStyle(fontSize:13,color:AppTheme.textMuted)),
    ]));
    final pending = acts.where((a) => !a.isCompletedOn(date)).toList();
    final done    = acts.where((a) =>  a.isCompletedOn(date)).toList();
    return ListView(physics:const BouncingScrollPhysics(), children:[
      if (pending.isNotEmpty) ...[
        _secLbl('Pendentes',pending.length,AppTheme.warning),
        ...pending.map((a) => _Tile(activity:a,date:date,onToggle:()=>onToggle(a.id),onDetail:()=>onDetail(a))),
      ],
      if (done.isNotEmpty) ...[
        _secLbl('Concluídas',done.length,AppTheme.success),
        ...done.map((a) => _Tile(activity:a,date:date,onToggle:()=>onToggle(a.id),onDetail:()=>onDetail(a))),
      ],
      const SizedBox(height:100),
    ]);
  }

  Widget _secLbl(String t,int n,Color c) => Padding(
    padding: const EdgeInsets.fromLTRB(20,12,20,6),
    child: Row(children:[
      Container(width:3,height:13,decoration:BoxDecoration(color:c,borderRadius:BorderRadius.circular(2))),
      const SizedBox(width:8),
      Text(t.toUpperCase(),style:const TextStyle(fontSize:11,fontWeight:FontWeight.w700,color:AppTheme.textMuted,letterSpacing:1.1)),
      const SizedBox(width:8),
      Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:2),
        decoration:BoxDecoration(color:c.withOpacity(0.15),borderRadius:BorderRadius.circular(10)),
        child:Text('$n',style:TextStyle(fontSize:11,fontWeight:FontWeight.w700,color:c))),
    ]),
  );
}

class _Tile extends StatelessWidget {
  final Activity activity; final DateTime date;
  final VoidCallback onToggle, onDetail;
  const _Tile({required this.activity,required this.date,required this.onToggle,required this.onDetail});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final cat   = store.categoryFor(activity.categoryId);
    final color = Color(cat.colorValue);
    final done  = activity.isCompletedOn(date);
    return Padding(padding:const EdgeInsets.fromLTRB(16,0,16,8),
      child: GestureDetector(onTap:onDetail,
        child: AnimatedContainer(duration:const Duration(milliseconds:200),
          padding:const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: done?AppTheme.success.withOpacity(0.07):AppTheme.surface,
            borderRadius:BorderRadius.circular(16),
            border:Border.all(color:done?AppTheme.success.withOpacity(0.25):AppTheme.border),
          ),
          child: Row(children:[
            Container(width:44,height:44,decoration:BoxDecoration(color:color.withOpacity(0.15),borderRadius:BorderRadius.circular(12)),alignment:Alignment.center,child:Text(activity.icon,style:const TextStyle(fontSize:20))),
            const SizedBox(width:12),
            Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text(activity.name,style:TextStyle(fontSize:15,fontWeight:FontWeight.w600,color:done?AppTheme.textMuted:AppTheme.textPrimary,decoration:done?TextDecoration.lineThrough:null)),
              const SizedBox(height:3),
              Row(children:[
                if (activity.timeOfDay!=null)...[const Icon(Icons.schedule_rounded,size:11,color:AppTheme.textMuted),const SizedBox(width:3),Text(activity.timeOfDay!,style:const TextStyle(fontSize:11,color:AppTheme.textMuted)),const SizedBox(width:8)],
                const Icon(Icons.timer_outlined,size:11,color:AppTheme.textMuted),const SizedBox(width:3),Text('${activity.targetMinutes} min',style:const TextStyle(fontSize:11,color:AppTheme.textMuted)),
              ]),
            ])),
            Column(children:[
              GestureDetector(onTap:onToggle,child:AnimatedContainer(duration:const Duration(milliseconds:180),width:28,height:28,
                decoration:BoxDecoration(color:done?AppTheme.success:Colors.transparent,borderRadius:BorderRadius.circular(8),border:Border.all(color:done?AppTheme.success:AppTheme.border,width:1.5)),
                alignment:Alignment.center,child:done?const Icon(Icons.check_rounded,color:Colors.white,size:16):null)),
              const SizedBox(height:5),
              Container(padding:const EdgeInsets.symmetric(horizontal:7,vertical:2),decoration:BoxDecoration(color:color.withOpacity(0.12),borderRadius:BorderRadius.circular(6)),
                child:Text(cat.label,style:TextStyle(fontSize:9,color:color,fontWeight:FontWeight.w700))),
            ]),
          ]),
        ),
      ),
    );
  }
}

class _WeekGrid extends StatelessWidget {
  final List<Activity> active;
  final DateTime weekStart;
  final void Function(String,DateTime) onToggle;
  const _WeekGrid({required this.active,required this.weekStart,required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final store   = StoreScope.of(context);
    final today   = DateTime.now();
    const headers = ['Seg','Ter','Qua','Qui','Sex','Sáb','Dom'];
    return ListView(physics:const BouncingScrollPhysics(),padding:const EdgeInsets.fromLTRB(16,8,16,100),children:[
      Row(children:[
        const SizedBox(width:90),
        ...List.generate(7,(i){
          final d=weekStart.add(Duration(days:i));
          final isT=_dk(d)==_dk(today);
          return Expanded(child:Text(headers[i],textAlign:TextAlign.center,style:TextStyle(fontSize:10,fontWeight:FontWeight.w700,color:isT?AppTheme.accent:AppTheme.textMuted)));
        }),
      ]),
      const SizedBox(height:6),
      ...active.map((a){
        final cat  = store.categoryFor(a.categoryId);
        final cc   = Color(cat.colorValue);
        return Padding(padding:const EdgeInsets.only(bottom:8),child:Container(
          padding:const EdgeInsets.symmetric(vertical:8,horizontal:10),
          decoration:BoxDecoration(color:AppTheme.surface,borderRadius:BorderRadius.circular(12),border:Border.all(color:AppTheme.border)),
          child:Row(children:[
            SizedBox(width:82,child:Row(children:[Text(a.icon,style:const TextStyle(fontSize:14)),const SizedBox(width:5),Expanded(child:Text(a.name,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:10,fontWeight:FontWeight.w600,color:AppTheme.textSecondary)))])),
            const SizedBox(width:6),
            ...List.generate(7,(i){
              final day  = weekStart.add(Duration(days:i));
              final isT  = _dk(day)==_dk(today);
              final sched= a.isScheduledOn(day);
              final done = sched&&a.isCompletedOn(day);
              final isPast=!day.isAfter(today);
              return Expanded(child:GestureDetector(onTap:sched?()=>onToggle(a.id,day):null,child:Center(child:AnimatedContainer(duration:const Duration(milliseconds:150),width:28,height:28,
                decoration:BoxDecoration(
                  color:!sched?Colors.transparent:done?cc.withOpacity(0.28):isPast?AppTheme.danger.withOpacity(0.12):AppTheme.surfaceHigh,
                  borderRadius:BorderRadius.circular(6),
                  border:Border.all(color:!sched?Colors.transparent:done?cc.withOpacity(0.5):isPast?AppTheme.danger.withOpacity(0.3):AppTheme.border,width:isT?1.5:1),
                ),
                alignment:Alignment.center,
                child:sched?(done?Icon(Icons.check_rounded,size:13,color:cc):isPast?Icon(Icons.close_rounded,size:11,color:AppTheme.danger.withOpacity(0.5)):null):null,
              ))));
            }),
          ]),
        ));
      }),
    ]);
  }
  String _dk(DateTime d) => '${d.year}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';
}
