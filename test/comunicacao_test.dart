import 'package:flutter_test/flutter_test.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/dados/exemplos.dart';
import 'package:lifera/dados/modelos.dart';

Comunicado _novo({required String id, required bool fixado, String? autorId, Publico publico = const Publico.todos()}) {
  return Comunicado(
    id: id,
    titulo: 'Comunicado de teste',
    resumo: 'Resumo',
    conteudo: 'Conteúdo do teste.',
    categoria: CategoriaComunicado.aviso,
    autorId: autorId ?? Exemplos.idLogado(Exemplos.construtora, Perfil.admin),
    publicadoEm: DateTime(2099, 1, 1, 12),
    publico: publico,
    fixado: fixado,
  );
}

void main() {
  test('publicar fixado entra em comunicados.first', () {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    s.publicar(_novo(id: 'fix', fixado: true));
    expect(s.comunicados.first.id, 'fix');
    expect(s.comunicados.first.fixado, isTrue);
  });

  test('publicar sem fixar entra logo após os fixados', () {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    s.publicar(_novo(id: 'solto', fixado: false));
    final lista = s.comunicados;
    final i = lista.indexWhere((c) => c.id == 'solto');
    expect(i, greaterThanOrEqualTo(0));
    expect(lista[i].fixado, isFalse);
    expect(lista.take(i).every((c) => c.fixado), isTrue);
    expect(lista.skip(i + 1).every((c) => !c.fixado), isTrue);
  });

  test('confirmarLeitura marca a leitura e reduz pendentesDeLeitura em 1', () {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    final c = s.comunicados.firstWhere((c) => c.exigeConfirmacao && !s.confirmou(c));
    final antes = s.pendentesDeLeitura();
    expect(s.confirmou(c), isFalse);
    s.confirmarLeitura(c.id);
    expect(s.confirmou(c), isTrue);
    expect(s.pendentesDeLeitura(), antes - 1);
  });

  test('colaborador de Obras não vê comunicado de Financeiro; RH vê', () {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.colaborador);
    expect(s.eu.departamento, 'Obras');
    s.publicar(_novo(
      id: 'fin',
      fixado: false,
      autorId: Exemplos.idLogado(Exemplos.construtora, Perfil.rh),
      publico: const Publico(TipoPublico.departamento, 'Financeiro'),
    ));
    expect(s.comunicados.map((c) => c.id), isNot(contains('fin')));
    s.trocarPerfil(Perfil.rh);
    expect(s.comunicados.map((c) => c.id), contains('fin'));
  });

  test('audiencia não contém o autor', () {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.rh);
    final autorId = Exemplos.idLogado(Exemplos.construtora, Perfil.rh);
    s.publicar(_novo(id: 'todos', fixado: false, autorId: autorId));
    final c = s.comunicados.firstWhere((item) => item.id == 'todos');
    expect(s.audiencia(c).any((p) => p.id == c.autorId), isFalse);
    expect(s.audiencia(c).length, s.pessoas.length - 1);
  });

  test('audiencia de Departamento Financeiro só tem quem é do Financeiro', () {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    s.publicar(_novo(
      id: 'fin-aud',
      fixado: false,
      autorId: Exemplos.idLogado(Exemplos.construtora, Perfil.rh),
      publico: const Publico(TipoPublico.departamento, 'Financeiro'),
    ));
    final c = s.comunicados.firstWhere((item) => item.id == 'fin-aud');
    expect(s.audiencia(c), isNotEmpty);
    expect(s.audiencia(c).every((p) => p.departamento == 'Financeiro'), isTrue);
  });
}
