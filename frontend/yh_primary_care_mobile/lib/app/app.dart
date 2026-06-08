import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'router.dart';
import 'theme.dart';

class YHPrimaryCare extends ConsumerWidget {
  const YHPrimaryCare({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,

      title: 'YH Primary Care',

      theme: AppTheme.light(),

      routerConfig: router,
    );
  }
}
