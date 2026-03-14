import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import '../models/Provider/LocaleModel.dart';
import '../models/Provider/ThemeModel.dart';
import '../models/Provider/UserModel.dart';
import '../routes/LanguageRoute.dart';
import '../routes/LoginRoute.dart';
import '../routes/ThemeChangeRoute.dart';
import '../routes/home_page.dart';
import '../common/gm_localizations.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    //向整个应用注入三个全局状态模型，让任何子组件都能访问这些状态
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeModel()),
        ChangeNotifierProvider(create: (_) => UserModel()),
        ChangeNotifierProvider(create: (_) => LocaleModel()),
      ],
      //用Consumer2监听两个Model的变化，当它们改变时重新构建MaterialApp
      child: Consumer2<ThemeModel, LocaleModel>(
        builder: (BuildContext context, themeModel, localeModel, child) {
          return MaterialApp(
            theme: ThemeData(
              primarySwatch: themeModel.theme,// 动态主题
            ),
            onGenerateTitle: (context){
              return GmLocalizations.of(context).title;
            },
            home: HomeRoute(),

/*         // LocaleModel - 专注状态管理
              - 只负责保存和提供语言选择
          - 不关心具体翻译内容
          - 可被其他组件复用

           // GmLocalizations - 专注翻译
          - 只负责根据locale提供翻译
          - 不关心locale从哪里来
          - 可被不同的LocaleModel使用*/

            locale: localeModel.getLocale(), // 动态语言



            //我们只支持美国英语和中文简体
            //用于localeResolutionCallback
            supportedLocales: [
              const Locale('en', 'US'), // 美国英语
              const Locale('zh', 'CN'), // 中文简体
              //其他Locales
            ],
            localizationsDelegates: [
              GlobalMaterialLocalizations.delegate,   // 提供Material组件的本地化文本（如对话框的"OK"、"Cancel"）
              GlobalWidgetsLocalizations.delegate,    // 提供Widget的本地化（如方向、日期格式）
              GmLocalizationsDelegate(),              // 自定义本地化
            ],
            //localeResolutionCallback 是在 每次 MaterialApp 重建时 都会触发。
            localeResolutionCallback: (_locale, supportedLocales) {
              if (localeModel.getLocale() != null) {
                //如果已经选定语言，则不跟随系统
                return localeModel.getLocale();
              } else {
                //跟随系统
                Locale locale;
                //从支持语言中寻找
                if (supportedLocales.contains(_locale)) {
                  locale= _locale!;
                } else {
                  //如果系统语言不是中文简体或美国英语，则默认使用美国英语
                  locale= Locale('en', 'US');
                }
                return locale;
              }
            },
            // 注册路由表
            routes: <String, WidgetBuilder>{
              "login": (context) => LoginRoute(),
              "themes": (context) => ThemeChangeRoute(),
              "language": (context) => LanguageRoute(),
            },
          );
        },
      ),
    );
  }
}
