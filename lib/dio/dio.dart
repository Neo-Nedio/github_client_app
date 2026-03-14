import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import '../common/Global.dart';
import '../models/repo.dart';
import '../models/user.dart';

class Git {
  // 在网络请求过程中可能会需要使用当前的context信息，比如在请求失败时
  // 打开一个新路由，而打开新路由需要context信息。
  Git([this.context]) {
    //在响应（response）中，可以通过 response.requestOptions 拿到当时请求的 options，从而获取到 context
    _options = Options(extra: {"context": context});
  }

  BuildContext? context;      // 用于UI操作的上下文
  late Options _options;       // 每个实例自己的配置

  static Map<String, dynamic> _buildDefaultHeaders() {
    final headers = <String, dynamic>{
      // GitHub API 需要的特殊 headers
      HttpHeaders.acceptHeader: "application/vnd.github.squirrel-girl-preview,"
          "application/vnd.github.symmetra-preview+json",
      'X-GitHub-Api-Version': '2022-11-28',
    };
    // 浏览器环境禁止设置 user-agent 头，避免 Web 报 Refused to set unsafe header
    if (!kIsWeb) {
      headers[HttpHeaders.userAgentHeader] = "github_client_app";
    }
    return headers;
  }

  static Dio dio = Dio(BaseOptions(
    baseUrl: 'https://api.github.com/',
    headers: _buildDefaultHeaders(),
  ));

  List<Repo> _parseRepos(List data) {
    return data.map((e) {
      final m = Map<String, dynamic>.from(e as Map<String, dynamic>);
      if (m['description'] == null) {
        m['description'] = '';
      }
      return Repo.fromJson(m);
    }).toList();
  }

  static void init() {
    // 添加缓存插件（拦截器）
    dio.interceptors.add(Global.netCache);

    // 设置用户token（可能为null，代表未登录）
    dio.options.headers[HttpHeaders.authorizationHeader] = Global.profile.token;

    /*// 在调试模式下需要抓包调试，所以我们使用代理，并禁用HTTPS证书校验
    if (!Global.isRelease) {
      (dio.httpClientAdapter as DefaultHttpClientAdapter).onHttpClientCreate =
          (client) {
        // client.findProxy = (uri) {
        //   return 'PROXY 192.168.50.154:8888';
        // };
        //代理工具会提供一个抓包的自签名证书，会通不过证书校验，所以我们禁用证书校验
        client.badCertificateCallback =
            (X509Certificate cert, String host, int port) => true;
      };
    }*/
  }

  // 登录接口，登录成功后返回用户信息
  Future<User> login(String login, String pwd) async {
    login = login.trim();
    pwd = pwd.trim();
    // 优先尝试以 Token 方式认证，其次回退到 Basic（用户名:密码）
    // GitHub 推荐使用 PAT；若用户仍输入账号密码，则回退尝试 Basic。
    final authToken = 'token $pwd';
    final authBasic = 'Basic ${base64.encode(utf8.encode('$login:$pwd'))}';

    Response r;
    try {
      r = await dio.get(
        "/user",
        options: _options.copyWith(headers: {
          HttpHeaders.authorizationHeader: authToken
        }, extra: {
          "noCache": true,
        }),
      );
      dio.options.headers[HttpHeaders.authorizationHeader] = authToken;
      Global.profile.token = authToken;
    } on DioError catch (e) {
      if (e.response?.statusCode == 401) {
        // token 失败则回退 Basic
        r = await dio.get(
          "/user",
          options: _options.copyWith(headers: {
            HttpHeaders.authorizationHeader: authBasic
          }, extra: {
            "noCache": true,
          }),
        );
        dio.options.headers[HttpHeaders.authorizationHeader] = authBasic;
        Global.profile.token = authBasic;
      } else {
        rethrow;
      }
    }
    //登录成功后更新公共头（authorization），此后的所有请求都会带上用户身份信息
    // 3. 登录成功后的处理
    // 3.1 上面已设置全局认证头

    // 3.2 清空所有缓存（用户变了，旧用户的缓存失效）
    Global.netCache.cache.clear();

    // 3.3 上面已保存 token 到本地配置（重启APP后依然有效）

    // 3.4 返回用户信息
    return User.fromJson(r.data);
  }

  //获取用户项目列表
  Future<List<Repo>> getRepos({
    Map<String, dynamic>? queryParameters, //query参数，用于接收分页信息
    refresh = false,
  }) async {
    if (refresh) {
      // 列表下拉刷新，需要删除缓存（拦截器中会读取这些信息）
      _options.extra!.addAll({"refresh": true, "list": true});
    }
    // 优先请求 /user/repos（含私有仓库，依赖权限）
    try {
      final qp0 = <String, dynamic>{...?queryParameters};
      qp0.putIfAbsent('per_page', () => 20);
      qp0.putIfAbsent('visibility', () => 'all');
      qp0.putIfAbsent('affiliation', () => 'owner,collaborator,organization_member');
      final r = await dio.get<List>(
        "user/repos",
        queryParameters: qp0,
        options: _options,
      );
      final data = r.data ?? const [];
      if (data.isNotEmpty) {
        return _parseRepos(data);
      }
    } catch (_) {
      // 忽略，回退到公开仓库列表
    }
    // 回退到公开仓库列表：/users/{login}/repos（不依赖 repo 私有权限，仅返回公开仓库）
    final login = Global.profile.user?.login;
    if (login != null && login.isNotEmpty) {
      final qp = <String, dynamic>{...?queryParameters};
      qp.putIfAbsent('per_page', () => 20);
      qp.putIfAbsent('type', () => 'all');
      qp.putIfAbsent('sort', () => 'updated');
      final r2 = await dio.get<List>(
        "users/$login/repos",
        queryParameters: qp,
        options: _options,
      );
      final data2 = r2.data ?? const [];
      if (data2.isNotEmpty) {
        return _parseRepos(data2);
      }
      // 再回退：显示用户标星列表，提升“空列表”体验
      final r3 = await dio.get<List>(
        "user/starred",
        queryParameters: {'per_page': qp['per_page'] ?? 20, 'sort': 'updated'},
        options: _options,
      );
      final data3 = r3.data ?? const [];
      if (data3.isNotEmpty) {
        return _parseRepos(data3);
      }
    }
    return const <Repo>[];
  }
}
