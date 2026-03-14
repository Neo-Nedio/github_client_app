import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class GmLocalizations {
  GmLocalizations(this.locale);
  final Locale locale;


  /*
  // 1. 在 MaterialApp 中注册
  MaterialApp(
  localizationsDelegates: [
  GmLocalizationsDelegate(),  // 注册代理
  ],
  // ...
  )

// 2. Flutter 在 Widget 树中建立一个 GmLocalizations 的 InheritedWidget
// 3. 任何子 Widget 都可以通过 of 方法找到它

// 4. 在页面中使用
  Text(GmLocalizations.of(context).login)  // 返回"登录"或"Login"
  */

  static GmLocalizations of(BuildContext context) {
    // 关键代码：从上下文中查找 GmLocalizations 类型的对象
    return Localizations.of<GmLocalizations>(context, GmLocalizations)!;
  }

  static const _localizedValues = <String, Map<String, String>>{
    'en': {
      'title': 'GitHub Client',
      'login': 'Login',
      'logout': 'Logout',
      'logoutTip': 'Are you sure to logout?',
      'cancel': 'Cancel',
      'yes': 'Yes',
      'language': 'Language',
      'theme': 'Theme',
      'home': 'Home',
      'auto': 'System',
      'noDescription': 'No description',
      'userName': 'User Name',
      'userNameRequired': 'User name required',
      'password': 'Password',
      'passwordRequired': 'Password required',
      'userNameOrPasswordWrong': 'User name or password is wrong',
    },
    'zh': {
      'title': 'GitHub客户端',
      'login': '登录',
      'logout': '退出登录',
      'logoutTip': '确定退出当前账号？',
      'cancel': '取消',
      'yes': '确定',
      'language': '语言',
      'theme': '主题',
      'home': '首页',
      'auto': '跟随系统',
      'noDescription': '暂无简介',
      'userName': '用户名',
      'userNameRequired': '请输入用户名',
      'password': '密码',
      'passwordRequired': '请输入密码',
      'userNameOrPasswordWrong': '用户名或密码错误',
    },
  };

  String _t(String key) {
    // 1. 根据当前locale的语言代码(如locale.languageCode = 'zh')找到对应的翻译Map
    final lang = _localizedValues[locale.languageCode]
        ?? _localizedValues['en']!;  // 如果找不到，默认用英文

    // 2. 从翻译Map中根据key找到具体文本
    return lang[key] ?? key;  // 如果找不到对应key，返回key本身
  }

  String get title => _t('title');
  String get login => _t('login');
  String get logout => _t('logout');
  String get logoutTip => _t('logoutTip');
  String get cancel => _t('cancel');
  String get yes => _t('yes');
  String get language => _t('language');
  String get theme => _t('theme');
  String get home => _t('home');
  String get auto => _t('auto');
  String get noDescription => _t('noDescription');
  String get userName => _t('userName');
  String get userNameRequired => _t('userNameRequired');
  String get password => _t('password');
  String get passwordRequired => _t('passwordRequired');
  String get userNameOrPasswordWrong => _t('userNameOrPasswordWrong');
}

class GmLocalizationsDelegate extends LocalizationsDelegate<GmLocalizations> {
  const GmLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'zh'].contains(locale.languageCode);

  @override
  Future<GmLocalizations> load(Locale locale) {
    return SynchronousFuture<GmLocalizations>(GmLocalizations(locale));
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<GmLocalizations> old) => false;
}
