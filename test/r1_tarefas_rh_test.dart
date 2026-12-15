import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifera/app/lifera_app.dart';
import 'package:lifera/core/acesso/acesso.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/casca/lf_casca.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/dados/exemplos.dart';
import 'package:lifera/modulos/conheca/conheca_tela.dart';
import 'package:lifera/modulos/intranet/tarefas/tarefas_tela.dart';

void main() {
  setUp(() => GoogleFonts.config.allowRuntimeFetching = false);

  test('Rede Vida + RH: Tarefas liberada no grupo RH, fora da Intranet', () {
    final s = SessaoDemo(empresa: Exemplos.redeVida, perfil: Perfil.rh);
    expect(s.estado(Modulo.tarefas), EstadoAcesso.liberado);
    final menu = itensDoMenu(s);
    final rh = menu.firstWhere((g) => g.$1 == GrupoMenu.rh).$2;
    final intranet = menu.where((g) => g.$1 == GrupoMenu.intranet);
    expect(rh.map((i) => i.$1), contains(Modulo.tarefas));
    expect(intranet.expand((g) => g.$2).map((i) => i.$1), isNot(contains(Modulo.tarefas)));
  });

  testWidgets('Rede Vida + Admin: /tarefas abre a tela de Tarefas', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final s = SessaoDemo(empresa: Exemplos.redeVida, perfil: Perfil.admin);
    await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/tarefas'));
    await tester.pumpAndSettle();
    expect(find.byType(TarefasTela), findsOneWidget);
    expect(find.byType(ConhecaTela), findsNothing);
    expect(find.text('Checklist de integração de quem está chegando'), findsOneWidget);
    expect(find.text('Nova tarefa'), findsOneWidget);
  });

  test('Horizonte + Colaborador: Tarefas continua liberada, no grupo RH', () {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.colaborador);
    expect(s.liberado(Modulo.tarefas), isTrue);
    final rh = itensDoMenu(s).firstWhere((g) => g.$1 == GrupoMenu.rh).$2;
    expect(rh.map((i) => i.$1), contains(Modulo.tarefas));
    final intranet = itensDoMenu(s).firstWhere((g) => g.$1 == GrupoMenu.intranet).$2;
    expect(intranet.map((i) => i.$1), isNot(contains(Modulo.tarefas)));
  });
}
