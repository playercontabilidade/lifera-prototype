import 'package:flutter_test/flutter_test.dart';
import 'package:lifera/core/acesso/acesso.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/casca/lf_casca.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/dados/exemplos.dart';

void main() {
  test('R2: Férias no grupo RH, fora do Ponto; caminho e produto iguais', () {
    expect(Modulo.ferias.grupo, GrupoMenu.rh);
    expect(Modulo.ferias.produto, Produto.pontoAgil);
    expect(Modulo.ferias.caminho, '/ferias');

    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.colaborador);
    final rh = itensDoMenu(s).firstWhere((g) => g.$1 == GrupoMenu.rh).$2;
    final ponto = itensDoMenu(s).firstWhere((g) => g.$1 == GrupoMenu.ponto).$2;
    expect(rh.map((i) => i.$1), contains(Modulo.ferias));
    expect(ponto.map((i) => i.$1), isNot(contains(Modulo.ferias)));
  });

  test('R2: atalho de pendência e cartão Ponto continuam válidos', () {
    // Pendência "2 pedidos de férias" é do gestor (Exemplos.pendencias).
    final gestor = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.gestor);
    final pend = Exemplos.pendencias(gestor.perfil).where((p) => p.titulo.contains('férias')).toList();
    expect(pend, isNotEmpty);
    expect(pend.first.modulo, Modulo.ferias);
    expect(pend.first.modulo.caminho, '/ferias');

    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    // Cartão "Seu ponto" filtra GrupoMenu.ponto — ainda sobra ao menos um módulo.
    final pontoLiberados = Modulo.values.where((m) => m.grupo == GrupoMenu.ponto && s.liberado(m));
    expect(pontoLiberados, isNotEmpty);

    // Barra inferior: ainda há um primeiro módulo do grupo Ponto.
    final primeiroPonto = Modulo.values.where((m) => m.grupo == GrupoMenu.ponto && s.estado(m) != EstadoAcesso.oculto);
    expect(primeiroPonto, isNotEmpty);
  });
}
