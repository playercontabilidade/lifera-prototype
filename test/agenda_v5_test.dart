import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifera/app/lifera_app.dart';
import 'package:lifera/app/rotas.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/design_system/lf.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/dados/exemplos.dart';
import 'package:lifera/dados/modelos.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('(a) reservar sala ocupada é impedido e a mensagem nomeia quem ocupa', () {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.rh);
    final dia = DateTime(Exemplos.hoje.year, Exemplos.hoje.month, Exemplos.hoje.day);
    final conf = s.conflitoDeSala(salaIdx: 0, dia: dia, inicio: 10.5, fim: 11.5);
    expect(conf, isNotNull);
    final msg = s.mensagemConflito(conf!);
    expect(msg, contains('Sala de reunião 1'));
    expect(msg.toLowerCase(), contains('ricardo'));
    expect(s.conflitoDeSala(salaIdx: 0, dia: dia, inicio: 11, fim: 12), isNull);
  });

  test('(b) reserva semanal gera as ocorrências até a data final', () {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.rh);
    final inicio = DateTime(Exemplos.hoje.year, Exemplos.hoje.month, Exemplos.hoje.day);
    final ate = inicio.add(const Duration(days: 21));
    final antes = s.reservasAtivas().length;
    final criadas = s.reservarRecorrente(
      salaIdx: 1,
      inicio: inicio,
      ate: ate,
      horaIni: 13,
      horaFim: 14,
      assunto: 'Weekly sync',
      repeticao: 'Toda semana',
    );
    expect(criadas.length, greaterThanOrEqualTo(3));
    expect(s.reservasAtivas().length, antes + criadas.length);
    expect(criadas.every((r) => r.inicio == 13 && r.assunto == 'Weekly sync'), isTrue);
  });

  test('(c) convidado responde Não vou e o organizador vê a contagem mudar', () {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.rh);
    final e = s.criarEvento(
      titulo: 'Alinhamento',
      data: Exemplos.hoje.add(const Duration(days: 2)),
      inicio: 9,
      fim: 10,
      local: 'Copa',
      cor: LfCores.primaria,
      pedeConfirmacao: true,
      publico: const Publico.todos(),
    );
    s.trocarPerfil(Perfil.colaborador);
    s.responderConvite(e.id, StatusConvite.naoVai);
    expect(s.minhaResposta(e.id), StatusConvite.naoVai);
    final aposNao = s.confirmados(e);
    s.responderConvite(e.id, StatusConvite.vai);
    expect(s.minhaResposta(e.id), StatusConvite.vai);
    expect(s.confirmados(e), greaterThan(aposNao));
  });

  test('(d) cancelar evento avisa os convidados', () {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.rh);
    final e = s.criarEvento(
      titulo: 'Stand-up',
      data: Exemplos.hoje.add(const Duration(days: 3)),
      inicio: 9,
      fim: 9.5,
      local: 'Copa',
      cor: LfCores.primaria,
      pedeConfirmacao: true,
      publico: const Publico.todos(),
    );
    final conv = s.convitesDo(e.id);
    expect(conv, isNotEmpty);
    s.cancelarEvento(e.id);
    expect(s.evento(e.id), isNull);
    final avisados = conv.where((c) => s.avisosAgendaDe(c.pessoaId).isNotEmpty).length;
    expect(avisados, conv.length);
  });

  testWidgets('(e) colaborador não vê Cadastro de salas', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.colaborador);
    await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/agenda'));
    await tester.pumpAndSettle();
    expect(find.text('Cadastro de salas'), findsNothing);
    expect(find.text('Novo evento'), findsNothing);
    expect(redirecionar('/agenda/salas', s), '/intranet/agenda');
    expect(redirecionar('/agenda/novo', s), '/intranet/agenda');
  });

  testWidgets('RH vê Cadastro de salas e Novo evento', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.rh);
    await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/agenda'));
    await tester.pumpAndSettle();
    expect(find.text('Cadastro de salas'), findsOneWidget);
    expect(find.text('Novo evento'), findsOneWidget);
  });
}
