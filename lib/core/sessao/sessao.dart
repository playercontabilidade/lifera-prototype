import 'package:flutter/widgets.dart';

import '../../dados/exemplos.dart';
import '../../dados/modelos.dart';
import '../../dados/ponto/agenda_ponto.dart';
import '../../dados/ponto/cadastros_ponto.dart';
import '../../dados/ponto/escalas_ponto.dart';
import '../../dados/ponto/ponto_exemplos.dart';
import '../acesso/acesso.dart';
import '../acesso/modulo.dart';

/// Sessão de demonstração: empresa + perfil escolhidos na barra de cenário,
/// mais o que o usuário fez nesta sessão (leituras, humor, publicações, perfis).
class SessaoDemo extends ChangeNotifier {
  SessaoDemo({Empresa? empresa, this.perfil = Perfil.admin}) : empresa = empresa ?? Exemplos.construtora;

  Empresa empresa;
  Perfil perfil;

  final Map<String, DateTime> _leituras = {};
  final Map<String, Humor> _humor = {};
  final Map<String, bool> _modoHumor = {};
  final Map<String, List<Comunicado>> _publicados = {};
  final Map<String, Perfil> _perfisAlterados = {};
  final Set<String> _reacoes = {};
  final Set<String> _parabens = {};
  final Set<String> _boasVindas = {};
  final Set<String> _presencas = {};
  final Set<String> _motivosHumor = {};
  final Map<String, int?> _votosEnquete = {};
  final List<Reserva> _reservasNovas = [];
  final Set<String> _reservasCanceladas = {};
  final Map<String, StatusTarefa> _statusTarefas = {};
  int _idReserva = 100;

  void trocarEmpresa(Empresa e) {
    if (e.id == empresa.id) return;
    empresa = e;
    notifyListeners();
  }

  void trocarPerfil(Perfil p) {
    if (p == perfil) return;
    perfil = p;
    notifyListeners();
  }

  // Acesso ------------------------------------------------------------------
  EstadoAcesso estado(Modulo m) => Acesso.estado(m, perfil, empresa);
  bool liberado(Modulo m) => estado(m) == EstadoAcesso.liberado;
  bool get temPontoLiberado => Modulo.values.any((m) => m.grupo == GrupoMenu.ponto && liberado(m));

  // Pessoas -----------------------------------------------------------------
  List<Pessoa> get pessoas => [
        for (final p in Exemplos.pessoas(empresa))
          _perfisAlterados.containsKey(p.id) ? p.copiaCom(perfil: _perfisAlterados[p.id]!) : p,
      ];

  Pessoa? pessoa(String id) {
    for (final p in pessoas) {
      if (p.id == id) return p;
    }
    return null;
  }

  Pessoa get eu => pessoa(Exemplos.idLogado(empresa, perfil))!;

  void alterarPerfil(String pessoaId, Perfil novo) {
    _perfisAlterados[pessoaId] = novo;
    notifyListeners();
  }

  // Cadastros do Ponto (somente leitura nesta fase) -----------------------
  List<Departamento> get departamentos => PontoExemplos.departamentos(empresa);
  List<Cargo> get cargos => PontoExemplos.cargos(empresa);
  List<LocalTrabalho> get locais => PontoExemplos.locais(empresa);
  List<Escala> get escalas => PontoExemplos.escalas(empresa);
  List<CampoPersonalizado> get camposPersonalizados => PontoExemplos.camposPersonalizados(empresa);
  List<MotivoDesligamento> get motivosDesligamento => PontoExemplos.motivos();
  List<Feriado> get feriados => PontoExemplos.feriados(empresa);
  List<Lembrete> get lembretes => PontoExemplos.lembretes(empresa);
  List<FeriasColetivas> get feriasColetivas => PontoExemplos.feriasColetivas(empresa);
  List<Substituicao> get substituicoes => PontoExemplos.substituicoes(empresa);
  List<BloqueioAcesso> get bloqueios => PontoExemplos.bloqueios(empresa);
  List<AlteracaoCadastro> alteracoesDe(String pessoaId) =>
      [for (final a in PontoExemplos.alteracoes(empresa)) if (a.pessoaId == pessoaId) a];

  // Comunicados -------------------------------------------------------------
  List<Comunicado> get todosComunicados {
    final lista = [...?_publicados[empresa.id], ...Exemplos.comunicados(empresa)];
    lista.sort((a, b) {
      if (a.fixado != b.fixado) return a.fixado ? -1 : 1;
      return b.publicadoEm.compareTo(a.publicadoEm);
    });
    return lista;
  }

  /// RH e Admin veem todos; os outros só os do seu público.
  List<Comunicado> get comunicados {
    final verTodos = perfil == Perfil.admin || perfil == Perfil.rh;
    return [for (final c in todosComunicados) if (verTodos || c.publico.inclui(eu) || c.autorId == eu.id) c];
  }

  Comunicado? comunicado(String id) {
    for (final c in todosComunicados) {
      if (c.id == id) return c;
    }
    return null;
  }

  String _chave(String id) => '${empresa.id}|${eu.id}|$id';

  DateTime? leitura(String comunicadoId) => _leituras[_chave(comunicadoId)];

  bool confirmou(Comunicado c) => c.confirmaramIds.contains(eu.id) || leitura(c.id) != null;

  void confirmarLeitura(String comunicadoId) {
    _leituras[_chave(comunicadoId)] = DateTime.now();
    notifyListeners();
  }

  /// Ids de quem confirmou (dados de exemplo + confirmação desta sessão).
  Set<String> confirmaram(Comunicado c) => {
        ...c.confirmaramIds,
        for (final p in pessoas)
          if (_leituras.containsKey('${empresa.id}|${p.id}|${c.id}')) p.id,
      };

  /// Quem precisa ler o comunicado: o público dele, sem o autor.
  List<Pessoa> audiencia(Comunicado c) =>
      [for (final p in pessoas) if (c.publico.inclui(p) && p.id != c.autorId) p];

  int pendentesDeLeitura() => comunicados.where((c) => c.exigeConfirmacao && !confirmou(c)).length;

  void publicar(Comunicado c) {
    (_publicados[empresa.id] ??= []).insert(0, c);
    notifyListeners();
  }

  // Humor -------------------------------------------------------------------
  Humor? get humorHoje => _humor['${empresa.id}|${eu.id}'];

  void responderHumor(Humor h) {
    _humor['${empresa.id}|${eu.id}'] = h;
    notifyListeners();
  }

  /// Modo da empresa nesta sessão (o padrão vem da empresa; o Admin pode trocar).
  bool get humorIdentificado => _modoHumor[empresa.id] ?? empresa.humorIdentificado;

  /// Só o Admin troca o modo, e só na memória desta demonstração.
  void alterarModoHumor(bool identificado) {
    if (perfil != Perfil.admin) return;
    _modoHumor[empresa.id] = identificado;
    notifyListeners();
  }

  /// Motivos marcados no voto de humor de hoje (anônimo, só na sessão).
  Set<String> get motivosHoje {
    final prefixo = '${empresa.id}|${eu.id}|';
    return {for (final m in _motivosHumor) if (m.startsWith(prefixo)) m.substring(prefixo.length)};
  }

  void alternarMotivo(String motivo) {
    final k = '${empresa.id}|${eu.id}|$motivo';
    if (!_motivosHumor.remove(k)) _motivosHumor.add(k);
    notifyListeners();
  }

  // Mural v3 ----------------------------------------------------------------
  String _chaveReacao(String postId, Reacao r) => '${_chave(postId)}|${r.name}';

  bool reagiu(String postId, Reacao r) => _reacoes.contains(_chaveReacao(postId, r));

  void alternarReacao(String postId, Reacao r) {
    final k = _chaveReacao(postId, r);
    if (!_reacoes.remove(k)) _reacoes.add(k);
    notifyListeners();
  }

  int totalReacao(Publicacao p, Reacao r) {
    final base = r == Reacao.curtir ? p.curtidas : p.aplausos;
    return base + (reagiu(p.id, r) ? 1 : 0);
  }

  bool deuParabens(String pessoaId) => _parabens.contains(_chave(pessoaId));

  void darParabens(String pessoaId) {
    _parabens.add(_chave(pessoaId));
    notifyListeners();
  }

  bool deuBoasVindas(String pessoaId) => _boasVindas.contains(_chave(pessoaId));

  void darBoasVindas(String pessoaId) {
    _boasVindas.add(_chave(pessoaId));
    notifyListeners();
  }

  bool vai(String eventoId) => _presencas.contains(_chave(eventoId));

  void alternarPresenca(String eventoId) {
    final k = _chave(eventoId);
    if (!_presencas.remove(k)) _presencas.add(k);
    notifyListeners();
  }

  int? votoEm(String postId) => _votosEnquete[_chave(postId)];

  void votar(String postId, int? opcao) {
    if (opcao == null) {
      _votosEnquete.remove(_chave(postId));
    } else {
      _votosEnquete[_chave(postId)] = opcao;
    }
    notifyListeners();
  }

  // Agenda / salas ----------------------------------------------------------
  List<Reserva> get _reservasBase =>
      [for (final r in Exemplos.reservas()) if (!_reservasCanceladas.contains(r.id)) r];

  List<Reserva> reservasAtivas() => [..._reservasBase, ..._reservasNovas];

  List<Reserva> get minhasReservas => [for (final r in reservasAtivas()) if (r.autorId == eu.id) r];

  void reservar(Reserva r) {
    _reservasNovas.add(r);
    notifyListeners();
  }

  Reserva novaReserva({required int salaIdx, required DateTime dia, required double inicio, required double fim, required String assunto}) {
    return Reserva(
      id: 'r-sess-${_idReserva++}',
      salaIdx: salaIdx,
      dia: dia,
      inicio: inicio,
      fim: fim,
      assunto: assunto,
      autorId: eu.id,
    );
  }

  void cancelarReserva(String id) {
    if (_reservasNovas.any((r) => r.id == id)) {
      _reservasNovas.removeWhere((r) => r.id == id);
    } else {
      _reservasCanceladas.add(id);
    }
    notifyListeners();
  }

  int confirmados(Evento e) => e.vao + (vai(e.id) ? 1 : 0);

  // Tarefas de integração ---------------------------------------------------
  String _chaveTarefa(String id) => '${empresa.id}|$id';

  List<Tarefa> tarefasIntegracao(String pessoaNovaId) => [
        for (final t in Exemplos.checklist(pessoaNovaId, empresa))
          Tarefa(
            id: t.id,
            fase: t.fase,
            titulo: t.titulo,
            responsavelId: t.responsavelId,
            prazo: t.prazo,
            atrasada: t.atrasada,
            status: statusTarefa(t.id, padrao: t.status),
          ),
      ];

  StatusTarefa statusTarefa(String id, {StatusTarefa? padrao}) => _statusTarefas[_chaveTarefa(id)] ?? padrao ?? StatusTarefa.aFazer;

  void mudarTarefa(String id, StatusTarefa status) {
    _statusTarefas[_chaveTarefa(id)] = status;
    notifyListeners();
  }
}

/// Deixa a sessão disponível na árvore e reconstrói quem depende dela.
class SessaoEscopo extends InheritedNotifier<SessaoDemo> {
  const SessaoEscopo({super.key, required SessaoDemo sessao, required super.child}) : super(notifier: sessao);

  static SessaoDemo of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SessaoEscopo>()!.notifier!;
}

extension SessaoContexto on BuildContext {
  SessaoDemo get sessao => SessaoEscopo.of(this);
}
