import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifera/app/lifera_app.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/design_system/lf_tokens.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/dados/exemplos.dart';
import 'package:lifera/dados/modelos.dart';
import 'package:lifera/modulos/intranet/inicio/mural_noticias.dart';
import 'package:lifera/modulos/intranet/inicio/cartoes_inicio.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('(a) Início Horizonte: mural, ponto, humor (colab) e publicar nesta ordem', (tester) async {
    tester.view.physicalSize = const Size(1440, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.colaborador);
    // I1: o feed da Intranet ficou no modal; o /inicio do sistema é outra tela.
    await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/intranet'));
    await tester.pumpAndSettle();

    final mural = tester.getTopLeft(find.byType(MuralNoticias));
    final ponto = tester.getTopLeft(find.byType(FaixaTrabalho));
    final humor = tester.getTopLeft(find.text('Como você está hoje?'));
    final publicar = tester.getTopLeft(find.textContaining('Compartilhe algo'));
    expect(mural.dy < ponto.dy, isTrue);
    expect(ponto.dy < humor.dy, isTrue);
    expect(humor.dy < publicar.dy, isTrue);
  });

  testWidgets('(b) Atalhos, Próximos eventos e aniversariantes hoje não aparecem; uma coluna', (tester) async {
    tester.view.physicalSize = const Size(1920, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    // I1: mural e posts continuam no Início da Intranet, agora em /intranet.
    await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/intranet'));
    await tester.pumpAndSettle();

    expect(find.text('Atalhos'), findsNothing);
    expect(find.text('Próximos eventos'), findsNothing);
    expect(find.textContaining('aniversariantes hoje'), findsNothing);
    expect(find.textContaining('aniversariante hoje'), findsNothing);

    final posts = find.byType(PostInicio);
    expect(posts, findsWidgets);
    final ys = [for (final e in posts.evaluate()) tester.getTopLeft(find.byWidget(e.widget)).dy]..sort();
    for (var i = 1; i < ys.length; i++) {
      expect(ys[i] > ys[i - 1], isTrue, reason: 'posts devem empilhar, não ficar lado a lado');
    }

    final muralBox = tester.renderObject<RenderBox>(find.byType(MuralNoticias));
    // Modal: margem 32, menu recolhido 64, padding da página 32 em tela larga.
    final esperado = 1920 - 2 * LfMedidas.e32 - LfMedidas.menuRecolhido - 2 * LfMedidas.e32;
    expect(muralBox.size.width, esperado);
    final postBox = tester.renderObject<RenderBox>(posts.first);
    expect(postBox.size.width, esperado);
  });

  testWidgets('(b2) carinha registra humor; Admin e RH não veem a faixa', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final colab = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.colaborador);
    // I1: a faixa de humor do feed continua no Início da Intranet.
    await tester.pumpWidget(LiferaApp(sessao: colab, inicial: '/intranet'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(Humor.bom.rotulo));
    await tester.pumpAndSettle();
    expect(colab.humorHoje, Humor.bom);
    expect(find.textContaining('Obrigado!'), findsOneWidget);

    for (final p in [Perfil.admin, Perfil.rh]) {
      final s = SessaoDemo(empresa: Exemplos.construtora, perfil: p);
      await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/intranet'));
      await tester.pumpAndSettle();
      expect(find.text('Como você está hoje?'), findsNothing);
    }
  });

  testWidgets('(c) seta do mural passa de 1 de N para 2 de N', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    // I1: o mural de notícias ficou no Início da Intranet.
    await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/intranet'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('mural-contador')), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('mural-contador'))).data, startsWith('1 de '));
    await tester.tap(find.byTooltip('Próxima notícia'));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.byKey(const Key('mural-contador'))).data, startsWith('2 de '));
  });

  testWidgets('(d) com disableAnimations o mural não passa sozinho', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true, size: Size(1440, 1200)),
        // I1: o mural da Intranet abre em /intranet.
        child: LiferaApp(sessao: s, inicial: '/intranet'),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.byKey(const Key('mural-contador'))).data, startsWith('1 de '));
    await tester.pump(const Duration(seconds: 8));
    expect(tester.widget<Text>(find.byKey(const Key('mural-contador'))).data, startsWith('1 de '));
  });
}
