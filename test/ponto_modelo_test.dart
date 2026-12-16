import 'package:flutter_test/flutter_test.dart';
import 'package:lifera/core/acesso/acesso.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/dados/exemplos.dart';
import 'package:lifera/dados/modelos.dart';
import 'package:lifera/dados/ponto/agenda_ponto.dart';
import 'package:lifera/dados/ponto/enums_ponto.dart';
import 'package:lifera/dados/ponto/escalas_ponto.dart';
import 'package:lifera/dados/ponto/ponto_exemplos.dart';

void _iguaisExcetoPerfil(Pessoa a, Pessoa b) {
  expect(b.id, a.id);
  expect(b.nome, a.nome);
  expect(b.cargo, a.cargo);
  expect(b.departamento, a.departamento);
  expect(b.unidade, a.unidade);
  expect(b.turno, a.turno);
  expect(b.email, a.email);
  expect(b.ramal, a.ramal);
  expect(b.matricula, a.matricula);
  expect(b.ingresso, a.ingresso);
  expect(b.nascimento, a.nascimento);
  expect(b.situacao, a.situacao);
  expect(b.gestorId, a.gestorId);
  expect(b.cpf, a.cpf);
  expect(b.telefone, a.telefone);
  expect(b.login, a.login);
  expect(b.salario, a.salario);
  expect(b.controlePonto, a.controlePonto);
  expect(b.alertaForaDoRaio, a.alertaForaDoRaio);
  expect(b.departamentoId, a.departamentoId);
  expect(b.cargoId, a.cargoId);
  expect(b.localId, a.localId);
  expect(b.escalaId, a.escalaId);
  expect(b.dataInicio, a.dataInicio);
  expect(b.dataDesligamento, a.dataDesligamento);
  expect(b.motivoDesligamentoId, a.motivoDesligamentoId);
  expect(b.matriculaExterna, a.matriculaExterna);
  expect(b.modalidade, a.modalidade);
  expect(b.regime, a.regime);
  expect(b.dadosComplementares, a.dadosComplementares);
  expect(b.canais, a.canais);
  expect(b.campos, a.campos);
  expect(b.cadastro, a.cadastro);
}

void _integridadePessoas(Empresa e) {
  final pessoas = Exemplos.pessoas(e);
  final deps = PontoExemplos.departamentos(e);
  final cargos = PontoExemplos.cargos(e);
  final locais = PontoExemplos.locais(e);
  final escalas = PontoExemplos.escalas(e);
  final campos = PontoExemplos.camposPersonalizados(e);
  final motivos = PontoExemplos.motivos();
  final ids = pessoas.map((p) => p.id).toSet();
  final obrigatorios = campos.where((c) => c.obrigatorio && c.ativo);

  for (final p in pessoas) {
    final dep = deps.singleWhere((d) => d.id == p.departamentoId);
    expect(dep.nome, p.departamento, reason: p.id);

    final cargo = cargos.singleWhere((c) => c.id == p.cargoId);
    expect(cargo.nome, p.cargo, reason: p.id);
    expect(cargo.departamentoId, p.departamentoId, reason: p.id);

    final local = locais.singleWhere((l) => l.id == p.localId);
    expect(local.apelido, p.unidade, reason: p.id);

    final escala = escalas.singleWhere((s) => s.id == p.escalaId);
    if (p.controlePonto) {
      expect(p.escalaId, isNotNull, reason: p.id);
      expect(p.localId, isNotNull, reason: p.id);
    }
    if (escala.tipo.cicloUnico) expect(p.dataInicio, isNotNull, reason: p.id);

    if (p.gestorId != null) expect(ids, contains(p.gestorId), reason: p.id);

    expect(p.canais, isNotEmpty, reason: p.id);
    for (final chave in p.campos.keys) {
      final campo = campos.singleWhere((c) => c.id == chave);
      if (campo.tipo == TipoCampo.selecao) expect(campo.opcoes, contains(p.campos[chave]), reason: p.id);
    }
    if (p.ativo) {
      for (final campo in obrigatorios) {
        expect(p.campos.containsKey(campo.id), isTrue, reason: '${p.id} ${campo.id}');
      }
    }
    if (p.cadastro == SituacaoCadastro.inativo) {
      expect(p.dataDesligamento, isNotNull, reason: p.id);
      expect(motivos.map((m) => m.id), contains(p.motivoDesligamentoId), reason: p.id);
    }
  }
}

void _integridadeCadastros(Empresa e) {
  final pessoas = Exemplos.pessoas(e);
  final ids = pessoas.map((p) => p.id).toSet();
  final locais = PontoExemplos.locais(e).map((l) => l.id).toSet();
  final deps = PontoExemplos.departamentos(e).map((d) => d.id).toSet();

  for (final d in PontoExemplos.departamentos(e)) {
    if (!d.ativo) {
      expect(d.coordenadorId, isNull, reason: d.nome);
      continue;
    }
    final coord = pessoas.singleWhere((p) => p.id == d.coordenadorId);
    expect(coord.departamentoId, d.id, reason: d.nome);
  }

  for (final f in PontoExemplos.feriados(e)) {
    expect(locais.containsAll(f.localIds), isTrue, reason: f.id);
  }
  for (final l in PontoExemplos.lembretes(e)) {
    expect(ids.containsAll(l.destinatarioIds), isTrue, reason: l.id);
  }
  for (final s in PontoExemplos.substituicoes(e)) {
    expect(ids, contains(s.originalId));
    expect(ids, contains(s.substitutoId));
    final original = pessoas.singleWhere((p) => p.id == s.originalId);
    final substituto = pessoas.singleWhere((p) => p.id == s.substitutoId);
    expect(substituto.departamentoId, original.departamentoId, reason: s.id);
  }
  for (final b in PontoExemplos.bloqueios(e)) {
    expect(ids, contains(b.pessoaId), reason: b.id);
  }
  for (final f in PontoExemplos.feriasColetivas(e)) {
    expect(deps.containsAll(f.departamentoIds), isTrue, reason: f.id);
  }
  for (final a in PontoExemplos.alteracoes(e)) {
    expect(ids, contains(a.pessoaId), reason: a.id);
    expect(ids, contains(a.quemId), reason: a.id);
  }
}

void main() {
  test('Jornada: 480–720 são 240 min e 1140–420 noturna são 720', () {
    expect(const Jornada(480, 720).minutos, 240);
    expect(const Jornada(1140, 420, noturna: true).minutos, 720);
  });

  test('Escala comercial, antiga e plantão', () {
    final escalas = PontoExemplos.escalas(Exemplos.construtora);
    final comercial = escalas.singleWhere((e) => e.id.endsWith('-esc-comercial'));
    expect(comercial.previstoDia(1), 528);
    expect(comercial.intervaloDia(1), 60);
    expect(comercial.previstoDia(6), 0);
    expect(comercial.previstoSemana, 2640);
    expect(comercial.excedenteMin, 0);

    final antiga = escalas.singleWhere((e) => e.id.endsWith('-esc-antiga'));
    expect(antiga.previstoSemana, 2700);
    expect(antiga.excedenteMin, 60);

    final plantao = escalas.singleWhere((e) => e.id.endsWith('-esc-plantao'));
    expect(plantao.previstoSemana, 0);
    expect(plantao.tipo.cicloUnico, isTrue);
  });

  test('FeriasColetivas: 10 dias e 15 dias de antecedência', () {
    FeriasColetivas periodo(DateTime fim, {DateTime? comunicadaEm}) => FeriasColetivas(
          id: 't',
          inicio: DateTime(2026, 12, 1),
          fim: fim,
          departamentoIds: const ['d'],
          comunicadaEm: comunicadaEm,
        );

    final nove = periodo(DateTime(2026, 12, 9));
    expect(nove.dias, 9);
    expect(nove.periodoOk, isFalse);

    final dez = periodo(DateTime(2026, 12, 10));
    expect(dez.dias, 10);
    expect(dez.periodoOk, isTrue);

    expect(periodo(DateTime(2026, 12, 10), comunicadaEm: DateTime(2026, 11, 17)).antecedenciaOk, isFalse);
    expect(periodo(DateTime(2026, 12, 10), comunicadaEm: DateTime(2026, 11, 16)).antecedenciaOk, isTrue);
    expect(periodo(DateTime(2026, 12, 10)).antecedenciaOk, isFalse);
  });

  test('Regressão de Pessoa na Construtora', () {
    final pessoas = Exemplos.pessoas(Exemplos.construtora);
    expect(pessoas, hasLength(24));
    expect(pessoas[0].id, 'horizonte-0');
    expect(pessoas[0].nome, 'Marina Couto');
    expect(pessoas[0].departamento, 'Administrativo');
    expect(pessoas[0].unidade, 'Sede Goiânia');
    expect(pessoas[0].turno, 'Comercial');
  });

  test('copiaCom muda só o perfil', () {
    final p = Exemplos.pessoas(Exemplos.construtora).first;
    final copia = p.copiaCom(perfil: Perfil.rh);
    expect(copia.perfil, Perfil.rh);
    expect(p.perfil, isNot(Perfil.rh));
    _iguaisExcetoPerfil(p, copia);
  });

  test('Integridade referencial nas duas empresas', () {
    _integridadePessoas(Exemplos.construtora);
    _integridadePessoas(Exemplos.redeVida);
  });

  test('Integridade dos cadastros nas duas empresas', () {
    _integridadeCadastros(Exemplos.construtora);
    _integridadeCadastros(Exemplos.redeVida);
    for (final e in [Exemplos.construtora, Exemplos.redeVida]) {
      final marketing = PontoExemplos.departamentos(e).singleWhere((d) => d.nome == 'Marketing');
      expect(marketing.ativo, isFalse);
      expect(marketing.coordenadorId, isNull);
    }
  });

  test('Bloqueio usa origem fora dos canais da pessoa', () {
    for (final e in [Exemplos.construtora, Exemplos.redeVida]) {
      final pessoas = Exemplos.pessoas(e);
      for (final b in PontoExemplos.bloqueios(e)) {
        expect(b.origensPermitidas, isNot(contains(b.origemUtilizada)));
        final p = pessoas.singleWhere((x) => x.id == b.pessoaId);
        expect(b.origensPermitidas.toSet(), p.canais);
      }
    }
  });

  test('Motivos: 13, seis voluntários e sete involuntários', () {
    final motivos = PontoExemplos.motivos();
    expect(motivos, hasLength(13));
    expect(motivos.where((m) => m.tipo == TipoDesligamento.voluntario), hasLength(6));
    expect(motivos.where((m) => m.tipo == TipoDesligamento.involuntario), hasLength(7));
    expect(motivos.every((m) => m.ativo), isTrue);
    expect(motivos.map((m) => m.id).toSet(), hasLength(13));
  });

  test('Feriados nacionais recorrentes no ano de hoje', () {
    for (final e in [Exemplos.construtora, Exemplos.redeVida]) {
      final feriados = PontoExemplos.feriados(e);
      expect(feriados.where((f) => f.tipo == TipoFeriado.nacional && f.recorrente).length, greaterThanOrEqualTo(5));
      expect(feriados.map((f) => f.id).toSet(), hasLength(feriados.length));
      expect(feriados.every((f) => f.data.year == Exemplos.hoje.year), isTrue);
    }
  });

  test('CPF e IP de exemplo são fictícios', () {
    for (final e in [Exemplos.construtora, Exemplos.redeVida]) {
      expect(Exemplos.pessoas(e).every((p) => p.cpf!.startsWith('000.000.')), isTrue);
      for (final b in PontoExemplos.bloqueios(e)) {
        expect(b.ip.startsWith('203.0.113.') || b.ip.startsWith('198.51.100.'), isTrue, reason: b.ip);
      }
    }
  });

  test('Sessão lê os cadastros da empresa atual', () {
    final s = SessaoDemo(empresa: Exemplos.construtora);
    // §6.6 acrescenta Marketing ao 5 departamentos da empresa; §6.7 devolve a lista inteira.
    expect(s.departamentos, hasLength(6));
    expect(s.departamentos[1].nome, 'Obras');
    s.trocarEmpresa(Exemplos.redeVida);
    expect(s.departamentos[1].nome, 'Lojas');

    final horizonte = SessaoDemo(empresa: Exemplos.construtora);
    final daPessoa = horizonte.alteracoesDe('horizonte-5');
    expect(daPessoa, isNotEmpty);
    expect(daPessoa.every((a) => a.pessoaId == 'horizonte-5'), isTrue);
  });
}
