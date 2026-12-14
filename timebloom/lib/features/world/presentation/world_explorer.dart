import 'package:flutter/material.dart';
import '../../../domain/world.dart';
import '../../../core/theme.dart';
import '../../island.dart';

class WorldExplorer extends StatelessWidget {
  const WorldExplorer({super.key,required this.world});
  final World world;
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(world.name),backgroundColor:ink),body:SafeArea(child:Column(children:[Expanded(child:LivingIsland(world:world)),Padding(padding:const EdgeInsets.all(18),child:BloomCard(child:Row(children:[const Icon(Icons.explore_outlined,color:mint),const SizedBox(width:12),Expanded(child:Text('Level ${world.level} · ${world.xp} XP\nOrbit, zoom or change the atmosphere.',style:const TextStyle(color:muted)))])))])));
}
