import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../dio/dio.dart';
import '../models/Provider/UserModel.dart';
import '../models/repo.dart';
import '../common/gm_localizations.dart';
import 'MyDrawer.dart';
import 'RepoItem.dart';

class HomeRoute extends StatefulWidget {
  const HomeRoute({super.key});

  @override
  _HomeRouteState createState() => _HomeRouteState();
}

class _HomeRouteState extends State<HomeRoute> {
  static const loadingTag = "##loading##"; //表尾标记
  var _items = <Repo>[Repo()..name = loadingTag];  // 仓库列表数据
  bool hasMore = true;  // 是否还有更多数据
  int page = 1;  // 当前页码
  bool _loading = false;  // 是否正在加载

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(GmLocalizations.of(context).home),
      ),
      body: _buildBody(), // 构建主页面
      drawer: MyDrawer(), //抽屉菜单
    );
  }

  Widget _buildBody() {
    UserModel userModel = Provider.of<UserModel>(context);
    if (!userModel.isLogin) {
      //用户未登录，显示登录按钮
      return Center(
        child: ElevatedButton(
          child: Text(GmLocalizations.of(context).login),
          onPressed: () => Navigator.of(context).pushNamed("login"),
        ),
      );
    } else {
      //已登录，则显示项目列表
      return RefreshIndicator(
        onRefresh: _onRefresh,
        child: ListView.separated(
          itemCount: _items.length,
          itemBuilder: (context, index) {
            //如果到了表尾
            if (_items[index].name == loadingTag) {
              //不足指定条数，继续获取数据
              if (hasMore) {
                //获取数据
                _retrieveData();
                //加载时显示loading
                return Container(
                  padding: const EdgeInsets.all(16.0),
                  alignment: Alignment.center,
                  child: SizedBox(
                    width: 24.0,
                    height: 24.0,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.0,
                      valueColor: AlwaysStoppedAnimation(
                        Theme.of(context).primaryColor,
                      ),
                    ),
                  ),
                );
              } else {
                //没有更多数据
                return Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(16.0),
                  child: const Text(
                    "没有更多了",
                    style: TextStyle(color: Colors.grey),
                  ),
                );
              }
            }
            //显示仓库列表项
            return RepoItem(_items[index]);
          },
          separatorBuilder: (context, index) => const Divider(height: .0),
        ),
      );
    }
  }

  Future<void> _onRefresh() async {
    if (_loading) return;
    hasMore = true;
    //把当前页面重置为第一页
    page = 1;
    _items = <Repo>[Repo()..name = loadingTag];
    setState(() {});
    try {
      final data = await Git(context).getRepos(
        queryParameters: {'page': 1, 'per_page': 20},
        refresh: true,
      );
      hasMore = data.length == 20;
      setState(() {
        _items.insertAll(_items.length - 1, data);
        page++;
      });
    } catch (_) {
      hasMore = false;
      setState(() {});
    }
  }

  //请求数据
  void _retrieveData() async {
    if (_loading) return;
    _loading = true;
    try {
      var data = await Git(context).getRepos(
        queryParameters: {
          'page': page,
          'per_page': 20,
        },
      );
      hasMore = data.length == 20;
      setState(() {
        //把得到的数据加入，并且移向下一页
        _items.insertAll(_items.length - 1, data);
        page++;
      });
    } catch (e) {
      hasMore = false;
      setState(() {});
    } finally {
      _loading = false;
    }
  }
}

