import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../common/Global.dart';
import '../common/gm_localizations.dart';
import '../models/Provider/ThemeModel.dart';

class ThemeChangeRoute extends StatelessWidget{
  const ThemeChangeRoute({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(GmLocalizations.of(context).theme),
      ),
      body: ListView( //显示主题色块
        children: Global.themes.map<Widget>((e) {
          return GestureDetector(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 16),
              child: Container(
                color: e,
                height: 40,
              ),
            ),
            onTap: () {
              //主题更新后，MaterialApp会重新build
              //listen: false 表示这个 Widget 不需要监听 ThemeModel 的变化
              //因为点击后页面会自动关闭（或者用户可以返回），不需要实时更新这个页面的UI
              //这样可以避免不必要的重建，提高性能
              Provider.of<ThemeModel>(context, listen: false).theme = e;
              Navigator.pop(context);
            },
          );
        }).toList(),
      ),
    );
  }
}
