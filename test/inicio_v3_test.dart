import 'package:flutter_test/flutter_test.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/dados/exemplos.dart';
import 'package:lifera/dados/modelos.dart';

void main() {
  test('alternarReacao duas vezes volta ao total original', () {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    final posts = Exemplos.publicacoes(s.empresa, s.comunicados);
    final p = posts.first;
    final antes = s.totalReacao(p, Reacao.curtir);
    s.alternarReacao(p.id, Reacao.curtir);
    expect(s.totalReacao(p, Reacao.curtir), antes + 1);
    s.alternarReacao(p.id, Reacao.curtir);
    expect(s.totalReacao(p, Reacao.curtir), antes);
  });

  test('darParabens persiste ao trocarPerfil ida e volta', () {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    const id = 'horizonte-5';
    expect(s.deuParabens(id), isFalse);
    s.darParabens(id);
    expect(s.deuParabens(id), isTrue);
    s.trocarPerfil(Perfil.colaborador);
    s.trocarPerfil(Perfil.admin);
    expect(s.deuParabens(id), isTrue);
  });

  test('publicacoes não inclui TipoPost.aniversario', () {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    final posts = Exemplos.publicacoes(s.empresa, s.comunicados);
    expect(posts.any((p) => p.tipo == TipoPost.aniversario), isFalse);
  });
}