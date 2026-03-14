import 'dart:collection';
import 'package:dio/dio.dart';
import '../common/Global.dart';

class CacheObject {
  CacheObject(this.response) : timeStamp = DateTime.now().millisecondsSinceEpoch;
  Response response;
  int timeStamp; // 缓存创建时间

  @override
  //用请求URI的hashCode作为缓存的唯一标识
  bool operator ==(other) {
    return response.hashCode == other.hashCode;
  }

  //将请求uri作为缓存的key
  @override
  int get hashCode => response.realUri.hashCode;
}

/*options 是 请求配置对象，包含了本次 HTTP 请求的所有信息。

// 额外参数
options.extra["refresh"]     // 是否下拉刷新
options.extra["list"]        // 是否是列表请求
options.extra["noCache"]     // 是否禁用缓存
options.extra["cacheKey"]    // 自定义缓存key

// 请求信息
options.method               // 请求方法（判断是否为GET）
options.uri                  // 完整URI（用作缓存key）
options.path                 // 请求路径（用于列表缓存删除）*/

/*handler 是 请求处理器，它控制请求流程的"开关"。有三个核心方法：
├─ handler.next()    → 继续发送请求 → 服务器
├─ handler.resolve() → 直接返回缓存数据 → 不发送请求
└─ handler.reject()  → 直接返回错误 → 请求失败*/

class NetCache extends Interceptor {
  // 为确保迭代器顺序和对象插入时间一致顺序一致，我们使用LinkedHashMap
  var cache = LinkedHashMap<String, CacheObject>();

  @override
  onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    //检查是否启用缓存
    if (!Global.profile.cache!.enable) {
      return handler.next(options); // 未启用，直接放行
    }
    // refresh标记是否是"下拉刷新"
    bool refresh = options.extra["refresh"] == true;
    //如果是下拉刷新，先删除相关缓存
    if (refresh) {
      if (options.extra["list"] == true) {
        //若是列表，则只要url中包含当前path的缓存全部删除（简单实现，并不精准）
        cache.removeWhere((key, v) => key.contains(options.path));
      } else {
        // 如果不是列表，则只删除uri相同的缓存
        delete(options.uri.toString());
      }
      return handler.next(options);
    }
    // 处理GET请求缓存
    if (options.extra["noCache"] != true &&
        options.method.toLowerCase() == 'get') {
      String key = options.extra["cacheKey"] ?? options.uri.toString();
      var cacheObject = cache[key];
      if (cacheObject  != null) {
        //若缓存未过期，则返回缓存内容
        if ((DateTime.now().millisecondsSinceEpoch - cacheObject .timeStamp) / 1000 <
            Global.profile.cache!.maxAge) {
          //返回缓存的response
          return handler.resolve(cacheObject .response);
        } else {
          //若已过期则删除缓存，继续向服务器请求
          cache.remove(key);
        }
      }
    }

    //上面情况都不符合，正常处理请求
    handler.next(options);
  }

  @override
  onResponse(Response response, ResponseInterceptorHandler handler) async {
    // 如果启用缓存，将返回结果保存到缓存
    if (Global.profile.cache!.enable) {
      _saveCache(response);
    }
    handler.next(response);
  }

  _saveCache(Response object) {
    RequestOptions options = object.requestOptions;
    if (options.extra["noCache"] != true &&
        options.method.toLowerCase() == "get") {
      // 如果缓存数量超过最大数量限制，则先移除最早的一条记录
      if (cache.length == Global.profile.cache!.maxCount) {
        cache.remove(cache.keys.first);
      }
      String key = options.extra["cacheKey"] ?? options.uri.toString();
      cache[key] = CacheObject(object);
    }
  }

  void delete(String key) {
    cache.remove(key);
  }
}
