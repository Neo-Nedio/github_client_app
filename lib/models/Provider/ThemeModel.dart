import 'package:flutter/material.dart';

import '../../common/Global.dart';
import 'ProfileChangeNotifier.dart';

class ThemeModel extends ProfileChangeNotifier {
  // 获取当前主题，如果为设置主题，则默认使用蓝色主题
  MaterialColor get theme {
    final idx = profile.theme.toInt(); // 取出保存的索引
    if (idx < 0 || idx >= Global.themes.length) {
      return Colors.blue; // 索引无效时返回默认
    }
    return Global.themes[idx];  // 直接用索引取主题
  }

  // 主题改变后，通知其依赖项，新主题会立即生效
  set theme(MaterialColor color) {
    if (color != theme) { // 如果主题真的变化了
      final i = Global.themes.indexWhere((e) => e == color);
      profile.theme = i >= 0 ? i : 0; // 保存索引
      notifyListeners();
    }
  }
}

/*
// Global.themes 是一个 ColorSwatch 列表
const _themes = <MaterialColor>[  // MaterialColor 是 ColorSwatch 的子类
  Colors.blue,    // 每个都是一个 ColorSwatch
  Colors.cyan,
  Colors.teal,
  Colors.green,
  Colors.red,
];
Color：单个颜色（比如 #2196F3）

ColorSwatch：一整盒颜色（从浅蓝到深蓝，12支装）

MaterialColor：Flutter 预定义的、符合 Material 规范的一盒颜色
*/
