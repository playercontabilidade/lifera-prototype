import 'package:flutter_test/flutter_test.dart';
import 'package:lifera/app/rotas.dart';
import 'package:lifera/core/acesso/acesso.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/casca/lf_casca.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/dados/exemplos.dart';

void main() {
  final soEspelho = Empresa(id: 'x', nome: 'X', unidades: const ['A'], contratados: const {Modulo.espelho});
  final soRecrutamento = Empresa(id: 'y', nome: 'Y', unidades: const ['A'], contratados: const {Modulo.vagas});
  final tudo = Exemplos.redeVida;
  final horizonte = Exemplos.construtora;

  group('Acesso.estado (spec §8.2)', () {
    test('1. Admin + módulo não contratado → bloqueado', () {
      expect(Acesso.estado(Modulo.vagas, Perfil.admin, horizonte), EstadoAcesso.bloqueado);
    });
    test('2. Colaborador + módulo não contratado → oculto', () {
      expect(Acesso.estado(Modulo.oportunidadesInternas, Perfil.colaborador, horizonte), EstadoAcesso.oculto);
    });
    test('3. Colaborador + Escalas em empresa que contratou tudo → liberado', () {
      expect(Acesso.estado(Modulo.escalas, Perfil.colaborador, tudo), EstadoAcesso.liberado);
    });
    test('4. Comunicação interna em empresa só com Espelho → oculto para Colaborador', () {
      expect(Acesso.estado(Modulo.comunicacao, Perfil.colaborador, soEspelho), EstadoAcesso.oculto);
      expect(Acesso.estado(Modulo.comunicacao, Perfil.admin, soEspelho), EstadoAcesso.bloqueado);
    });
    test('5. Comunicação interna em empresa só com Recrutamento → Admin bloqueado, Colaborador oculto', () {
      expect(Acesso.estado(Modulo.comunicacao, Perfil.admin, soRecrutamento), EstadoAcesso.bloqueado);
      expect(Acesso.estado(Modulo.comunicacao, Perfil.colaborador, soRecrutamento), EstadoAcesso.oculto);
    });
    test('6. Administração para RH → oculto', () {
      expect(Acesso.estado(Modulo.adminModulos, Perfil.rh, tudo), EstadoAcesso.oculto);
      expect(Acesso.estado(Modulo.adminModulos, Perfil.admin, horizonte), EstadoAcesso.liberado);
    });
  });

  group('Guarda de rotas (spec §9.1)', () {
    test('/m/fechamento como Colaborador → /inicio', () {
      final s = SessaoDemo(empresa: horizonte, perfil: Perfil.colaborador);
      expect(redirecionar('/m/fechamento', s), '/inicio');
    });
    test('/m/vagas como Admin da Construtora → /conheca/vagas', () {
      final s = SessaoDemo(empresa: horizonte, perfil: Perfil.admin);
      expect(redirecionar('/m/vagas', s), '/conheca/vagas');
    });
    test('/admin/modulos como Colaborador → /inicio', () {
      final s = SessaoDemo(empresa: horizonte, perfil: Perfil.colaborador);
      expect(redirecionar('/admin/modulos', s), '/inicio');
    });
    test('/conheca de módulo liberado → tela do módulo', () {
      final s = SessaoDemo(empresa: horizonte, perfil: Perfil.admin);
      expect(redirecionar('/conheca/comunicacao', s), '/intranet/comunicacao');
    });
    test('rota desconhecida → /inicio; rota liberada → fica', () {
      final s = SessaoDemo(empresa: horizonte, perfil: Perfil.colaborador);
      expect(redirecionar('/nao-existe', s), '/inicio');
      expect(redirecionar('/comunicacao/c1', s), '/intranet/comunicacao/c1');
      expect(redirecionar('/espelho', s), isNull);
    });
    test('Rede Vida: /inicio fica no Início, sem Intranet', () {
      // I1: sem Intranet o Início deixa de cair em Pessoas, Humorômetro ou Espelho.
      final s = SessaoDemo(empresa: tudo, perfil: Perfil.colaborador);
      expect(redirecionar('/inicio', s), isNull);
      expect(redirecionar('/', s), '/inicio');
    });
    test('publicar comunicado só Admin e RH', () {
      expect(redirecionar('/comunicacao/novo', SessaoDemo(empresa: horizonte, perfil: Perfil.colaborador)), '/intranet/comunicacao');
      expect(redirecionar('/comunicacao/novo', SessaoDemo(empresa: horizonte, perfil: Perfil.rh)), '/intranet/comunicacao/novo');
    });
  });

  group('Menu (spec §8.2)', () {
    int cadeados(SessaoDemo s) =>
        itensDoMenu(s).expand((g) => g.$2).where((i) => i.$2 == EstadoAcesso.bloqueado).length;

    test('Colaborador da Construtora não vê nenhum cadeado nem Administração', () {
      final s = SessaoDemo(empresa: horizonte, perfil: Perfil.colaborador);
      expect(cadeados(s), 0);
      expect(itensDoMenu(s).map((g) => g.$1), isNot(contains(GrupoMenu.admin)));
      expect(itensDoMenu(s).map((g) => g.$1), isNot(contains(GrupoMenu.recrutamento)));
    });
    test('Admin da Construtora vê Recrutamento com 4 cadeados', () {
      final s = SessaoDemo(empresa: horizonte, perfil: Perfil.admin);
      final rec = itensDoMenu(s).firstWhere((g) => g.$1 == GrupoMenu.recrutamento).$2;
      expect(rec.length, 4);
      expect(rec.every((i) => i.$2 == EstadoAcesso.bloqueado), isTrue);
    });
    test('RH da Rede Vida: tudo liberado, sem Administração', () {
      final s = SessaoDemo(empresa: tudo, perfil: Perfil.rh);
      expect(cadeados(s), 0);
      expect(itensDoMenu(s).map((g) => g.$1), isNot(contains(GrupoMenu.admin)));
    });
  });
}
