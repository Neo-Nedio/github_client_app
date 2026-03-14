import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../dio/dio.dart';
import '../models/Provider/UserModel.dart';
import '../models/user.dart';
import '../common/Global.dart';
import '../common/gm_localizations.dart';


class LoginRoute extends StatefulWidget {
  const LoginRoute({super.key});

  @override
  _LoginRouteState createState() => _LoginRouteState();
}

class _LoginRouteState extends State<LoginRoute> {
  final TextEditingController _unameController = TextEditingController();
  final TextEditingController _pwdController = TextEditingController();

  bool pwdShow = false; // 密码是否显示（切换眼睛图标）

  final GlobalKey _formKey = GlobalKey<FormState>(); // 表单验证key

  bool _nameAutoFocus = true; // 用户名输入框是否自动获取焦点

  @override
  void initState() {
    // 自动填充上次登录的用户名，填充后将焦点定位到密码输入框
    _unameController.text = Global.profile.lastLogin ?? "";
    //有名字时自动聚焦末尾
    if (_unameController.text.isNotEmpty) {
      _nameAutoFocus = false;
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {

    var gm = GmLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(gm.login)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,//绑定key
          autovalidateMode: AutovalidateMode.onUserInteraction, // 输入时实自动验证是否合理
          child: Column(
            children: <Widget>[
              TextFormField(
                  autofocus: _nameAutoFocus,
                  controller: _unameController,
                  decoration: InputDecoration(
                    labelText: gm.userName,  // "用户名"
                    hintText: gm.userName,  // 提示文本
                    prefixIcon: Icon(Icons.person), // 左侧图标
                  ),
                  // 校验用户名（不能为空）
                  validator: (v) {
                    return v==null||v.trim().isNotEmpty ? null : gm.userNameRequired;
                  }),
              TextFormField(
                controller: _pwdController,
                autofocus: !_nameAutoFocus,
                obscureText: !pwdShow, // 密码隐藏/显示
                decoration: InputDecoration(
                    labelText: gm.password,
                    hintText: gm.password,
                    prefixIcon: Icon(Icons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(
                          pwdShow ? Icons.visibility_off : Icons.visibility),
                      onPressed: () {
                        setState(() {
                          pwdShow = !pwdShow;  // 切换密码可见性
                        });
                      },
                    )),
                //校验密码（不能为空）
                validator: (v) {
                  return v==null||v.trim().isNotEmpty ? null : gm.passwordRequired;
                },
              ),
              Padding(
                padding: const EdgeInsets.only(top: 25),
                child: ConstrainedBox(
                  constraints: BoxConstraints.expand(height: 55.0), // 固定高度，宽度铺满
                  child: ElevatedButton(
                    // color: Theme.of(context).primaryColor,
                    onPressed: _onLogin,
                    // textColor: Colors.white,
                    child: Text(gm.login),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onLogin() async {
    // 先验证各个表单字段是否合法
    if ((_formKey.currentState as FormState).validate()) {
      showLoading(context);
      User? user;
      try {
        user = await Git(context)
            .login(_unameController.text, _pwdController.text);
        // 因为登录页返回后，首页会build，所以我们传入false，这样更新user后便不触发更新。
        Provider.of<UserModel>(context, listen: false).user = user;
      } on DioException catch( e) {
        //登录失败则提示
        if (e.response?.statusCode == 401) {
          showToast("${GmLocalizations.of(context).userNameOrPasswordWrong}（请使用个人访问令牌/PAT）");
        } else {
          final status = e.response?.statusCode;
          final msg = e.message;
          showToast("网络错误${status ?? ''}：${msg ?? e.toString()}");
        }
      } finally {
        // 隐藏loading框
        Navigator.of(context).pop();
      }
      //登录成功则返回
      if (user != null) {
        Navigator.of(context).pop();
      }
    }
  }

  void showLoading(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false, // 不能点击外部关闭
      builder: (_) => const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  void showToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
