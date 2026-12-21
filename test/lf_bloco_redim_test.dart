import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifera/core/design_system/lf.dart';

/// I2: porte dos testes de `mockups-flutter/test/inicio_v5_test.dart` para a peça
/// `LfBlocoRedim` / `LfGradeRedim`. O Início ainda não monta os blocos (isso é I4).

Future<void> _abrir(WidgetTester t, double largura, Widget tela) async {
  t.view.physicalSize = Size(largura, 1200);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      theme: lfTema(),
      home: Scaffold(
        body: SingleChildScrollView(
          child: SizedBox(width: largura, child: tela),
        ),
      ),
    ),
  );
  await t.pump();
}

List<LfDefBloco> _blocos() => [
      LfDefBloco(
        'hoje',
        'Hoje na empresa',
        Icons.groups_outlined,
        const Text('conteúdo hoje'),
        descricao: 'Toda a empresa',
      ),
      LfDefBloco('equipe', 'Equipe', Icons.badge_outlined, const Text('conteúdo equipe')),
      LfDefBloco('pend', 'Pendências', Icons.inbox_outlined, const Text('conteúdo pend')),
    ];

class _DemoGrade extends StatefulWidget {
  const _DemoGrade({required this.largura});
  final double largura;

  @override
  State<_DemoGrade> createState() => _DemoGradeState();
}

class _DemoGradeState extends State<_DemoGrade> {
  final Map<String, LfTamanhoBloco> _tam = {};

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.largura >= 700)
          Align(
            alignment: Alignment.centerRight,
            child: LfBotao.contorno(
              rotulo: 'Voltar ao padrão',
              icone: Icons.restart_alt,
              pequeno: true,
              aoTocar: _tam.isEmpty ? null : () => setState(_tam.clear),
            ),
          ),
        LfGradeRedim(
          blocos: _blocos(),
          tamanhos: _tam,
          aoMudar: (id, t) => setState(() {
            if (t == LfTamanhoBloco.padrao) {
              _tam.remove(id);
            } else {
              _tam[id] = t;
            }
          }),
        ),
      ],
    );
  }
}

Finder _bloco(String titulo) =>
    find.ancestor(of: find.text(titulo), matching: find.byType(LfBlocoRedim)).first;

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  for (final w in [375.0, 800.0, 1440.0, 2560.0]) {
    testWidgets('Grade redimensionável sem overflow · ${w.toInt()}', (t) async {
      await _abrir(t, w, _DemoGrade(largura: w));
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('Folha de estados do bloco redimensionável sem overflow em 1440', (t) async {
    await _abrir(t, 1440, const LfFolhaEstadosRedim());
    expect(t.takeException(), isNull);
  });

  testWidgets('Aumentar muda a largura, o limite mínimo avisa e Voltar ao padrão restaura', (t) async {
    await _abrir(t, 1440, const _DemoGrade(largura: 1440));
    final g = await t.createGesture(kind: PointerDeviceKind.mouse);
    await g.addPointer(location: Offset.zero);
    addTearDown(g.removePointer);
    final bloco = _bloco('Hoje na empresa');
    final larguraPadrao = t.getSize(bloco).width;

    Future<void> sobre() async {
      await g.moveTo(t.getTopLeft(bloco) + const Offset(120, 20));
      await t.pump(const Duration(milliseconds: 200));
    }

    Future<void> toca(IconData ic) async {
      await sobre();
      await t.tap(find.descendant(of: bloco, matching: find.byIcon(ic)));
      await t.pump();
    }

    await toca(Icons.open_in_full);
    expect(t.getSize(bloco).width, greaterThan(larguraPadrao + 80), reason: 'Maior soma 1 coluna');
    await toca(Icons.close_fullscreen);
    expect(t.getSize(bloco).width, closeTo(larguraPadrao, 1), reason: 'voltou ao Padrão');
    await toca(Icons.close_fullscreen);
    expect(find.text('Esse é o menor tamanho'), findsOneWidget);
    await t.pump(const Duration(seconds: 3));
    expect(find.text('Esse é o menor tamanho'), findsNothing);

    await toca(Icons.open_in_full);
    expect(t.getSize(bloco).width, greaterThan(larguraPadrao + 80));
    await t.tap(find.text('Voltar ao padrão'));
    await t.pump();
    expect(t.getSize(_bloco('Hoje na empresa')).width, closeTo(larguraPadrao, 1));
  });

  testWidgets('Setas do teclado mudam o tamanho com a alça em foco', (t) async {
    await _abrir(t, 1440, const _DemoGrade(largura: 1440));
    final g = await t.createGesture(kind: PointerDeviceKind.mouse);
    await g.addPointer(location: Offset.zero);
    addTearDown(g.removePointer);
    final bloco = _bloco('Hoje na empresa');
    final larguraPadrao = t.getSize(bloco).width;
    await g.moveTo(t.getCenter(find.text('Hoje na empresa')));
    await t.pump(const Duration(milliseconds: 200));
    await t.tapAt(t.getTopRight(bloco) + const Offset(-8, 60));
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pump();
    expect(t.getSize(_bloco('Hoje na empresa')).width, greaterThan(larguraPadrao + 80));
    await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await t.pump();
    expect(t.getSize(_bloco('Hoje na empresa')).width, closeTo(larguraPadrao, 1));
  });

  testWidgets('Celular sem controles de tamanho e sem Voltar ao padrão', (t) async {
    await _abrir(t, 375, const _DemoGrade(largura: 375));
    expect(find.byIcon(Icons.open_in_full), findsNothing);
    expect(find.byIcon(Icons.close_fullscreen), findsNothing);
    expect(find.text('Voltar ao padrão'), findsNothing);
    expect(
      find.byWidgetPredicate(
        (w) => w is Semantics && (w.properties.label ?? '').startsWith('Tamanho do bloco'),
      ),
      findsNothing,
    );
  });

  testWidgets('Linha incompleta: o último bloco ocupa o que sobra', (t) async {
    await _abrir(
      t,
      1440,
      LfGradeRedim(
        blocos: [
          LfDefBloco('a', 'Bloco A', Icons.circle_outlined, const Text('a')),
          LfDefBloco('b', 'Bloco B', Icons.circle_outlined, const Text('b')),
        ],
        tamanhos: const {},
        aoMudar: (_, _) {},
      ),
    );
    final a = t.getSize(_bloco('Bloco A')).width;
    final b = t.getSize(_bloco('Bloco B')).width;
    expect(b, greaterThan(a + 80), reason: 'o último da linha incompleta fecha as 3 colunas');
  });
}
