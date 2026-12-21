import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifera/app/lifera_app.dart';
import 'package:lifera/app/rotas.dart';
import 'package:lifera/core/acesso/acesso.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/casca/lf_casca.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/dados/exemplos.dart';
void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('(a) Rede Vida + Colaborador: sem grupo Intranet e /comunicacao → /inicio', () {
    final s = SessaoDemo(empresa: Exemplos.redeVida, perfil: Perfil.colaborador);
    expect(itensDoMenu(s).map((g) => g.$1), isNot(contains(GrupoMenu.intranet)));
    expect(redirecionar('/comunicacao', s), '/inicio');
  });

  test('(b) Rede Vida + Admin: Intranet com cadeado', () {
    final s = SessaoDemo(empresa: Exemplos.redeVida, perfil: Perfil.admin);
    final intranet = itensDoMenu(s).firstWhere((g) => g.$1 == GrupoMenu.intranet).$2;
    // +1 item na Intranet com a V2 (Publicações). R1: Tarefas saiu da Intranet (9 → 8).
    expect(intranet.length, 8);
    expect(intranet.every((i) => i.$2 == EstadoAcesso.bloqueado), isTrue);
  });

  testWidgets('(b) Rede Vida + Admin: /inicio abre o Início, sem o convite antigo', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final s = SessaoDemo(empresa: Exemplos.redeVida, perfil: Perfil.admin);
    await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/inicio'));
    await tester.pumpAndSettle();
    // I1: sem Intranet o Admin fica no Início; o convite antigo não volta.
    expect(find.text('Conhecer a Intranet'), findsNothing);
    expect(find.textContaining(s.eu.primeiroNome), findsWidgets);
    expect(find.text('Início'), findsWidgets);
  });

  test('(c) Horizonte + Colaborador: grupo Intranet com 7 itens', () {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.colaborador);
    final intranet = itensDoMenu(s).firstWhere((g) => g.$1 == GrupoMenu.intranet).$2;
    // R1: Tarefas saiu da Intranet (8 → 7).
    expect(intranet.length, 7);
    expect(intranet.every((i) => i.$2 == EstadoAcesso.liberado), isTrue);
  });

  test('(c) Horizonte + Colaborador: comunicação liberada (mural no Início)', () {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.colaborador);
    expect(s.liberado(Modulo.comunicacao), isTrue);
    expect(Modulo.values.any((m) => m.produto == Produto.intranet && s.liberado(m)), isTrue);
  });

  testWidgets('(e) Horizonte Admin: Módulos contratados mostra Intranet: 9 de 9', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/admin/modulos'));
    await tester.pumpAndSettle();
    // +1 com a V2 (Publicações) e +1 com a V10 (Administração › Intranet, produto Intranet).
    // R1: Tarefas passou a Ponto Ágil (10 → 9).
    expect(find.text('Intranet: 9 de 9'), findsOneWidget);
  });
}