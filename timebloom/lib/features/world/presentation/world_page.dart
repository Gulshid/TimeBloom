import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme.dart';
import '../../../data/world_store.dart';
import '../../../core/widgets/page_body.dart';
import '../../../core/widgets/section.dart';
import '../../../domain/world.dart';
import '../../../core/widgets/activity_badge.dart';
import '../../../core/widgets/stat.dart';
import '../../island.dart';
import '../../atlas.dart';
import 'world_explorer.dart';

class Home extends ConsumerWidget {
  const Home({super.key, required this.onFocus});
  final VoidCallback onFocus;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = ref.watch(worldProvider);
    final stage = w.level < 3 ? 'The awakening' : w.level < 6 ? 'The flourishing' : w.level < 10 ? 'The ascent' : 'The eden era';
    final progress = (w.today / w.goal).clamp(0.0, 1.0).toDouble();
    return PageBody(children: [
      Row(children: [
        Container(width:42,height:42,decoration:BoxDecoration(color:const Color(0xff233a32),borderRadius:BorderRadius.circular(14)),child:const Icon(Icons.eco_outlined,color:mint)),
        const SizedBox(width:11),
        const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('TimeBloom',style:TextStyle(fontSize:20,fontWeight:FontWeight.w700,letterSpacing:-.6)),Text('YOUR LIVING UNIVERSE',style:TextStyle(color:muted,fontSize:9,letterSpacing:1.6))])),
        Chip(avatar:const Icon(Icons.auto_awesome,size:16,color:mint),label:Text('Level ${w.level}')),
      ]),
      const SizedBox(height:22),
      Text('Time becomes life.',style:Theme.of(context).textTheme.headlineLarge),
      const SizedBox(height:7),
      const Text('Every moment of intention shapes your universe.',style:TextStyle(color:muted)),
      const SizedBox(height:20),
      Container(clipBehavior:Clip.antiAlias,decoration:BoxDecoration(borderRadius:BorderRadius.circular(26),color:panel,border:Border.all(color:const Color(0xff41574f))),child:Column(children:[
        Padding(padding:const EdgeInsets.fromLTRB(16,14,10,12),child:Row(children:[
          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(w.name,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:18,fontWeight:FontWeight.w700)),Text(stage.toUpperCase(),style:const TextStyle(fontSize:10,letterSpacing:1.5,color:mint))])),
          IconButton(tooltip:'Immersive explorer',icon:const Icon(Icons.fullscreen_rounded,color:mint),onPressed:()=>Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>WorldExplorer(world:w)))),
        ])),
        SizedBox(height: 365, child: LivingIsland(world: w)),
        Padding(padding:const EdgeInsets.fromLTRB(16,12,16,16),child:Column(children:[
          const Row(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(Icons.touch_app_outlined,size:14,color:muted),SizedBox(width:6),Text('Drag to orbit / tilt · Pinch to zoom',style:TextStyle(color:muted,fontSize:11))]),
          const SizedBox(height:16),
          Row(children:[Text('Evolution · Level ${w.level}',style:const TextStyle(fontWeight:FontWeight.w600)),const Spacer(),Text('${w.xp % 200} / 200 XP',style:const TextStyle(color:mint,fontSize:12))]),
          const SizedBox(height:9),ClipRRect(borderRadius:BorderRadius.circular(10),child:LinearProgressIndicator(value:(w.xp%200)/200,minHeight:6,backgroundColor:Colors.white12,color:mint)),
        ])),
      ])),
      const SizedBox(height:14),
      Row(children:[Expanded(child:BloomCard(padding:14,child:Stat(Icons.local_fire_department_outlined,'${w.streak}','Day streak'))),const SizedBox(width:10),Expanded(child:BloomCard(padding:14,child:Stat(Icons.schedule_rounded,'${w.today}m','Today'))),const SizedBox(width:10),Expanded(child:BloomCard(padding:14,child:Stat(Icons.auto_awesome_outlined,'${w.xp}','World XP')))]),
      const SizedBox(height:14),
      BloomCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[const Icon(Icons.flag_outlined,color:mint,size:19),const SizedBox(width:8),const Expanded(child:Text('Daily intention',style:TextStyle(fontWeight:FontWeight.w600))),Text('${w.today}/${w.goal} min',style:const TextStyle(color:mint,fontSize:12))]),const SizedBox(height:12),LinearProgressIndicator(value:progress,minHeight:5,borderRadius:BorderRadius.circular(10)),const SizedBox(height:10),Text(w.today>=w.goal?'Your daily intention is complete.':'${w.goal-w.today} minutes until your daily goal.',style:const TextStyle(color:muted,fontSize:12))])),
      const SizedBox(height:14),
      FilledButton.icon(onPressed:onFocus,icon:const Icon(Icons.play_arrow_rounded),label:const Text('Begin a focus session')),
      const SizedBox(height: 14),
      AtlasLauncher(world: w),
      const Section('Your biomes',subtitle:'Build a world that reflects how you spend your time.'),
      ...Activity.values.map((a)=>Padding(padding:const EdgeInsets.only(bottom:10),child:BloomCard(padding:14,child:Row(children:[ActivityBadge(a),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(a.reward,style:const TextStyle(fontWeight:FontWeight.w700)),Text('${a.label} · ${w.minutesFor(a)} min',style:const TextStyle(color:muted,fontSize:12)),const SizedBox(height:7),LinearProgressIndicator(value:w.tilesFor(a)/9,minHeight:4,color:Color(a.color),backgroundColor:Colors.white12,borderRadius:BorderRadius.circular(8))])),const SizedBox(width:12),Text('${w.tilesFor(a)}/9',style:TextStyle(color:Color(a.color),fontWeight:FontWeight.w700))])))),
    ]);
  }
}
