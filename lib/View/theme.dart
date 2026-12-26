import 'package:flutter/material.dart';

const ink = Color(0xff142c36);
const muted = Color(0xff566670);
const line = Color(0xffdbe4ea);
const canvas = Color(0xfff4f8fb);
const brand = Color(0xff1f6fb2);
const brandMid = Color(0xff7bb2da);
const brandSoft = Color(0xffc7dff0);

/// 사용자 앱과 같은 혼잡 색
const levelFree = Color(0xff1f7a4d);
const levelNormal = Color(0xff1f6fb2);
const levelBusy = Color(0xffa85b00);
const levelFull = Color(0xffb3303c);

/// 점유율(%)로 단계를 정합니다. 사용자 앱(40/70/90%)과 같은 기준입니다.
(String, Color) congestionOf(double rate) {
  if (rate < 40) return ('여유', levelFree);
  if (rate < 70) return ('보통', levelNormal);
  if (rate < 90) return ('혼잡', levelBusy);
  return ('매우 혼잡', levelFull);
}

String comma(num value) =>
    value.round().toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => ',');

String clock(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

final adminTheme = ThemeData(
  fontFamily: 'Pretendard',
  colorScheme: ColorScheme.fromSeed(seedColor: brand, primary: brand, surface: Colors.white),
  scaffoldBackgroundColor: canvas,
  textTheme: const TextTheme(
    headlineSmall:
        TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: ink, letterSpacing: -.5),
    titleLarge:
        TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: ink, letterSpacing: -.2),
    titleMedium: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: ink),
    bodyMedium: TextStyle(fontSize: 14.5, color: ink, height: 1.5),
    bodySmall: TextStyle(fontSize: 13, color: muted, height: 1.5),
  ),
);
