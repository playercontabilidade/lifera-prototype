import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifera/core/design_system/lf.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('LfAvatar com o mesmo id tem a mesma cor', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Row(
            children: [
              LfAvatar(id: 'a', nome: 'Ana Lima'),
              LfAvatar(id: 'a', nome: 'Ana Lima'),
            ],
          ),
        ),
      ),
    );
    final containers = tester
        .widgetList<Container>(find.byType(Container))
        .where((c) {
          final d = c.decoration;
          return d is BoxDecoration && d.shape == BoxShape.circle;
        })
        .toList();
    expect(containers.length, 2);
    expect((containers[0].decoration as BoxDecoration).color, (containers[1].decoration as BoxDecoration).color);
  });

  testWidgets('LfFileiraAvatares com 3 pessoas tem largura 28 + 2 × 28 × 0,82', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: LfFileiraAvatares(pessoas: [('1', 'Ana'), ('2', 'Bia'), ('3', 'Caio')]),
          ),
        ),
      ),
    );
    final size = tester.getSize(find.byType(LfFileiraAvatares));
    expect(size.width, closeTo(28 + 2 * 28 * 0.82, 0.01));
  });

  testWidgets('LfReacao mostra o total e troca o ícone quando ativo', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LfReacao(
            icone: Icons.thumb_up_outlined,
            iconeAtivo: Icons.thumb_up,
            rotulo: 'Curtir',
            total: 7,
            ativo: false,
            aoTocar: () {},
          ),
        ),
      ),
    );
    expect(find.text('7'), findsOneWidget);
    expect(find.byIcon(Icons.thumb_up_outlined), findsOneWidget);
    expect(find.byIcon(Icons.thumb_up), findsNothing);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LfReacao(
            icone: Icons.thumb_up_outlined,
            iconeAtivo: Icons.thumb_up,
            rotulo: 'Curtir',
            total: 8,
            ativo: true,
            aoTocar: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('8'), findsOneWidget);
    expect(find.byIcon(Icons.thumb_up), findsOneWidget);
    expect(find.byIcon(Icons.thumb_up_outlined), findsNothing);
  });

  testWidgets('LfAbas: tocar na segunda chama aoTrocar e só a selecionada tem Semantics selected', (tester) async {
    String? trocou;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              final sel = trocou ?? 'a';
              return LfAbas<String>(
                abas: const [
                  LfAba('a', 'Alpha', contagem: 1),
                  LfAba('b', 'Beta', contagem: 2),
                  LfAba('c', 'Gama', contagem: 3),
                ],
                selecionada: sel,
                aoTrocar: (v) => setState(() => trocou = v),
              );
            },
          ),
        ),
      ),
    );

    final beta = find.bySemanticsLabel('Beta, 2');
    expect(tester.getSemantics(find.bySemanticsLabel('Alpha, 1')).flagsCollection.isSelected, Tristate.isTrue);
    expect(tester.getSemantics(beta).flagsCollection.isSelected, Tristate.isFalse);

    await tester.tap(beta);
    await tester.pumpAndSettle();

    expect(trocou, 'b');
    expect(tester.getSemantics(find.bySemanticsLabel('Alpha, 1')).flagsCollection.isSelected, Tristate.isFalse);
    expect(tester.getSemantics(find.bySemanticsLabel('Beta, 2')).flagsCollection.isSelected, Tristate.isTrue);
  });

  testWidgets('LfLinhaDado com copiar mostra o botão Copiar e-mail', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: LfLinhaDado(
            icone: Icons.mail_outline,
            rotulo: 'E-mail',
            valor: 'ana@lifera.com',
            copiar: 'ana@lifera.com',
          ),
        ),
      ),
    );
    expect(find.byTooltip('Copiar e-mail'), findsOneWidget);
  });

  testWidgets('LfTituloGrupo.espaco() tem a mesma altura de LfTituloGrupo e não mostra texto', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              LfTituloGrupo('X', key: Key('titulo')),
              LfTituloGrupo.espaco(key: Key('espaco')),
            ],
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byKey(const Key('espaco'))).height, tester.getSize(find.byKey(const Key('titulo'))).height);
    expect(find.text('X'), findsOneWidget);
    final invisivel = tester.widget<Visibility>(
      find.descendant(of: find.byKey(const Key('espaco')), matching: find.byType(Visibility)),
    );
    expect(invisivel.visible, isFalse);
    expect(invisivel.maintainSize, isTrue);
  });

  testWidgets('LfLayoutLateral empilha abaixo de 960 px', (tester) async {
    await tester.binding.setSurfaceSize(const Size(500, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: LfLayoutLateral(
            principal: SizedBox(key: Key('principal'), height: 40, child: Text('principal')),
            lateral: SizedBox(key: Key('lateral'), height: 40, child: Text('lateral')),
          ),
        ),
      ),
    );
    final p = tester.getTopLeft(find.byKey(const Key('principal')));
    final l = tester.getTopLeft(find.byKey(const Key('lateral')));
    expect(l.dy, greaterThan(p.dy));
  });

  testWidgets('LfGrade com largura mínima 300 dá 1, 3 e 6 colunas', (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));

    Future<int> primeiraLinha(double largura) async {
      await tester.binding.setSurfaceSize(Size(largura, 800));
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LfGrade(
              larguraMinima: 300,
              filhos: [
                for (var i = 0; i < 8; i++) SizedBox(key: ValueKey('g$i'), height: 20),
              ],
            ),
          ),
        ),
      );
      final tops = [for (var i = 0; i < 8; i++) tester.getTopLeft(find.byKey(ValueKey('g$i'))).dy];
      final primeira = tops.reduce((a, b) => a < b ? a : b);
      return tops.where((y) => (y - primeira).abs() < 1).length;
    }

    expect(await primeiraLinha(320), 1);
    expect(await primeiraLinha(1000), 3);
    expect(await primeiraLinha(1920), 6);

    final larguraPrimeiro = tester.getSize(find.byKey(const ValueKey('g0'))).width;
    final larguraSetimo = tester.getSize(find.byKey(const ValueKey('g6'))).width;
    expect(larguraSetimo, closeTo(larguraPrimeiro, 0.5));
  });

  testWidgets('LfPagina em 2560 px usa a largura toda menos o padding', (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(2560, 800));
    await tester.pumpWidget(
      const MaterialApp(
        home: LfPagina(filhos: [SizedBox(key: Key('conteudo'), height: 40)]),
      ),
    );
    expect(tester.getSize(find.byKey(const Key('conteudo'))).width, 2560 - 2 * 32);
  });

  testWidgets('lfAbrirModal não tem X e o título é branco', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(builder: (context) {
          return LfBotao(
            rotulo: 'Abrir',
            aoTocar: () => lfAbrirModal(context, titulo: 'Trocar perfil', corpo: const Text('corpo')),
          );
        }),
      ),
    ));
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.close), findsNothing);
    expect(tester.widget<Text>(find.text('Trocar perfil')).style?.color, Colors.white);
  });

  testWidgets('lfAbrirModal mostra o subtítulo na faixa', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(builder: (context) {
          return LfBotao(
            rotulo: 'Abrir',
            aoTocar: () => lfAbrirModal(context, titulo: 'Título', subtitulo: 'x', corpo: const Text('corpo')),
          );
        }),
      ),
    ));
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    expect(find.text('x'), findsOneWidget);
  });

  testWidgets('modal de formulário não fecha no clique fora e Cancelar fecha', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(builder: (context) {
          return LfBotao(
            rotulo: 'Abrir',
            aoTocar: () => lfAbrirModal(context, titulo: 'Reservar', formulario: true, corpo: const Text('corpo')),
          );
        }),
      ),
    ));
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text('Reservar'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text('Reservar'), findsNothing);
  });

  testWidgets('LfKpi não tem filete de 3 px', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: LfKpi(rotulo: 'Pessoas', valor: '24'))));
    bool filete(RenderObject o) {
      if (o is RenderBox && o.hasSize && o.size.height == 3 && o.size.width > 20) return true;
      var achou = false;
      o.visitChildren((c) {
        if (filete(c)) achou = true;
      });
      return achou;
    }

    expect(filete(tester.renderObject(find.byType(LfKpi))), isFalse);
  });

  testWidgets('validar falso não fecha nem confirma; verdadeiro fecha e confirma', (tester) async {
    var chamou = false;
    var libera = false;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(builder: (context) {
          return LfBotao(
            rotulo: 'Abrir',
            aoTocar: () => lfAbrirModal(
              context,
              titulo: 'Confirmar',
              corpo: const Text('corpo'),
              rotuloAcao: 'Salvar',
              validar: () => libera,
              aoConfirmar: () => chamou = true,
            ),
          );
        }),
      ),
    ));
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(chamou, isFalse);
    expect(find.text('Confirmar'), findsOneWidget);

    libera = true;
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(chamou, isTrue);
    expect(find.text('Confirmar'), findsNothing);
  });
}
