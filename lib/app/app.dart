import 'package:flutter/material.dart';

import 'router.dart';
import 'theme.dart';

class JeepneyApp extends StatelessWidget {
  const JeepneyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Jeepney Route Sketcher',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      routerConfig: appRouter,
    );
  }
}
