import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifera/app/lifera_app.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/design_system/lf.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/dados/exemplos.dart';

/// Mede o y do primeiro cartão de cada coluna nas telas com painel lateral (pedido das specs:
/// "em cada par de colunas, o y do primeiro cartão de cada lado em 1440 e 1920").
/// Grava a tabela em `prints-medicoes.md` e falha se a diferença passar de 2 px.
const _rotas = [
  '/publicacoes', '/publicacoes/nova', '/galeria', '/galeria/aprovar', '/agenda', '/agenda/salas', '/biblioteca',
  '/biblioteca/progresso', '/biblioteca/novo', '/tarefas', '/tarefas/minhas', '/tarefas/modelo', '/sobre',
  '/inicio/post/p3', '/inicio/denuncias', '/comunicacao/gerir', '/comunicacao/c1/editar', '/admin/intranet', '/aniversariantes',
  '/feriados', '/ferias', '/substituicoes', '/pessoas/auditoria',
];

bool _ehCartao(Widget w) {
  if (w is LfCartao || w is LfBlocoNumerado || w is LfVazio || w is LfCalendarioMes) return true;
  if (w is Container && w.decoration is BoxDecoration) return (w.decoration! as BoxDecoration).border != null;
  return false;
}

double? _primeiroCartao(WidgetTester tester, Widget coluna) {
  final raiz = find.byWidget(coluna);
  if (raiz.evaluate().isEmpty) return null;
  final cartoes = find.descendant(of: raiz, matching: find.byWidgetPredicate(_ehCartao), matchRoot: true);
  final ys = [for (final e in cartoes.evaluate()) tester.getTopLeft(find.byWidget(e.widget).first).dy];
  if (ys.isEmpty) return null;
  ys.sort();
  return ys.first;
}

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  final linhas = <String>[];
  tearDownAll(() {
    File('prints-medicoes.md').writeAsStringSync([
      '# y do primeiro cartão de cada coluna (RH, Construtora)',
      '',
      '| Tela | Largura | Principal | Lateral | Diferença |',
      '|---|---|---|---|---|',
      ...linhas,
      '',
    ].join('\n'));
  });

  for (final rota in _rotas) {
    for (final w in const [1440.0, 1920.0]) {
      testWidgets('colunas alinhadas em $rota ${w.toInt()}', (tester) async {
        tester.view.physicalSize = Size(w, 2400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.rh);
        await tester.pumpWidget(LiferaApp(key: ValueKey('$rota-$w'), sessao: s, inicial: rota));
        await tester.pumpAndSettle();
        final layouts = find.byType(LfLayoutLateral);
        if (layouts.evaluate().isEmpty) {
          linhas.add('| `$rota` | ${w.toInt()} | sem painel lateral | | |');
          return;
        }
        final l = tester.widget<LfLayoutLateral>(layouts.first);
        final a = _primeiroCartao(tester, l.principal);
        final b = _primeiroCartao(tester, l.lateral);
        final dif = a == null || b == null ? null : (a - b).abs();
        linhas.add('| `$rota` | ${w.toInt()} | ${a?.toStringAsFixed(0) ?? '—'} | ${b?.toStringAsFixed(0) ?? '—'} | ${dif?.toStringAsFixed(0) ?? '—'} |');
        if (dif != null) expect(dif, lessThanOrEqualTo(2), reason: '$rota em ${w.toInt()}: principal $a, lateral $b');
      });
    }
  }
}
