// CONTOH — bukan bagian dari main.dart tim. Pilih salah satu cara di bawah.
import 'package:flutter/material.dart';
import 'package:bumiliy_education/bumiliy_education.dart' show BumiliyEducation;

// 1) Tanpa named route: dorong halaman dari tombol/menu mana pun.
void openEducation(BuildContext context) {
  Navigator.of(context).push(BumiliyEducation.route());
}

// 2) Dengan named route: gabungkan ke `routes:` MaterialApp yang sudah ada.
//    MaterialApp(
//      routes: {
//        ...rutePunyaTim,
//        ...BumiliyEducation.routes(),          // '/bumiliy-education'
//      },
//    );
//    Navigator.of(context).pushNamed(BumiliyEducation.routeName);

// 3) Membuka langsung modul Celah Bibir & Langit-langit:
void openCleft(BuildContext context) {
  Navigator.of(context).push(BumiliyEducation.route(initialModule: 'cleft'));
}
