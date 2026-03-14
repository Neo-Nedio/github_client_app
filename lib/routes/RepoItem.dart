
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/Provider/ThemeModel.dart';
import '../models/repo.dart';
import '../common/gm_localizations.dart';

class RepoItem extends StatefulWidget {
  // 将`repo.id`作为RepoItem的默认key
  RepoItem(this.repo) : super(key: ValueKey(repo.id));

  final Repo repo;

  @override
  _RepoItemState createState() => _RepoItemState();
}

class _RepoItemState extends State<RepoItem> {
  @override
  Widget build(BuildContext context) {
    var subtitle;
    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: Material(
        color: Provider.of<ThemeModel>(context).theme,
        shape: BorderDirectional(
          bottom: BorderSide(  // 只设置底部边框
            color: Theme.of(context).dividerColor,  // 使用主题的分割线颜色
            width: .5,  // 边框宽度 0.5 像素
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(top: 0.0, bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ListTile(
                dense: true, // 紧凑模式，减少垂直间距
                leading: gmAvatar(
                  //项目owner头像
                  widget.repo.owner.avatar_url,
                  width: 24.0,
                  borderRadius: BorderRadius.circular(12),
                ),
                title: Text(
                  widget.repo.owner.login,
                  style: TextStyle(
                    fontSize: 12.6,
                  ),
                ),
                subtitle: subtitle, // 未使用，预留
                trailing: Text(widget.repo.language??'--'), //// 编程语言，如 "Dart"
              ),
              // 构建项目标题和简介
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      widget.repo.fork // fork 的仓库显示完整名称 "owner/repo"
                          ? widget.repo.full_name
                          : widget.repo.name,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        fontStyle: widget.repo.fork
                            ? FontStyle.italic // fork 的仓库用斜体
                            : FontStyle.normal,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 12),
                      child: Text(
                        widget.repo.description,
                        maxLines: 3,//最多显示三行
                        style: TextStyle(
                          height: 1.15,
                          color: Colors.blueGrey[700],
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // 构建卡片底部信息
              _buildBottom()
            ],
          ),
        ),
      ),
    );
  }

  // 构建卡片底部信息
  Widget _buildBottom() {
    const paddingWidth = 10;
    //IconTheme 是一个用于统一设置后代所有图标样式的 InheritedWidget,这里的任何 Icon 都会继承这些样式
    return IconTheme(
      data: IconThemeData(
        color: Colors.grey,
        size: 15,
      ),
      child: DefaultTextStyle(
        style: TextStyle(color: Colors.grey, fontSize: 12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Builder(builder: (context) {
            var children = <Widget>[
              Icon(Icons.star),  // Star 图标
              Text(" ${widget.repo.stargazers_count
                      .toString()
                      .padRight(paddingWidth)}"),  // padRight(10) 在数字后面添加空格，保证对齐
              Icon(Icons.info_outline), // Issues 图标
              Text(" ${widget.repo.open_issues_count
                      .toString()
                      .padRight(paddingWidth)}"), // padRight(10) 在数字后面添加空格，保证对齐
              Icon(Icons.call_split), // Fork 图标（用 call_split 替代）
              Text(widget.repo.forks_count
                        .toString()
                        .padRight(paddingWidth)),
            ];

            if (widget.repo.fork) {
              children.add(Text("Forked".padRight(paddingWidth)));
              // 显示：⭐ 1.2k ℹ️ 23 🔀 456 Forked
            }

            if (widget.repo.private == true) {
              children.addAll(<Widget>[
                Icon(Icons.lock),
                Text(" private".padRight(paddingWidth))
                // 显示：⭐ 1.2k ℹ️ 23 🔀 456 🔒 private
              ]);
            }
            return Row(children: children);
          }),
        ),
      ),
    );
  }
}

Widget gmAvatar(String url, {
  double width = 30,
  double? height,
  BoxFit? fit,
  BorderRadius? borderRadius,
}) {
  //ClipRRect 是 Flutter 中用于裁剪子组件为圆角矩形的 widget
  return ClipRRect(
    borderRadius: borderRadius ?? BorderRadius.circular(2),
    child: Image.network(
      url,
      width: width,
      height: height,
      fit: fit ?? BoxFit.cover,
      // 关键：网络图片加载失败时的备用方案
      errorBuilder: (context, error, stack) => Image.asset(
        "imgs/avatar-default.png",
        width: width,
        height: height,
        fit: fit ?? BoxFit.cover,
      ),
    ),
  );
}
