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
}

/// Colaborador cuja escalaId não aponta para nenhuma escala (D8).
class _SessaoColabSemEscala extends SessaoDemo {
  _SessaoColabSemEscala() : super(empresa: Exemplos.construtora, perfil: Perfil.colaborador);

  @override
  Pessoa get eu => super.eu.copiaCom(escalaId: '__sem_escala__');
}

Future<void> _abrir(WidgetTester tester, SessaoDemo s, Size tamanho, {String rota = '/escalas'}) async {
  tester.view.physicalSize = tamanho;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(LiferaApp(
    key: ValueKey('${s.empresa.id}-${s.perfil.name}-$rota-${tamanho.width}'),
    sessao: s,
    inicial: rota,
  ));
  await tester.pumpAndSettle();
}
