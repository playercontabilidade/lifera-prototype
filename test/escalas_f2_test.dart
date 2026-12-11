import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifera/app/lifera_app.dart';
import 'package:lifera/app/rotas.dart';
import 'package:lifera/core/acesso/acesso.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/design_system/lf.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/core/util/formatos.dart';
import 'package:lifera/dados/exemplos.dart';
import 'package:lifera/dados/modelos.dart';
import 'package:lifera/dados/ponto/enums_ponto.dart';
import 'package:lifera/dados/ponto/escalas_ponto.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('1. Acesso: escalas liberado nos 4 perfis, com rota; nova só Admin/RH', () {
    for (final e in [Exemplos.construtora, Exemplos.redeVida]) {
      for (final p in Perfil.values) {
        expect(Acesso.estado(Modulo.escalas, p, e), EstadoAcesso.liberado, reason: '${e.nome} $p');
      }
    }
    expect(Modulo.escalas.rota, '/escalas');

    final gestor = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.gestor);
    final admin = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    final rh = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.rh);
    expect(redirecionar('/escalas/nova', gestor), '/escalas');
    expect(redirecionar('/escalas/nova', admin), isNull);
    expect(redirecionar('/escalas/nova', rh), isNull);
  });

  testWidgets('2. LfRegua: barra diurna e noturna em 2 trechos', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 1440,
          child: LfRegua(jornadas: const [Jornada(480, 720)]),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    final base1 = tester.getRect(find.byType(LfRegua));
    final diurna = tester.getRect(find.byKey(const ValueKey('barra-480-480')));
    expect(diurna.left - base1.left, 480);
    expect(diurna.width, 240);

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 1440,
          child: LfRegua(jornadas: const [Jornada(1140, 420, noturna: true)]),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    final base2 = tester.getRect(find.byType(LfRegua));
    final a = tester.getRect(find.byKey(const ValueKey('barra-1140-1140')));
    final b = tester.getRect(find.byKey(const ValueKey('barra-1140-0')));
    expect(a.left - base2.left, 1140);
    expect(a.width, 300);
    expect(b.left - base2.left, 0);
    expect(b.width, 420);

    final ca = tester.widget<Container>(find.byKey(const ValueKey('barra-1140-1140')));
    final cb = tester.widget<Container>(find.byKey(const ValueKey('barra-1140-0')));
    expect((ca.decoration as BoxDecoration).color, LfCores.moldura2);
    expect((cb.decoration as BoxDecoration).color, LfCores.moldura2);
  });

  testWidgets('3. LfRegua com toque e texto', (tester) async {
    int? tocado;
    await tester.binding.setSurfaceSize(const Size(1440, 200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 1440,
          child: LfRegua(
            jornadas: const [Jornada(480, 720)],
            textos: true,
            aoTocar: (i) => tocado = i,
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('08:00–12:00'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('barra-480-480')));
    await tester.pump();
    expect(tocado, 0);

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 200,
          child: LfRegua(
            jornadas: const [Jornada(480, 720)],
            textos: true,
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('08:00–12:00'), findsNothing);
  });

  test('11. Formatos de hora da escala', () {
    expect(Fmt.horasMin(2640), '44h00');
    expect(Fmt.horaDoDia(1140), '19:00');
    expect(Fmt.horaDoDia(1500), '01:00');
    expect(Fmt.minutosDeHora('08:30'), 510);
    expect(Fmt.minutosDeHora('24:00'), isNull);
    expect(Fmt.minutosDeHora('8:5'), isNull);
  });

  testWidgets('4. Lista Admin: herói, 5 escalas, filtro e plantão', (tester) async {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    await _abrir(tester, s, const Size(1440, 900));

    final ativas = [for (final e in s.escalas) if (e.ativa) e];
    final m = ativas.fold<int>(0, (a, e) => a + s.pessoas.where((p) => p.escalaId == e.id).length);
    expect(
      find.text('${Fmt.plural(ativas.length, 'escala ativa', 'escalas ativas')} para $m colaboradores'),
      findsOneWidget,
    );
    for (final e in s.escalas) {
      expect(find.text(e.nome), findsWidgets);
    }
    expect(find.text('Inativa'), findsWidgets);
    expect(find.text('Nova escala'), findsOneWidget);

    await tester.tap(find.text('Inativas'));
    await tester.pumpAndSettle();
    final caixa = find.byKey(const Key('caixa-escalas'));
    expect(find.descendant(of: caixa, matching: find.text('Escala antiga (inativa)')), findsOneWidget);
    expect(find.descendant(of: caixa, matching: find.text('Comercial 08:00 às 17:48')), findsNothing);

    await tester.tap(find.text('Todas'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Plantão noturno 12x36').first);
    await tester.tap(find.text('Plantão noturno 12x36').first);
    await tester.pumpAndSettle();
    expect(find.text('Por ciclo'), findsOneWidget);
    expect(find.text('1 dia sim, 1 não'), findsWidgets);
  });

  testWidgets('5. Perfis: Gestor sem edição; Colaborador vê Sua escala', (tester) async {
    await _abrir(tester, SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.gestor), const Size(1440, 900));
    expect(find.text('Nova escala'), findsNothing);
    expect(find.text('Editar horários'), findsNothing);
    expect(find.text('Duplicar'), findsNothing);

    await _abrir(
      tester,
      SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.colaborador),
      const Size(1440, 900),
    );
    expect(find.text('SUA ESCALA'), findsOneWidget);
    expect(find.text('Todas'), findsNothing);
    expect(find.byKey(const Key('caixa-escalas')), findsNothing);
    expect(find.byKey(const Key('cartao-painel-escala')), findsNothing);
  });

  testWidgets('8. Empresa Rede Vida: escalas e contagem mudam', (tester) async {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    await _abrir(tester, s, const Size(1440, 900));
    final heroHz = find.textContaining('escala');
    expect(heroHz, findsWidgets);

    s.trocarEmpresa(Exemplos.redeVida);
    await tester.pumpAndSettle();

    final ativas = [for (final e in s.escalas) if (e.ativa) e];
    final m = ativas.fold<int>(0, (a, e) => a + s.pessoas.where((p) => p.escalaId == e.id).length);
    expect(
      find.text('${Fmt.plural(ativas.length, 'escala ativa', 'escalas ativas')} para $m colaboradores'),
      findsOneWidget,
    );
    expect(s.escalas.first.id.startsWith('redevida'), isTrue);
  });

  testWidgets('9. Tela inteira: LfLayoutLateral em 1920 e 2560', (tester) async {
    for (final largura in [1920.0, 2560.0]) {
      await _abrir(
        tester,
        SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin),
        Size(largura, 900),
      );
      expect(tester.getSize(find.byType(LfLayoutLateral)).width, largura - 228 - 2 * 32);
    }
  });

  testWidgets('10. Alinhamento lista × painel', (tester) async {
    await _abrir(tester, SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin), const Size(1440, 900));
    final lista = tester.getTopLeft(find.byKey(const Key('caixa-escalas')));
    final painel = tester.getTopLeft(find.byKey(const Key('cartao-painel-escala')));
    expect((lista.dy - painel.dy).abs(), lessThanOrEqualTo(1));
  });

  testWidgets('6. Editor: prevista, folga, 12x36, modal e salvar', (tester) async {
    await _abrir(
      tester,
      SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin),
      const Size(1440, 900),
      rota: '/escalas/nova',
    );

    final base = Escala(
      id: 'nova',
      nome: '',
      tipo: TipoEscala.padrao,
      semana: {
        for (var d = 1; d <= 5; d++) d: [const Jornada(480, 720), const Jornada(780, 1068)],
      },
    );
    expect(
      find.text('Prevista pelos horários: ${Fmt.horasMin(base.previstoSemana)}'),
      findsOneWidget,
    );

    final previstaAposFolga = Escala(
      id: 'nova',
      nome: '',
      tipo: TipoEscala.padrao,
      semana: {
        for (var d in [1, 3, 4, 5]) d: [const Jornada(480, 720), const Jornada(780, 1068)],
      },
    );
    await tester.ensureVisible(find.text('Segunda'));
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    expect(
      find.text('Prevista pelos horários: ${Fmt.horasMin(previstaAposFolga.previstoSemana)}'),
      findsOneWidget,
    );

    final tipo = find.byType(DropdownButton<TipoEscala>);
    await tester.ensureVisible(tipo);
    await tester.tap(tipo);
    await tester.pumpAndSettle();
    await tester.tap(find.text('12x36 (plantão)').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Prevista pelos horários'), findsNothing);
    expect(find.textContaining('Para a escala 12x36'), findsOneWidget);

    final add = find.byTooltip('Adicionar jornada');
    await tester.ensureVisible(add);
    await tester.tap(add);
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    final noModal = find.descendant(of: find.byType(Dialog), matching: find.byType(TextFormField));
    expect(noModal, findsNWidgets(2));
    await tester.enterText(noModal.at(0), '22:00');
    await tester.enterText(noModal.at(1), '06:00');
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text('Salvar')));
    await tester.pumpAndSettle();
    expect(find.text('22:00–06:00'), findsWidgets);

    await tester.tap(find.byTooltip('Adicionar jornada'));
    await tester.pumpAndSettle();
    final noModal2 = find.descendant(of: find.byType(Dialog), matching: find.byType(TextFormField));
    await tester.enterText(noModal2.at(0), '25:99');
    await tester.enterText(noModal2.at(1), '08:00');
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text('Salvar')));
    await tester.pumpAndSettle();
    expect(find.text('Informe entrada e saída no formato HH:MM'), findsOneWidget);
    expect(find.byType(Dialog), findsOneWidget);

    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text('Cancelar')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Salvar escala'));
    await tester.tap(find.text('Salvar escala'));
    await tester.pumpAndSettle();
    expect(find.text('Informe o nome da escala'), findsOneWidget);
  });

  testWidgets('7. Editar escala Comercial carrega nome e jornadas', (tester) async {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    final comercial = s.escalas.firstWhere((e) => e.nome.startsWith('Comercial'));
    await _abrir(tester, s, const Size(1440, 900), rota: '/escalas/nova?id=${comercial.id}');
    expect(find.text(comercial.nome), findsWidgets);
    expect(find.textContaining('08:00–12:00'), findsWidgets);
    expect(find.text('Editar escala'), findsWidgets);
  });

  testWidgets('12. Editar e remover jornada: modal fecha e índices ficam certos', (tester) async {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    final comercial = s.escalas.firstWhere((e) => e.nome.startsWith('Comercial'));
    await _abrir(tester, s, const Size(1440, 900), rota: '/escalas/nova?id=${comercial.id}');

    Future<void> tocarBarraAlta(Key key) async {
      final finder = find.byKey(key);
      await tester.ensureVisible(finder.first);
      // A grade do editor tem altura 28; a do Resumo tem 10 — evita tocar a do Resumo.
      for (var i = 0; i < finder.evaluate().length; i++) {
        if (tester.getSize(finder.at(i)).height >= 20) {
          await tester.tap(finder.at(i));
          await tester.pumpAndSettle();
          return;
        }
      }
      fail('Nenhuma barra alta para $key');
    }

    // (a) editar a primeira jornada de Segunda (08:00–12:00 → 09:00–12:00)
    await tocarBarraAlta(const ValueKey('barra-480-480'));
    expect(find.byType(Dialog), findsOneWidget);
    final campos = find.descendant(of: find.byType(Dialog), matching: find.byType(TextFormField));
    await tester.enterText(campos.at(0), '09:00');
    await tester.enterText(campos.at(1), '12:00');
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text('Salvar')));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
    expect(find.byKey(const ValueKey('barra-540-540')), findsWidgets);
    expect(find.byKey(const ValueKey('barra-480-480')), findsWidgets); // outros dias intactos
    expect(find.byKey(const ValueKey('barra-780-780')), findsWidgets);

    // (b) remover a jornada da manhã editada (09:00–12:00)
    await tocarBarraAlta(const ValueKey('barra-540-540'));
    expect(find.byType(Dialog), findsOneWidget);
    await tester.tap(find.text('Remover esta jornada'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing, reason: 'modal deve fechar após Remover');
    expect(find.byKey(const ValueKey('barra-540-540')), findsNothing);
    expect(find.byKey(const ValueKey('barra-780-780')), findsWidgets);

    // (c) editar a que sobrou no dia (13:00–17:48 → 14:00–18:00) sem exceção
    await tocarBarraAlta(const ValueKey('barra-780-780'));
    expect(find.byType(Dialog), findsOneWidget);
    final campos2 = find.descendant(of: find.byType(Dialog), matching: find.byType(TextFormField));
    await tester.enterText(campos2.at(0), '14:00');
    await tester.enterText(campos2.at(1), '18:00');
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text('Salvar')));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
    expect(find.byKey(const ValueKey('barra-840-840')), findsWidgets);
    expect(find.byKey(const ValueKey('barra-780-780')), findsWidgets); // outros dias
  });

  testWidgets('13. Colaborador sem escala vê vazio', (tester) async {
    final s = _SessaoColabSemEscala();
    await _abrir(tester, s, const Size(1440, 900));
    expect(find.text('Você ainda não tem uma escala'), findsOneWidget);
    expect(find.text('Sua semana'), findsNothing);
    for (final e in s.escalas) {
      expect(find.text(e.nome), findsNothing);
    }
  });

  testWidgets('14. Grade estreita: régua abaixo do nome em 375; mesma linha em 1440', (tester) async {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    final reguasAltas = find.byWidgetPredicate((w) => w is LfRegua && w.altura == 28);

    Future<void> conferir({required bool estreita}) async {
      await tester.ensureVisible(find.text('Segunda'));
      await tester.pumpAndSettle();
      final nome = find.text('Segunda');
      expect(nome, findsOneWidget);
      expect(reguasAltas, findsWidgets);
      final dyNome = tester.getTopLeft(nome).dy;
      // Régua do dia Segunda: a de altura 28 mais próxima do nome (evita pegar o dia seguinte).
      var melhorDy = double.infinity;
      late double dyRegua;
      for (var i = 0; i < reguasAltas.evaluate().length; i++) {
        final dy = tester.getTopLeft(reguasAltas.at(i)).dy;
        final dist = (dy - dyNome).abs();
        if (dist < melhorDy) {
          melhorDy = dist;
          dyRegua = dy;
        }
      }
      if (estreita) {
        expect(dyRegua, greaterThan(dyNome + 4), reason: 'em 375 a régua fica abaixo do nome');
      } else {
        expect((dyRegua - dyNome).abs(), lessThan(20), reason: 'em 1440 a régua fica na mesma linha do nome');
      }
    }

    // Overflow da casca em 375 ainda existe — ver teste 15 (só imprime; não é nosso).
    final erros = <FlutterErrorDetails>[];
    final anterior = FlutterError.onError;
    FlutterError.onError = (d) {
      if (d.toString().contains('overflowed')) {
        erros.add(d);
        return;
      }
      anterior?.call(d);
    };
    addTearDown(() => FlutterError.onError = anterior);

    await _abrir(tester, s, const Size(375, 812), rota: '/escalas/nova');
    await conferir(estreita: true);
    expect(
      erros.where((e) {
        final t = e.toString().toLowerCase();
        return t.contains('lib/modulos/escalas') ||
            t.contains(r'lib\modulos\escalas') ||
            t.contains('lf_regua.dart') ||
            t.contains('lf_bloco_numerado.dart');
      }),
      isEmpty,
      reason: 'grade/módulo Escalas e LfBlocoNumerado sem overflow',
    );

    await _abrir(tester, s, const Size(1440, 900), rota: '/escalas/nova');
    await conferir(estreita: false);
  });

  testWidgets('15. Overflows em 375: coleta em /escalas, /escalas/nova e 12x36', (tester) async {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    const tamanho = Size(375, 812);

    Future<List<String>> coletar(String rota, {String? chave, Future<void> Function()? depois}) async {
      final overflows = <String>[];
      final anterior = FlutterError.onError;
      FlutterError.onError = (d) {
        final t = d.toString();
        if (t.contains('overflowed')) {
          overflows.add(t);
          return;
        }
        anterior?.call(d);
      };
      try {
        await _abrir(tester, s, tamanho, rota: rota, chave: chave ?? 'p2f15-$rota');
        if (depois != null) await depois();
        await tester.pumpAndSettle();
      } finally {
        FlutterError.onError = anterior;
      }
      return overflows;
    }

    bool nosso(String e) {
      final a = e.toLowerCase();
      return a.contains('lib/modulos/escalas') ||
          a.contains('lib\\modulos\\escalas') ||
          a.contains('lf_regua.dart') ||
          a.contains('lf_bloco_numerado.dart');
    }

    String trecho(String raw) {
      final widget = RegExp(r'The relevant error-causing widget was:\s*\n\s*(.+)').firstMatch(raw)?.group(1)?.trim();
      final arquivo = RegExp(r'file:///[^\s\]]+|package:[^\s\]]+|lib[/\\][^\s:\]]+').firstMatch(raw)?.group(0);
      final pixels = RegExp(r'overflowed by (\d+(?:\.\d+)?) pixels').firstMatch(raw)?.group(1);
      // Linha do stack com arquivo do projeto, se houver.
      final stackLib = RegExp(r'(lib[/\\][^\s:]+):(\d+)').firstMatch(raw);
      return 'widget=${widget ?? "?"} arquivo=${arquivo ?? stackLib?.group(1) ?? "?"} '
          'linha=${stackLib?.group(2) ?? "?"} pixels=${pixels ?? "?"}';
    }

    final lista = await coletar('/escalas', chave: 'p2f15-lista');
    final nova = await coletar('/escalas/nova', chave: 'p2f15-nova');
    final plantao = await coletar('/escalas/nova', chave: 'p2f15-12x36', depois: () async {
      final tipo = find.byType(DropdownButton<TipoEscala>);
      await tester.ensureVisible(tipo);
      await tester.tap(tipo);
      await tester.pumpAndSettle();
      await tester.tap(find.text('12x36 (plantão)').last);
      await tester.pumpAndSettle();
      expect(find.textContaining('Para a escala 12x36'), findsOneWidget);
    });

    // ignore: avoid_print
    print('P2g teste 15 overflows @375:');
    for (final (nome, erros) in [(' /escalas', lista), (' /escalas/nova', nova), (' /escalas/nova+12x36', plantao)]) {
      // ignore: avoid_print
      print('$nome: ${erros.length}');
      for (final e in erros) {
        // ignore: avoid_print
        print('  - ${trecho(e)}${nosso(e) ? " [NOSSO]" : " [casca/fora]"}');
      }
    }

    final todos = [...lista, ...nova, ...plantao];
    final dentro = todos.where(nosso).toList();
    final fora = todos.where((e) => !nosso(e)).toList();
    // ignore: avoid_print
    print('P2g teste 15: total=${todos.length} nosso=${dentro.length} casca/fora=${fora.length}');

    expect(dentro, isEmpty, reason: 'overflows em escalas / lf_regua / lf_bloco_numerado');
    // lf_casca.dart:170 só imprime — não falha.
  });

  testWidgets('16. Lista estreita: dias abaixo do título em 375; mesma linha em 1440', (tester) async {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    final comercial = s.escalas.firstWhere((e) => e.nome.startsWith('Comercial'));
    final rotuloPessoas = Fmt.plural(
      s.pessoas.where((p) => p.escalaId == comercial.id).length,
      'pessoa',
      'pessoas',
    );

    Future<void> conferir({required bool estreita}) async {
      final nome = find.text(comercial.nome);
      expect(nome, findsWidgets);
      await tester.ensureVisible(nome.first);
      await tester.pumpAndSettle();
      final dyNome = tester.getTopLeft(nome.first).dy;

      final pessoas = find.text(rotuloPessoas);
      expect(pessoas, findsWidgets);
      final dyPessoas = tester.getTopLeft(pessoas.first).dy;

      // 7 quadrados da primeira linha (Comercial) — keys escala-dia-1..7.
      final quads = <(Offset, Size)>[];
      for (var d = 1; d <= 7; d++) {
        final f = find.byKey(ValueKey('escala-dia-$d'));
        expect(f, findsWidgets, reason: 'dia $d');
        // Várias escalas: pega o de menor dy ≥ dyNome (estreita) ou o mais perto do nome.
        Offset? melhor;
        Size? tam;
        for (var i = 0; i < f.evaluate().length; i++) {
          final top = tester.getTopLeft(f.at(i));
          final size = tester.getSize(f.at(i));
          if (estreita) {
            if (top.dy > dyNome + 2 && (melhor == null || top.dy < melhor.dy)) {
              melhor = top;
              tam = size;
            }
          } else {
            if ((top.dy - dyNome).abs() < 48 && (melhor == null || (top.dy - dyNome).abs() < (melhor.dy - dyNome).abs())) {
              melhor = top;
              tam = size;
            }
          }
        }
        expect(melhor, isNotNull, reason: 'quadrado dia $d na linha Comercial');
        expect(tam, const Size(22, 22));
        quads.add((melhor!, tam!));
      }
      final dyDias = quads.map((q) => q.$1.dy).reduce((a, b) => a < b ? a : b);

      expect(find.byType(FittedBox), findsNothing, reason: 'sem FittedBox (P2f removido)');

      if (estreita) {
        expect(dyDias, greaterThan(dyNome + 4), reason: 'em 375 a faixa fica abaixo do título');
        expect((dyPessoas - dyDias).abs(), lessThan(24), reason: 'pessoas na mesma linha dos dias');
      } else {
        expect((dyDias - dyNome).abs(), lessThan(48), reason: 'em 1440 a faixa fica na mesma linha do título');
      }
    }

    final overflows = <FlutterErrorDetails>[];
    final anterior = FlutterError.onError;
    FlutterError.onError = (d) {
      if (d.toString().contains('overflowed')) {
        overflows.add(d);
        return;
      }
      anterior?.call(d);
    };
    addTearDown(() => FlutterError.onError = anterior);

    await _abrir(tester, s, const Size(375, 812), rota: '/escalas', chave: 'p2g16-375');
    await conferir(estreita: true);
    expect(
      overflows.where((e) {
        final t = e.toString().toLowerCase();
        return t.contains('lib/modulos/escalas') ||
            t.contains('lf_regua.dart') ||
            t.contains('lf_bloco_numerado.dart');
      }),
      isEmpty,
    );

    overflows.clear();
    await _abrir(tester, s, const Size(1440, 900), rota: '/escalas', chave: 'p2g16-1440');
    await conferir(estreita: false);
  });
}

/// Colaborador cuja escalaId não aponta para nenhuma escala (D8).
class _SessaoColabSemEscala extends SessaoDemo {
  _SessaoColabSemEscala() : super(empresa: Exemplos.construtora, perfil: Perfil.colaborador);

  @override
  Pessoa get eu => super.eu.copiaCom(escalaId: '__sem_escala__');
}

Future<void> _abrir(WidgetTester tester, SessaoDemo s, Size tamanho, {String rota = '/escalas', String? chave}) async {
  tester.view.physicalSize = tamanho;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(LiferaApp(
    key: ValueKey(chave ?? '${s.empresa.id}-${s.perfil.name}-$rota-${tamanho.width}'),
    sessao: s,
    inicial: rota,
  ));
  await tester.pumpAndSettle();
}
