import 'package:flutter/material.dart';
import 'package:github_client_app/widgets/MyApp.dart';

import 'common/Global.dart';

void main() {
  Global.init().then((e) => runApp(MyApp()));
}


