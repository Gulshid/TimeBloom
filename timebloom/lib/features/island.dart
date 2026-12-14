import 'dart:math' as m;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../domain/world.dart';

/// A deterministic, depth-sorted 2.5D landscape. No assets or network needed.
class LivingIsland extends StatefulWidget {
  const LivingIsland({super.key, required this.world, this.night = false});
  final World world;
  final bool night;
  @override
  State<LivingIsland> createState() => _LivingIslandState();
}
class _LivingIslandState extends State<LivingIsland> with SingleTickerProviderStateMixin {
  late final AnimationController clock = AnimationController(vsync: this, duration: const Duration(seconds: 20))..repeat();
  double angle = -.32, zoom = 1, initialZoom = 1, tilt = .56;
  bool night = false, animate = true;
  @override
  void initState() { super.initState(); night = widget.night; }
  @override
  void dispose() { clock.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Stack(children: [
    Positioned.fill(child: RepaintBoundary(child: GestureDetector(
      onScaleStart: (_) => initialZoom = zoom,
      onScaleUpdate: (d) => setState(() {
        angle += d.focalPointDelta.dx * .009;
        tilt = (tilt + d.focalPointDelta.dy * .003).clamp(.35, .85).toDouble();
        zoom = (initialZoom * d.scale).clamp(.75, 1.7).toDouble();
      }),
      onDoubleTap: () => setState(() { angle = -.32; zoom = 1; tilt = .56; }),
      child: AnimatedBuilder(animation: clock, builder: (_, __) => CustomPaint(
        painter: IslandPainter(widget.world, clock.value, angle, zoom: zoom, night: night, tilt: tilt), size: Size.infinite)),
    ))),
    Positioned(top: 10, right: 10, child: Column(children: [
      control(night ? Icons.light_mode_outlined : Icons.dark_mode_outlined, 'Change lighting', () => setState(() => night = !night)),
      const SizedBox(height: 7),
      control(animate ? Icons.pause_rounded : Icons.play_arrow_rounded, 'Toggle ambient motion', () => setState(() { animate = !animate; if (animate) { clock.repeat(); } else { clock.stop(); } })),
      const SizedBox(height: 7),
      control(Icons.center_focus_strong_rounded, 'Reset view', () => setState(() { angle = -.32; zoom = 1; tilt = .56; })),
    ])),
    Positioned(left: 12, bottom: 10, child: IgnorePointer(child: Text(night ? 'NOCTURNE' : 'GOLDEN HOUR', style: const TextStyle(color: Color(0xffb7cfc8), fontSize: 9, letterSpacing: 2)))),
  ]);
  Widget control(IconData icon, String tooltip, VoidCallback action) => Tooltip(message: tooltip, child: Material(
    color: const Color(0xb51a2b32), borderRadius: BorderRadius.circular(13), child: InkWell(borderRadius: BorderRadius.circular(13), onTap: () { HapticFeedback.selectionClick(); action(); }, child: Padding(padding: const EdgeInsets.all(12), child: Icon(icon, size: 20, color: const Color(0xffd6ebe0))))));
}

class IslandPainter extends CustomPainter {
  IslandPainter(this.world, this.t, this.angle, {this.zoom = 1, this.night = false, this.tilt = .56});
  final World world;
  final double t, angle, zoom, tilt;
  final bool night;
  final Paint p = Paint()..isAntiAlias = true;
  final List<({double depth, void Function() draw})> faces = [];
  double get phase => t * 2 * m.pi;
  Offset project(double x, double y, double z) {
    final a = x * m.cos(angle) - y * m.sin(angle), b = x * m.sin(angle) + y * m.cos(angle);
    return Offset(a * .98, b * tilt - z);
  }
  double depth(double x, double y) => x * m.sin(angle) + y * m.cos(angle);
  Color shade(Color color, double amount) => Color.lerp(color, amount < 0 ? const Color(0xff071521) : const Color(0xffffe8b4), amount.abs().clamp(0, 1).toDouble())!;
  Color get grass => night ? const Color(0xff254f4e) : const Color(0xff577d48);
  void polygon(Canvas c, List<Offset> v, Color color) {
    final path = Path()..moveTo(v.first.dx, v.first.dy);
    for (final q in v.skip(1)) { path.lineTo(q.dx, q.dy); }
    path.close(); c.drawPath(path, p..shader = null..color = color..style = PaintingStyle.fill);
  }
  void dot(Canvas c, Offset q, double r, Color color) => c.drawCircle(q, r, p..shader = null..color = color..style = PaintingStyle.fill);
  void line(Canvas c, Offset a, Offset b, Color color, double width) => c.drawLine(a,b,p..shader = null..color = color..style = PaintingStyle.fill..strokeWidth = width..strokeCap = StrokeCap.round);
  void glow(Canvas c, Offset q, double r, Color color) {
    c.drawCircle(q,r,p..shader = RadialGradient(colors:[color, color.withValues(alpha:0)]).createShader(Rect.fromCircle(center:q,radius:r))..color = Colors.white);
    p.shader = null;
  }
  double radius(double a) => 109 + 7*m.sin(a*3+.6)+4*m.cos(a*7);
  double ground(double x, double y) => 3*m.sin(x*.055)*m.cos(y*.06)+2*m.cos((x+y)*.08);
  @override
  void paint(Canvas c, Size size) {
    faces.clear();
    final rect = Offset.zero & size;
    c.drawRect(rect, p..style = PaintingStyle.fill..color = Colors.white..shader = RadialGradient(center:const Alignment(-.35,-.55),radius:1.1,colors:night ? const [Color(0xff233354),Color(0xff101d31),Color(0xff080f1b)] : const [Color(0xff526b68),Color(0xff233e43),Color(0xff111f2b)]).createShader(rect)); p.shader=null;
    final scale=m.min(size.width/360,size.height/340); c.save(); c.translate(size.width/2,size.height*.53); c.scale(scale);
    final rng=m.Random(71);
    glow(c,const Offset(-105,-113),65,night?const Color(0x335d8bff):const Color(0x55ffd7a1));
    dot(c,const Offset(-105,-113),night?10:16,night?const Color(0xffd5e4fd):const Color(0xffffdfaa));
    for(int i=0;i<85;i++) { final x=rng.nextDouble()*360-180,y=rng.nextDouble()*320-165,r=rng.nextDouble(); dot(c,Offset(x,y),.25+r*.8,Colors.white.withValues(alpha:(night ? 0.36 : 0.12)+.12*(1+m.sin(phase+i))/2)); }
    // Distant cloud banks drift independently of the island.
    for(int i=0;i<7;i++) { final x=((i*79+t*65)%450)-225,y=-70.0+i%3*55; for(int j=0;j<4;j++) { c.drawOval(Rect.fromCenter(center:Offset(x+j*13,y-m.sin(j)*5),width:58,height:12),p..color=const Color(0xffb7c9c9).withValues(alpha: night ? 0.035 : 0.07)); }}
    // Atmospheric depth: distant islands, mist and a slow-moving sky.
    for (int i = 0; i < 3; i++) {
      final q = Offset(-143.0 + i * 139, -45.0 + (i % 2) * 35 + m.sin(phase + i) * 2);
      final w = 13.0 + i * 4;
      polygon(c, [q + Offset(-w, 0), q + Offset(0, -w * .35), q + Offset(w, 0), q + Offset(0, w * .9)], night ? const Color(0xff283c4d) : const Color(0xff496966));
      glow(c, q, w * 1.6, const Color(0x164ad5bf));
    }
    c.scale(zoom); c.translate(0,m.sin(phase)*3+13);
    glow(c,const Offset(0,109),100,const Color(0x2249d7b0));
    final n=48;
    final edge=List.generate(n,(i){final a=i*2*m.pi/n;return (x:m.cos(a)*radius(a),y:m.sin(a)*radius(a));});
    // Jagged layered rock cliffs, sorted by camera depth.
    for(int i=0;i<n;i++) {
      final a=edge[i], b=edge[(i+1)%n];
      final d=(depth(a.x,a.y)+depth(b.x,b.y))/2;
      if(d< -8) continue;
      final z1=ground(a.x,a.y),z2=ground(b.x,b.y);
      final u=project(a.x,a.y,z1),v=project(b.x,b.y,z2);
      final midA=project(a.x*.86,a.y*.86,-22-8*m.sin(i*2.1));
      final midB=project(b.x*.86,b.y*.86,-22-8*m.sin((i+1)*2.1));
      final lowA=project(a.x*.45,a.y*.45,-53-10*m.cos(i*1.6));
      final lowB=project(b.x*.45,b.y*.45,-53-10*m.cos((i+1)*1.6));
      final tip=project(8,-6,-84);
      final rock=shade(night?const Color(0xff34414e):const Color(0xff6e6151),.23*m.sin(i*1.9)-.1);
      polygon(c,[u,v,midB,midA],rock); polygon(c,[midA,midB,lowB,lowA],shade(rock,-.22)); polygon(c,[lowA,lowB,tip],shade(rock,-.42));
      polygon(c,[u,v,Offset.lerp(v,midB,.22)!,Offset.lerp(u,midA,.22)!],shade(grass,-.24));
      line(c,Offset.lerp(u,midA,.37)!,Offset.lerp(v,midB,.37)!,shade(rock,.15),.7);
    }
    // Radial mesh: irregular triangular terrain with physically inspired lighting.
    const rings=8;
    for(int r=0;r<rings;r++) { for(int i=0;i<n;i++) {
      final a=i*2*m.pi/n,b=(i+1)*2*m.pi/n;
      ({double x,double y}) point(double a,int ring) { final rr=radius(a)*ring/rings;return (x:m.cos(a)*rr,y:m.sin(a)*rr); }
      final aa=point(a,r),bb=point(b,r),cc=point(b,r+1),dd=point(a,r+1);
      Offset pr(({double x,double y}) q)=>project(q.x,q.y,ground(q.x,q.y));
      final biome = (i * 5 / n + .5).floor() % 5;
      final base = night ? grass : [const Color(0xff73865b), const Color(0xff63816c), const Color(0xff46774d), const Color(0xff777e68), const Color(0xff58877b)][biome];
      final color=shade(Color.lerp(grass, base, r / rings * .65)!, .13*m.sin(i*2.7+r*3.5)+.09*m.cos(a+angle));
      polygon(c,[pr(aa),pr(bb),pr(cc)],color);polygon(c,[pr(aa),pr(cc),pr(dd)],shade(color,.035));
    }}
    // Stone trail linking the central sanctuary to the five biomes.
    for (int k = 0; k < 5; k++) {
      final a = k * 2 * m.pi / 5;
      for (int j = 0; j < 11; j++) {
        final r = 10.0 + j * 2.8;
        final x = m.cos(a + .08 * m.sin(j * .5)) * r;
        final y = m.sin(a + .08 * m.sin(j * .5)) * r;
        final q = project(x, y, ground(x, y) + .6);
        c.drawOval(Rect.fromCenter(center: q, width: 4.6, height: 2.3), p..shader = null..style = PaintingStyle.fill..color = shade(const Color(0xffa99b75), night ? -.35 : .05));
      }
    }
    // Winding stream, stepping stones, reeds and ground cover.
    final water=world.minutesFor(Activity.mindful)>0;
    if(water) {
      final path=Path();for(int i=0;i<=32;i++){final x=-43.0+i*2.7,y=15+12*m.sin(i*.16);final q=project(x,y,ground(x,y)+.4);if(i==0){path.moveTo(q.dx,q.dy);}else{path.lineTo(q.dx,q.dy);}}
      c.drawPath(path,p..color=const Color(0xff243f42)..style=PaintingStyle.stroke..strokeWidth=13..strokeCap=StrokeCap.round);
      c.drawPath(path,p..color=night?const Color(0xff397e91):const Color(0xff79b9bc)..strokeWidth=9);p.style=PaintingStyle.fill;
    }
    if (water && depth(m.cos(4 * 2 * m.pi / 5), m.sin(4 * 2 * m.pi / 5)) > 0) {
      // Cascading water on the camera-facing side of the island.
      final a = 4 * 2 * m.pi / 5;
      final x = m.cos(a) * radius(a) * .94, y = m.sin(a) * radius(a) * .94;
      final top = project(x, y, ground(x,y) + 1);
      final bottom = project(x * .68, y * .68, -57);
      final fall = Path()..moveTo(top.dx, top.dy)..quadraticBezierTo(top.dx + 5, (top.dy + bottom.dy) / 2, bottom.dx, bottom.dy);
      c.drawPath(fall, p..shader = null..style = PaintingStyle.stroke..strokeWidth = 10..strokeCap = StrokeCap.round..color = const Color(0x8850b9cb));
      c.drawPath(fall, p..strokeWidth = 4..color = const Color(0xaaadf4f0));
      p.style = PaintingStyle.fill;
      for (int i = 0; i < 12; i++) {
        final f = (t * 4 + i / 12) % 1;
        final q = Offset.lerp(top, bottom, f)!;
        line(c, q, q + const Offset(0, 5), Colors.white.withValues(alpha: .35 * (1 - f)), .8);
      }
      glow(c, bottom, 15, const Color(0x446bd9db));
    }
    final groundRandom=m.Random(32);
    for(int i=0;i<280;i++){final a=groundRandom.nextDouble()*2*m.pi,r=groundRandom.nextDouble()*100;final x=m.cos(a)*r,y=m.sin(a)*r; final q=project(x,y,ground(x,y)+.5); dot(c,q,.4+groundRandom.nextDouble()*1.2,shade(grass,groundRandom.nextDouble()*.5-.18));}
    // Real activity growth is represented by distinct, depth-sorted biomes.
    for(final a in Activity.values){ final count=world.tilesFor(a); for(int i=0;i<count;i++){
      final theta=a.index*2*m.pi/5+(i%3-1)*.26; final r=43.0+(i~/3)*22+(i%3)*4;
      final x=m.cos(theta)*r,y=m.sin(theta)*r;
      faces.add((depth:depth(x,y),draw:()=>object(c,a,x,y,i)));
    }}
    for(int i=0;i<14;i++){final a=i*2*m.pi/14+.4,r=94.0;final x=m.cos(a)*r,y=m.sin(a)*r;faces.add((depth:depth(x,y),draw:()=>rock(c,project(x,y,ground(x,y)),3.0+(i%3).toDouble())));}
    // Small wildflowers and saplings give the initial world a lived-in look.
    for (int i = 0; i < 23; i++) {
      final a = i * 2.39996;
      final r = 18.0 + (i % 7) * 10;
      final x = m.cos(a) * r, y = m.sin(a) * r;
      faces.add((depth: depth(x,y), draw: () {
        final q = project(x,y,ground(x,y));
        line(c,q,q + const Offset(0,-3),const Color(0xff46694c),.7);
        dot(c,q + const Offset(0,-3),1.1, i.isEven ? const Color(0xffeadba5) : const Color(0xffcba6bb));
      }));
    }
    faces.add((depth:0,draw:()=>tree(c,project(0,0,ground(0,0)),27+m.min(18,world.level*2).toDouble(),true,9)));
    faces.sort((a,b)=>a.depth.compareTo(b.depth));for(final f in faces){f.draw();}
    for(int i=0;i<17;i++){final a=i*2*m.pi/17+phase;final q=project(m.cos(a)*21,m.sin(a)*21,21+9*m.sin(a*2));glow(c,q,5,const Color(0x55ffe1a2));dot(c,q,.8,const Color(0xffffe3ae));}
    // Birds glide across the sky in a seamless circular motion.
    for (int i = 0; i < 5; i++) {
      final a = phase + i * .28;
      final q = Offset(m.cos(a) * 115, -86 + m.sin(a) * 15 + i * 3);
      final flap = 1.5 + m.sin(phase * 12 + i) * 1.3;
      line(c,q + Offset(-4,-flap),q,const Color(0xffb5c9c2),.8);
      line(c,q,q + Offset(4,-flap),const Color(0xffb5c9c2),.8);
    }
    c.restore();
  }
  void rock(Canvas c,Offset q,double r){polygon(c,[q+Offset(-r,0),q+Offset(-r*.5,-r),q+Offset(r*.5,-r*1.2),q+Offset(r,0),q+Offset(0,r*.4)],const Color(0xff77796a));polygon(c,[q+Offset(r*.5,-r*1.2),q+Offset(r,0),q+Offset(0,r*.4)],const Color(0xff444e49));}
  void shadow(Canvas c,Offset q,double w){c.drawOval(Rect.fromCenter(center:q+const Offset(4,3),width:w,height:w*.35),p..color=const Color(0x44091118));}
  void tree(Canvas c, Offset q, double h, bool ancient, int seed) {
    shadow(c,q,h*.9);
    final sway = m.sin(phase + seed) * .65;
    final crown = q + Offset(sway,-h*.78);
    line(c,q,crown,const Color(0xff5b4939),ancient ? 5 : 2.4);
    for (int i = 0; i < 5; i++) {
      final side = i.isEven ? -1.0 : 1.0;
      line(c, q + Offset(0,-h*(.38+i*.06)), crown + Offset(side*h*.22,h*.08), const Color(0xff715a43), ancient ? 1.8 : .8);
    }
    final random = m.Random(seed);
    final base = ancient ? const Color(0xff91ba72) : const Color(0xff397652);
    for (int i = 0; i < 30; i++) {
      final a = random.nextDouble()*2*m.pi, r = random.nextDouble()*h*.36;
      final pos = crown + Offset(m.cos(a)*r,m.sin(a)*r*.65);
      final radius = h*(.10+random.nextDouble()*.09);
      final color = shade(base, random.nextDouble()*.35-.14);
      final lit = night ? shade(color,-.25) : color;
      if (ancient) {
        c.drawCircle(pos,radius,p..style=PaintingStyle.fill..color=Colors.white..shader=RadialGradient(center: const Alignment(-.5,-.6),colors:[shade(lit,.22),lit,shade(lit,-.25)]).createShader(Rect.fromCircle(center:pos,radius:radius)));
        p.shader=null;
      } else {
        dot(c,pos,radius,shade(lit,-.12));
        dot(c,pos + Offset(-radius*.12,-radius*.18),radius*.78,lit);
      }
    }
    if (ancient) {
      glow(c,crown,25,const Color(0x35d5ffad));
      for(int i=0;i<9;i++) {
        final a=i*2.39996;
        final pos=crown+Offset(m.cos(a)*h*.23,m.sin(a)*h*.14);
        dot(c,pos,.9,const Color(0xfff2e5a5));
      }
    }
  }
  void object(Canvas c,Activity a,double x,double y,int i){final q=project(x,y,ground(x,y));shadow(c,q,25);switch(a){
    case Activity.study:
      final h=25.0+i%3*8; final top=q+Offset(-4,-h),left=q+const Offset(-17,0),right=q+const Offset(17,2),front=q+const Offset(2,8);
      polygon(c,[top,left,front],const Color(0xff9aa8ac));polygon(c,[top,front,right],const Color(0xff536b76));polygon(c,[top,left+const Offset(7,-12),q+const Offset(-2,-13),q+const Offset(5,-11)],const Color(0xffe2e9df));break;
    case Activity.code:
      final h=20.0+i%4*8;final l=q+const Offset(-8,-4),r=q+const Offset(8,-4),f=q+const Offset(0,4);final up=Offset(0,-h);
      polygon(c,[l,f,f+up,l+up],const Color(0xff416673));polygon(c,[f,r,r+up,f+up],const Color(0xff243c50));polygon(c,[l+up,q+up+const Offset(0,-12),r+up,f+up],const Color(0xff9ab9b7));
      for(int j=0;j<h/5;j++){for(int k=0;k<2;k++){final pos=f+Offset(-2.0-k*3,-5.0-j*5-k*1.1);dot(c,pos,.9,night?const Color(0xffffda8e):const Color(0xffb8e7e4));}}break;
    case Activity.fitness:tree(c,q,22.0+(i%3)*5.0,false,i+71);break;
    case Activity.create:
      for(int k=0;k<3;k++){final o=q+Offset((k-1)*6.0,k==1?0:3),h=k==1?24.0:13.0;final top=o+Offset(0,-h);polygon(c,[top,o+const Offset(-5,-5),o+const Offset(-3,2),o+const Offset(3,3),o+const Offset(5,-5)],const Color(0xffc49bd1));polygon(c,[top,o+const Offset(5,-5),o+const Offset(3,3),o+const Offset(0,-4)],const Color(0xff7455a2));}glow(c,q+const Offset(0,-12),19,const Color(0x33e6a5ff));break;
    case Activity.mindful:
      c.drawOval(Rect.fromCenter(center:q,width:31,height:17),p..color=const Color(0xff3c5958));c.drawOval(Rect.fromCenter(center:q,width:26,height:12),p..color=night?const Color(0xff42818e):const Color(0xff83bec6));for(int j=0;j<3;j++){final r=(t*3+j/3)%1;c.drawOval(Rect.fromCenter(center:q,width:5+20*r,height:2+8*r),p..style=PaintingStyle.stroke..strokeWidth=.6..color=Colors.white.withValues(alpha:.3*(1-r)));}p.style=PaintingStyle.fill;rock(c,q+const Offset(11,1),3);break;
  }}
  @override bool shouldRepaint(covariant IslandPainter old)=>old.t!=t||old.angle!=angle||old.world!=world||old.zoom!=zoom||old.night!=night||old.tilt!=tilt;
}
