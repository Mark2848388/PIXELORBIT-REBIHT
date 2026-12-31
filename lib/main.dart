import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'game/pixel_orbit_game.dart';

void main() => runApp(const PixelOrbitApp());

class PixelOrbitApp extends StatelessWidget {
  const PixelOrbitApp({super.key});
  @override
  Widget build(BuildContext context) {
    final game = PixelOrbitGame();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PIXEL ORBIT',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF080B14),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF72E6FF), secondary: Color(0xFFB18CFF)),
      ),
      home: Scaffold(body: SafeArea(child: Stack(children: [
        GameWidget<PixelOrbitGame>(game: game),
        const IgnorePointer(child: Padding(
          padding: EdgeInsets.fromLTRB(18, 14, 18, 0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('PIXEL ORBIT', style: TextStyle(letterSpacing: 3,
                  fontSize: 17, fontWeight: FontWeight.w900, color: Color(0xFFEAF7FF))),
                SizedBox(height: 3),
                Text('SECTOR 01 / NEBULA PRIME', style: TextStyle(
                  fontSize: 9, letterSpacing: 1.4, color: Color(0xFF7F9AAF))),
              ]),
              Text('CORE  ONLINE', style: TextStyle(fontSize: 10,
                letterSpacing: 1.2, color: Color(0xFF72E6FF))),
            ]),
            Spacer(),
            Center(child: Padding(padding: EdgeInsets.only(bottom: 14),
              child: Text('PROTOTYPE // DEFEND THE CORE',
                style: TextStyle(fontSize: 9, letterSpacing: 2, color: Color(0x667FA6C4))))),
          ]),
        )),
      ]))),
    );
  }
}
