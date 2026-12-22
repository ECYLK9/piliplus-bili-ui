import 'package:flutter/widgets.dart' show Color;

abstract final class BiliColors {
  // 官方品牌主色（小电视粉 & 电视蓝）
  static const pinkLight = Color(0xFFFB7299);
  static const pinkDark = Color(0xFFFF6699);

  static const blueLight = Color(0xFF00AEEC);
  static const blueDark = Color(0xFF2CBCEB);

  static const yellow = Color(0xFFFFCC00);

  // 官方浅色模式中性色阶（彻底去除 MD3 泛光染色）
  static const bgPageLight = Color(0xFFF1F2F3);
  static const bgCardLight = Color(0xFFFFFFFF);
  static const bgSubtleLight = Color(0xFFF6F7F8);
  static const pinkSoftLight = Color(0xFFFFECF1);
  static const text1Light = Color(0xFF18191C);
  static const text2Light = Color(0xFF61666D);
  static const text3Light = Color(0xFF9499A0);
  static const lineLight = Color(0xFFE3E5E7);

  // 官方深色模式中性色阶
  static const bgPageDark = Color(0xFF0F1012);
  static const bgSurfaceDark = Color(0xFF17181A);
  static const bgCardDark = Color(0xFF1E2022);
  static const bgSubtleDark = Color(0xFF26282C);
  static const pinkSoftDark = Color(0xFF3A1C25);
  static const pinkSoftTextDark = Color(0xFFFF85A6);
  static const text1Dark = Color(0xFFF1F2F3);
  static const text2Dark = Color(0xFFA2A7AE);
  static const text3Dark = Color(0xFF757A81);
  static const lineDark = Color(0xFF2A2C30);

  // 官方推荐理由 / 已关注浅橙标签色
  static const tagOrangeBgLight = Color(0xFFFFF0E6);
  static const tagOrangeTextLight = Color(0xFFFF6633);
  static const tagOrangeBgDark = Color(0xFF3A2418);
  static const tagOrangeTextDark = Color(0xFFFF8A4C);

  static const linkCyan = Color(0xFF23E5E3);
  static const linkPurple = Color(0xFFBD89FD);
  static const linkOrange = Color(0xFFFF8E29);
  static const linkBlue = Color(0xFF23ADE5);
}
