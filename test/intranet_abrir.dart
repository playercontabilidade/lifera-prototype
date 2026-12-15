import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifera/app/lifera_app.dart';
import 'package:lifera/app/rotas_intranet.dart';
import 'package:lifera/core/sessao/sessao.dart';

/// Abre o app já na Intranet em [caminho] interno (`/comunicacao`, `/galeria/x`…).
/// R0b2: ponto de entrada único dos testes que antes usavam a rota solta no principal.
Future<void> abrirIntranetEm(
  WidgetTester tester, {
  required SessaoDemo sessao,
  String caminho = '/inicio',
  Size tela = const Size(1440, 1400),
}) async {
  tester.view.physicalSize = tela;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final interno = caminho.startsWith('/intranet')
      ? caminhoInternoDaIntranet(caminho)
      : (caminho.startsWith('/') ? caminho : '/$caminho');
  final externo = (interno == '/inicio' || interno == '/') ? '/intranet' : '/intranet$interno';
  await tester.pumpWidget(LiferaApp(sessao: sessao, inicial: externo));
  await tester.pumpAndSettle();
}
