

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../common/gm_localizations.dart';

import '../models/Provider/LocaleModel.dart';

class LanguageRoute extends StatelessWidget {
  const LanguageRoute({super.key});

  @override
  Widget build(BuildContext context) {
    var color = Theme.of(context).primaryColor;
    var localeModel = Provider.of<LocaleModel>(context);
    var gm = GmLocalizations.of(context);

    Widget _buildLanguageItem(String lan, value) {
      return ListTile(

        title: Text(
          lan,
          // color: localeModel.locale == value成立时代表当前语言，高亮显示
          style: TextStyle(color: localeModel.locale == value ? color : null),
        ),

        // 尾部图标(color: localeModel.locale == value成立时代表当前语言)
        trailing:
        localeModel.locale == value ? Icon(Icons.done, color: color) : null,

        onTap: () {
          // 此行代码会通知MaterialApp重新build
          localeModel.locale = value;
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(gm.language),
      ),
      body: ListView(
        children: <Widget>[
          _buildLanguageItem("中文简体", "zh_CN"),
          _buildLanguageItem("English", "en_US"),
          _buildLanguageItem(gm.auto, null),
        ],
      ),
    );
  }
}
