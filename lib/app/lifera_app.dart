import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import '../core/design_system/lf.dart';
import '../core/sessao/sessao.dart';
import 'rotas.dart';

class LiferaApp extends StatefulWidget {
  const LiferaApp({super.key, this.sessao, this.inicial = '/inicio'});

  final SessaoDemo? sessao;
  final String inicial;

  @override
  State<LiferaApp> createState() => _LiferaAppState();
}

class _LiferaAppState extends State<LiferaApp> {
  late final SessaoDemo _sessao = widget.sessao ?? SessaoDemo();
  late final GoRouter _rotas = criarRotas(_sessao, inicial: widget.inicial);

  @override
  Widget build(BuildContext context) {
    return SessaoEscopo(
      sessao: _sessao,
      child: MaterialApp.router(
        title: 'Lifera',
        debugShowCheckedModeBanner: false,
        theme: lfTema(),
        routerConfig: _rotas,
        locale: const Locale('pt', 'BR'),
        supportedLocales: const [Locale('pt', 'BR')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
      ),
    );
  }
}
