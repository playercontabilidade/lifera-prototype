import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifera/app/lifera_app.dart';
import 'package:lifera/app/rotas.dart';
import 'package:lifera/core/acesso/acesso.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/casca/lf_casca.dart';
import 'package:lifera/core/design_system/lf.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/core/util/formatos.dart';
import 'package:lifera/dados/exemplos.dart';
import 'package:lifera/modulos/intranet/inicio/mural_noticias.dart';
import 'package:lifera/modulos/intranet/intranet_modal.dart';

SessaoDemo _sessao(Empresa e, Perfil p) => SessaoDemo(empresa: e, perfil: p);

void main() {
  setUp(() => GoogleFonts.config.allowRuntimeFetching = false);

  test('mostraInicioNoMenu é verdadeiro para todos, com ou sem Intranet', () {
    for (final empresa in Exemplos.empresas) {
      for (final perfil in Perfil.values) {
        expect(mostraInicioNoMenu(_sessao(empresa, perfil)), isTrue, reason: '${empresa.nome} ${perfil.rotulo}');
      }
    }
  });

  test('/ e /inicio ficam no Início para qualquer perfil, com ou sem Intranet', () {
    for (final empresa in Exemplos.empresas) {
      for (final perfil in Perfil.values) {
        final s = _sessao(empresa, perfil);
        expect(redirecionar('/', s), '/inicio', reason: '${empresa.nome} ${perfil.rotulo} /');
        expect(redirecionar('/inicio', s), isNull, reason: '${empresa.nome} ${perfil.rotulo} /inicio');
      }
    }
  });

  test('guarda de módulo continua mandando rota oculta para /inicio', () {
    final s = _sessao(Exemplos.construtora, Perfil.colaborador);
    expect(redirecionar('/admin/modulos', s), '/inicio');
  });

  test('sem Intranet, /intranet ainda usa destinoSemIntranet', () {
    final s = _sessao(Exemplos.redeVida, Perfil.rh);
    expect(redirecionar('/intranet', s), destinoSemIntranet(s));
  });

  Future<void> abrir(WidgetTester tester, SessaoDemo s) async {
    tester.view.physicalSize = const Size(1440, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(LiferaApp(key: ValueKey('${s.empresa.id}-${s.perfil}'), sessao: s, inicial: '/inicio'));
    await tester.pumpAndSettle();
  }

  bool menuTemInicio(WidgetTester tester) {
    final menu = find.byType(LfItemRecolherMenu);
    return find
        .descendant(of: find.ancestor(of: menu, matching: find.byType(ListView)).first, matching: find.text('Início'))
        .evaluate()
        .isNotEmpty;
  }

  for (final empresa in Exemplos.empresas) {
    for (final perfil in Perfil.values) {
      testWidgets('${empresa.nome} ${perfil.rotulo}: /inicio mostra cabeçalho e item Início', (tester) async {
        final s = _sessao(empresa, perfil);
        await abrir(tester, s);
        expect(GoRouter.of(tester.element(find.byType(LfCasca))).state.uri.path, '/inicio');
        expect(menuTemInicio(tester), isTrue);
        final agora = DateTime.now();
        expect(find.text('${Fmt.saudacao(agora)}, ${s.eu.primeiroNome}'), findsOneWidget);
        expect(find.textContaining(s.empresa.nome), findsWidgets);
        // I1: o /inicio do sistema ainda não traz o feed da Intranet.
        expect(find.byType(MuralNoticias), findsNothing);
      });
    }
  }

  testWidgets('Horizonte: o feed da Intranet continua no modal', (tester) async {
    final s = _sessao(Exemplos.construtora, Perfil.admin);
    await abrir(tester, s);
    await tester.tap(find.text('Intranet'));
    await tester.pumpAndSettle();
    expect(find.byType(IntranetModal), findsOneWidget);
    expect(find.byType(MuralNoticias), findsOneWidget);
  });

  testWidgets('Rede Vida Admin: botão Intranet abre o modal com cadeados', (tester) async {
    final s = _sessao(Exemplos.redeVida, Perfil.admin);
    await abrir(tester, s);
    expect(find.text('Intranet'), findsWidgets);
    await tester.tap(find.text('Intranet').first);
    await tester.pumpAndSettle();
    expect(find.text('O que sua empresa ganha'), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline), findsWidgets);
  });
}
