import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifera/app/lifera_app.dart';
import 'package:lifera/app/rotas.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/design_system/lf.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/dados/exemplos.dart';
import 'package:lifera/dados/modelos.dart';
import 'package:lifera/modulos/intranet/inicio/cartoes_inicio.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('(a) visualizador: seta direita 1→2 de 4 e Esc fecha', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: LfBotao(
                rotulo: 'Abrir fotos',
                aoTocar: () => lfAbrirVisualizador(context, Exemplos.fotosConfra, 0, autor: 'Teste'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Abrir fotos'));
    await tester.pumpAndSettle();
    expect(find.textContaining('1 de 4'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(find.textContaining('2 de 4'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.textContaining('1 de 4'), findsNothing);
  });

  testWidgets('(b) enquete: voto mostra % e Mudar voto volta', (tester) async {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.colaborador);
    final post = Exemplos.publicacoes(s.empresa, s.comunicados).firstWhere((p) => p.tipo == TipoPost.enquete);
    await tester.pumpWidget(
      MaterialApp(
        home: SessaoEscopo(
          sessao: s,
          child: Scaffold(body: SingleChildScrollView(child: PostInicio(post: post))),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('mudar-voto')), findsNothing);
    await tester.tap(find.byKey(const Key('enquete-op-0')));
    await tester.pumpAndSettle();
    expect(find.textContaining('%'), findsWidgets);
    expect(find.byKey(const Key('mudar-voto')), findsOneWidget);
    await tester.tap(find.byKey(const Key('mudar-voto')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('enquete-op-0')), findsOneWidget);
    expect(find.byKey(const Key('mudar-voto')), findsNothing);
  });

  testWidgets('(c) Frase pronta preenche o compositor', (tester) async {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.colaborador);
    await tester.pumpWidget(
      MaterialApp(
        home: SessaoEscopo(
          sessao: s,
          child: const Scaffold(body: SingleChildScrollView(child: Compositor())),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Frase pronta'));
    await tester.pumpAndSettle();
    // V10: o Compositor usa as frases de Boas-vindas e Reconhecimento da Administração da Intranet.
    final frase = const ConfigIntranet().frasesDe('Boas-vindas').first;
    await tester.tap(find.text(frase));
    await tester.pumpAndSettle();
    expect(find.text(frase), findsOneWidget);
  });

  testWidgets('(d) colaborador não vê Editar nos Atalhos', (tester) async {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.colaborador);
    await tester.pumpWidget(
      MaterialApp(
        home: SessaoEscopo(sessao: s, child: const Scaffold(body: AtalhosInicio())),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Editar'), findsNothing);
  });

  testWidgets('(d) colaborador não vê Editar página no Sobre', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.colaborador);
    await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/sobre'));
    await tester.pumpAndSettle();
    expect(find.text('Editar página'), findsNothing);
  });

  testWidgets('(d) colaborador não vê Novos colaboradores na Biblioteca', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.colaborador);
    await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/biblioteca'));
    await tester.pumpAndSettle();
    expect(find.text('Novos colaboradores'), findsNothing);
  });

  test('(e) /sobre e /biblioteca liberados para colaborador Horizonte', () {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.colaborador);
    expect(redirecionar('/sobre', s), '/intranet/sobre');
    expect(redirecionar('/biblioteca', s), '/intranet/biblioteca');
  });
}