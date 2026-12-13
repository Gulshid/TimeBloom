import 'dart:convert';
import 'dart:math';

enum Activity {
  study('Study', 'Mountains', 0xffa9b8ff),
  code('Code', 'City', 0xff65e6dc),
  fitness('Fitness', 'Forest', 0xff83e6a3),
  create('Create', 'Crystal gardens', 0xffffb4e1),
  mindful('Mindful', 'Lakes', 0xff81caff);
  const Activity(this.label, this.reward, this.color);
  final String label, reward;
  final int color;
}

class Session {
  const Session({required this.id, required this.activity, required this.minutes, required this.date});
  final String id;
  final Activity activity;
  final int minutes;
  final DateTime date;
  int get xp => minutes * 2;
  Map<String, dynamic> toJson() => {'id':id,'activity':activity.name,'minutes':minutes,'date':date.toIso8601String()};
  factory Session.fromJson(Map<String,dynamic> j) => Session(id:j['id'] as String, activity:Activity.values.byName(j['activity'] as String), minutes:j['minutes'] as int, date:DateTime.parse(j['date'] as String));
}

class World {
  const World({this.name='My little universe',this.goal=60,this.sessions=const [],this.monthly=false});
  final String name;
  final int goal;
  final List<Session> sessions;
  final bool monthly;
  World copyWith({String? name,int? goal,List<Session>? sessions,bool? monthly}) => World(name:name??this.name,goal:goal??this.goal,sessions:sessions??this.sessions,monthly:monthly??this.monthly);
  static bool sameDay(DateTime a,DateTime b) => a.year==b.year && a.month==b.month && a.day==b.day;
  List<Session> get visibleSessions { final n=DateTime.now(); return monthly ? sessions.where((s)=>s.date.year==n.year&&s.date.month==n.month).toList() : sessions; }
  int get xp => visibleSessions.fold(0,(v,s)=>v+s.xp);
  int get totalMinutes => sessions.fold(0,(v,s)=>v+s.minutes);
  int get level => 1+xp~/200;
  int get today => sessions.where((s)=>sameDay(s.date,DateTime.now())).fold(0,(v,s)=>v+s.minutes);
  int minutesFor(Activity a) => visibleSessions.where((s)=>s.activity==a).fold(0,(v,s)=>v+s.minutes);
  int tilesFor(Activity a) => min(9,minutesFor(a)~/10);
  int get streak { var d=DateTime.now(); if(!sessions.any((s)=>sameDay(s.date,d))) {d=DateTime(d.year,d.month,d.day-1);} var count=0; while(sessions.any((s)=>sameDay(s.date,d))){count++;d=DateTime(d.year,d.month,d.day-1);}return count; }
  List<int> get week {final n=DateTime.now();return List.generate(7,(i){final d=DateTime(n.year,n.month,n.day-6+i);return sessions.where((s)=>sameDay(s.date,d)).fold<int>(0,(v,s)=>v+s.minutes);});}
  String encode()=>jsonEncode({'name':name,'goal':goal,'monthly':monthly,'sessions':sessions.map((s)=>s.toJson()).toList()});
  factory World.decode(String raw){final j=jsonDecode(raw) as Map<String,dynamic>;return World(name:j['name'] as String,goal:j['goal'] as int,monthly:j['monthly'] as bool? ?? false,sessions:(j['sessions'] as List).map((s)=>Session.fromJson(Map<String,dynamic>.from(s as Map))).toList());}
}
