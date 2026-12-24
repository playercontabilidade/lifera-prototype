import 'package:flutter/material.dart';

import '../../dados/exemplos.dart';
import '../../dados/modelos.dart';
import '../../dados/ponto/agenda_ponto.dart';
import '../../dados/ponto/cadastros_ponto.dart';
import '../../dados/ponto/escalas_ponto.dart';
import '../../dados/ponto/espelho_abas.dart';
import '../../dados/ponto/espelho_ponto.dart';
import '../../dados/ponto/ponto_exemplos.dart';
import '../acesso/acesso.dart';
import '../acesso/modulo.dart';
import '../design_system/lf_tokens.dart';
import '../util/formatos.dart';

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
  List<PeriodoFerias> get ferias => PontoExemplos.ferias(empresa);
  List<Substituicao> get substituicoes => PontoExemplos.substituicoes(empresa);
  List<BloqueioAcesso> get bloqueios => PontoExemplos.bloqueios(empresa);
  List<Marcacao> get marcacoes => PontoExemplos.marcacoes(empresa);
  List<VigenciaEscala> get vigenciasEscala => PontoExemplos.vigencias(empresa);
  List<CienciaPonto> get ciencias => PontoExemplos.ciencias(empresa);
  List<AlteracaoCadastro> alteracoesDe(String pessoaId) =>
      [for (final a in PontoExemplos.alteracoes(empresa)) if (a.pessoaId == pessoaId) a];

  // Comunicados -------------------------------------------------------------
  String _ke(String id) => '${empresa.id}|$id';

  /// Todos os comunicados com as edições aplicadas, sem os excluídos (inclui os arquivados).
  /// Exemplo que já chega arquivado (só RH/Admin veem, em Gerenciar comunicados › Arquivados).
  Comunicado get _comunicadoArquivadoExemplo => Comunicado(
        id: 'c-arquivado',
        titulo: 'Campanha do agasalho 2026',
        resumo: 'A campanha terminou. Obrigado pelas doações.',
        conteudo: 'A campanha do agasalho terminou com 312 peças doadas. Obrigado a todos que participaram.',
        categoria: CategoriaComunicado.aviso,
        autorId: '${empresa.id}-1',
        publicadoEm: Exemplos.hoje.subtract(const Duration(days: 60)),
      );

  List<Comunicado> get _comunicadosBrutos => [
        for (final c in [...?_publicados[empresa.id], ...Exemplos.comunicados(empresa), _comunicadoArquivadoExemplo])
          if (!_comExcluidos.contains(_ke(c.id))) _comEditados[_ke(c.id)] ?? c,
      ];

  List<Comunicado> get todosComunicados {
    final lista = [for (final c in _comunicadosBrutos) if (!arquivado(c.id)) c];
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
    for (final c in _comunicadosBrutos) {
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

  /// Contador do menu (C9): 0 = sem contador. Só para módulo liberado.
  /// Mesma fonte do "Precisa de você" do Início, para os números baterem.
  int pendenciasDoMenu(Modulo m) {
    if (!liberado(m)) return 0;
    switch (m) {
      case Modulo.comunicacao:
        return pendentesDeLeitura();
      case Modulo.tarefas:
        final abertas = minhasTarefas().where((t) => !t.feita);
        return perfil == Perfil.colaborador ? abertas.length : abertas.where((t) => t.atrasada).length;
      case Modulo.biblioteca:
        if (perfil != Perfil.colaborador) return 0;
        return trilhaCompleta().where((x) => x.conteudo.progresso < 1).length;
      default:
        var total = 0;
        for (final p in Exemplos.pendencias(perfil)) {
          if (p.modulo != m) continue;
          total += int.tryParse(RegExp(r'^\d+').stringMatch(p.titulo) ?? '') ?? 1;
        }
        return total;
    }
  }

  void publicar(Comunicado c) {
    (_publicados[empresa.id] ??= []).insert(0, c);
    notifyListeners();
  }

  // Comunicação completa (V9) -----------------------------------------------
  final Map<String, Comunicado> _comEditados = {};
  final Set<String> _comArquivados = {};
  final Set<String> _comExcluidos = {};
  final Map<String, List<Comunicado>> _comRascunhos = {};

  bool get _gestaoMural => perfil == Perfil.admin || perfil == Perfil.rh;

  final Set<String> _comDesarquivados = {};

  bool arquivado(String comunicadoId) =>
      _comArquivados.contains(_ke(comunicadoId)) || (comunicadoId == 'c-arquivado' && !_comDesarquivados.contains(_ke(comunicadoId)));

  /// Só RH e Admin veem os arquivados.
  List<Comunicado> get comunicadosArquivados =>
      _gestaoMural ? [for (final c in _comunicadosBrutos) if (arquivado(c.id)) c] : const [];

  List<Comunicado> get rascunhosComunicado => _gestaoMural ? List.unmodifiable(_rascunhosDaEmpresa) : const [];

  /// Já começa com um rascunho de exemplo, para a aba Rascunhos ter o que mostrar.
  List<Comunicado> get _rascunhosDaEmpresa => _comRascunhos[empresa.id] ??= [
        Comunicado(
          id: 'c-rascunho',
          titulo: 'Nova política de home office',
          resumo: 'Quem pode, quantos dias por semana e como pedir.',
          conteudo: 'A partir de janeiro, o time administrativo pode trabalhar de casa até dois dias por semana, combinando com o gestor.',
          categoria: CategoriaComunicado.rh,
          autorId: '${empresa.id}-1',
          publicadoEm: Exemplos.hoje.subtract(const Duration(days: 1)),
        ),
      ];

  void salvarRascunhoComunicado(Comunicado c) {
    final lista = _rascunhosDaEmpresa;
    lista.removeWhere((x) => x.id == c.id);
    lista.insert(0, c);
    notifyListeners();
  }

  /// Publica um rascunho: sai de Rascunhos e entra em Comunicação.
  void publicarRascunhoComunicado(String id) {
    final lista = _rascunhosDaEmpresa;
    final i = lista.indexWhere((c) => c.id == id);
    if (i < 0) return;
    final c = lista.removeAt(i);
    publicar(Comunicado(
      id: c.id,
      titulo: c.titulo,
      resumo: c.resumo,
      conteudo: c.conteudo,
      categoria: c.categoria,
      autorId: c.autorId,
      publicadoEm: DateTime.now(),
      publico: c.publico,
      fixado: c.fixado,
      exigeConfirmacao: c.exigeConfirmacao,
    ));
  }

  void excluirRascunhoComunicado(String id) {
    _rascunhosDaEmpresa.removeWhere((c) => c.id == id);
    notifyListeners();
  }

  /// Edita depois de publicado: marca "editado" e mantém quem já confirmou.
  void editarComunicado(String id, {required String titulo, required String conteudo}) {
    final c = comunicado(id);
    if (c == null || !_gestaoMural) return;
    _comEditados[_ke(id)] = c.copiaCom(titulo: titulo, conteudo: conteudo, editado: true);
    notifyListeners();
  }

  void alternarFixado(String id) {
    final c = comunicado(id);
    if (c == null || !_gestaoMural) return;
    _comEditados[_ke(id)] = c.copiaCom(fixado: !c.fixado);
    notifyListeners();
  }

  void arquivarComunicado(String id) {
    if (!_gestaoMural) return;
    _comArquivados.add(_ke(id));
    _comDesarquivados.remove(_ke(id));
    notifyListeners();
  }

  void desarquivarComunicado(String id) {
    _comArquivados.remove(_ke(id));
    _comDesarquivados.add(_ke(id));
    notifyListeners();
  }

  void excluirComunicado(String id) {
    if (!_gestaoMural) return;
    _comExcluidos.add(_ke(id));
    _comArquivados.remove(_ke(id));
    notifyListeners();
  }

  // Mural de verdade (V9) ---------------------------------------------------
  final Map<String, List<Publicacao>> _postsNovos = {};
  final Map<String, Publicacao> _postsEditados = {};
  final Set<String> _postsApagados = {};
  final Map<String, String> _postsRemovidos = {};
  final Map<String, List<Comentario>> _comentariosNovos = {};
  final Set<String> _comentariosApagados = {};
  final Map<String, List<Denuncia>> _denunciasNovas = {};
  final Map<String, Denuncia> _denunciasAlteradas = {};
  final Map<String, List<Notificacao>> _avisosMural = {};
  int _idMural = 0;

  String _novoIdMural(String prefixo) => '$prefixo-${++_idMural}';

  /// Post de exemplo que já chega denunciado (só para a fila de Denúncias ter o que mostrar).
  Publicacao get _postDenunciado => Publicacao(
        id: 'p-denunciado',
        tipo: TipoPost.texto,
        autorId: '${empresa.id}-9',
        quando: Exemplos.hoje.subtract(const Duration(days: 3)),
        texto: 'Vendo moto usada, 2019, revisada. Chama no privado.',
        curtidas: 1,
        aplausos: 0,
        comentarios: 0,
      );

  List<Publicacao> get _postsBase => [
        ...?_postsNovos[empresa.id],
        ...(liberado(Modulo.comunicacao) ? Exemplos.publicacoes(empresa, comunicados) : const <Publicacao>[]),
        _postDenunciado,
      ];

  bool _vePost(Publicacao p) => _gestaoMural || p.autorId == eu.id || p.publico.inclui(eu);

  /// Feed do Início: posts novos no topo, sem os apagados e os tirados do ar.
  List<Publicacao> get feed => [
        for (final p in _postsBase)
          if (!_postsApagados.contains(_ke(p.id)) && !_postsRemovidos.containsKey(_ke(p.id)))
            if (_vePost(_postsEditados[_ke(p.id)] ?? p)) _postsEditados[_ke(p.id)] ?? p,
      ];

  /// Post pelo id, mesmo apagado ou fora do ar (nulo se não existe).
  Publicacao? post(String id) {
    for (final p in _postsBase) {
      if (p.id == id) return _postsEditados[_ke(p.id)] ?? p;
    }
    return null;
  }

  bool postApagado(String id) => _postsApagados.contains(_ke(id));

  /// Motivo de quando o RH tirou o post do ar.
  String? motivoRemocao(String id) => _postsRemovidos[_ke(id)];

  Publicacao postar({required String texto, bool soMinhaEquipe = false, List<FotoExemplo> fotos = const [], List<String> enquete = const []}) {
    final t = texto.trim();
    final opcoes = [for (final o in enquete) if (o.trim().isNotEmpty) (o.trim(), 0)];
    final p = Publicacao(
      id: _novoIdMural('post'),
      tipo: opcoes.length >= 2 ? TipoPost.enquete : fotos.isNotEmpty ? TipoPost.fotos : TipoPost.texto,
      autorId: eu.id,
      quando: DateTime.now(),
      texto: t,
      pergunta: opcoes.length >= 2 ? t : null,
      opcoes: opcoes.length >= 2 ? opcoes : const [],
      encerraEm: opcoes.length >= 2 ? 'em 3 dias' : null,
      fotos: fotos,
      curtidas: 0,
      aplausos: 0,
      comentarios: 0,
      publico: soMinhaEquipe ? Publico(TipoPublico.departamento, eu.departamento) : const Publico.todos(),
    );
    (_postsNovos[empresa.id] ??= []).insert(0, p);
    notifyListeners();
    return p;
  }

  /// V9 · reconhecimento pelo Compositor: 1 a 3 colegas, um valor da empresa e a mensagem; cada colega é avisado.
  Publicacao? reconhecer({required List<String> alvoIds, required String valor, required String texto, bool soMinhaEquipe = false}) {
    final alvos = [for (final id in alvoIds.toSet()) if (id != eu.id && pessoa(id) != null) id];
    if (alvos.isEmpty || alvos.length > 3 || texto.trim().isEmpty) return null;
    final p = Publicacao(
      id: _novoIdMural('post'),
      tipo: TipoPost.reconhecimento,
      autorId: eu.id,
      quando: DateTime.now(),
      texto: texto.trim(),
      alvoIds: alvos,
      valor: valor,
      curtidas: 0,
      aplausos: 0,
      comentarios: 0,
      publico: soMinhaEquipe ? Publico(TipoPublico.departamento, eu.departamento) : const Publico.todos(),
    );
    (_postsNovos[empresa.id] ??= []).insert(0, p);
    for (final id in alvos) {
      _avisarMural(id, '${eu.primeiroNome} reconheceu você no mural', '/inicio/post/${p.id}');
    }
    notifyListeners();
    return p;
  }

  bool podeEditarPost(Publicacao p) => p.autorId == eu.id;

  void editarPost(String id, {required String texto, bool? soMinhaEquipe}) {
    final p = post(id);
    if (p == null || !podeEditarPost(p) || texto.trim().isEmpty) return;
    _postsEditados[_ke(id)] = p.copiaCom(
      texto: texto.trim(),
      publico: soMinhaEquipe == null
          ? null
          : soMinhaEquipe
              ? Publico(TipoPublico.departamento, eu.departamento)
              : const Publico.todos(),
      editado: true,
    );
    notifyListeners();
  }

  void apagarPost(String id) {
    final p = post(id);
    if (p == null || !podeEditarPost(p)) return;
    _postsApagados.add(_ke(id));
    notifyListeners();
  }

  // Comentários
  List<Comentario> _comentariosBase(Publicacao p) {
    if (p.comentarios == 0 || p.id.startsWith('post-')) return const [];
    final e = empresa.id;
    final a = p.autorId == '$e-2' ? '$e-5' : '$e-2';
    final b = p.autorId == '$e-3' ? '$e-6' : '$e-3';
    return [
      Comentario(id: '${p.id}-c1', postId: p.id, autorId: a, texto: 'Muito bom! Parabéns a todos.', quando: p.quando.add(const Duration(hours: 1))),
      Comentario(id: '${p.id}-c2', postId: p.id, autorId: p.autorId, texto: 'Obrigado! Foi trabalho de todo mundo.', quando: p.quando.add(const Duration(hours: 2)), respostaDe: '${p.id}-c1'),
      Comentario(id: '${p.id}-c3', postId: p.id, autorId: b, texto: 'Contem comigo na próxima.', quando: p.quando.add(const Duration(hours: 3))),
    ];
  }

  List<Comentario> comentariosDe(String postId) {
    final p = post(postId);
    if (p == null) return const [];
    return [
      for (final c in [..._comentariosBase(p), ...?_comentariosNovos[_ke(postId)]])
        if (!_comentariosApagados.contains(_ke(c.id))) c,
    ];
  }

  Comentario? comentar(String postId, String texto, {String? respostaDe}) {
    final p = post(postId);
    final t = texto.trim();
    if (p == null || t.isEmpty) return null;
    final c = Comentario(id: _novoIdMural('com'), postId: postId, autorId: eu.id, texto: t, quando: DateTime.now(), respostaDe: respostaDe);
    (_comentariosNovos[_ke(postId)] ??= []).add(c);
    if (p.autorId != eu.id) _avisarMural(p.autorId, '${eu.primeiroNome} comentou na sua publicação', '/inicio/post/$postId');
    if (respostaDe != null) {
      for (final x in comentariosDe(postId)) {
        if (x.id == respostaDe && x.autorId != eu.id && x.autorId != p.autorId) {
          _avisarMural(x.autorId, '${eu.primeiroNome} respondeu ao seu comentário', '/inicio/post/$postId');
        }
      }
    }
    notifyListeners();
    return c;
  }

  /// Só quem escreveu apaga o próprio comentário.
  void apagarComentario(String comentarioId) {
    for (final lista in _comentariosNovos.values) {
      for (final c in lista) {
        if (c.id == comentarioId && c.autorId == eu.id) {
          _comentariosApagados.add(_ke(comentarioId));
          notifyListeners();
          return;
        }
      }
    }
  }

  // Avisos ao autor
  void _avisarMural(String pessoaId, String titulo, String caminho) {
    (_avisosMural[pessoaId] ??= []).insert(0, Notificacao(titulo: titulo, quando: 'agora', produto: Produto.intranet, caminho: caminho));
  }

  List<Notificacao> avisosMuralDe(String pessoaId) => List.unmodifiable(_avisosMural[pessoaId] ?? const []);

  /// Sino do topo: avisos desta sessão primeiro, depois os de exemplo.
  List<Notificacao> get notificacoes => [...avisosMuralDe(eu.id), ...Exemplos.notificacoes(empresa, perfil)];

  // Denúncias
  List<Denuncia> get _denunciasBase => [
        Denuncia(id: 'den-1', postId: 'p-denunciado', motivo: 'Assunto pessoal', quando: Exemplos.hoje.subtract(const Duration(days: 2)), quantas: 2),
        if (_postsBase.any((p) => p.id == 'p3'))
          Denuncia(
            id: 'den-0',
            postId: 'p3',
            motivo: 'Outro',
            quando: Exemplos.hoje.subtract(const Duration(days: 6)),
            estado: EstadoDenuncia.mantida,
          ),
      ];

  /// Fila de denúncias (só RH e Admin).
  List<Denuncia> get denuncias {
    if (!_gestaoMural) return const [];
    return [
      for (final d in [...?_denunciasNovas[empresa.id], ..._denunciasBase]) _denunciasAlteradas[_ke(d.id)] ?? d,
    ];
  }

  int get denunciasAbertas => denuncias.where((d) => d.estado == EstadoDenuncia.aberta).length;

  void denunciar(String postId, String motivo, {String explicacao = ''}) {
    (_denunciasNovas[empresa.id] ??= []).insert(
      0,
      Denuncia(id: _novoIdMural('den'), postId: postId, motivo: motivo, quando: DateTime.now(), explicacao: explicacao.trim()),
    );
    notifyListeners();
  }

  void manterDenuncia(String denunciaId) {
    for (final d in denuncias) {
      if (d.id == denunciaId) _denunciasAlteradas[_ke(d.id)] = d.copiaCom(estado: EstadoDenuncia.mantida);
    }
    notifyListeners();
  }

  /// RH tira o post do ar com motivo; o autor é avisado e as denúncias dele ficam resolvidas.
  bool removerPost(String postId, String motivo) {
    final p = post(postId);
    final m = motivo.trim();
    if (p == null || !_gestaoMural || m.isEmpty) return false;
    _postsRemovidos[_ke(postId)] = m;
    for (final d in denuncias) {
      if (d.postId == postId && d.estado == EstadoDenuncia.aberta) {
        _denunciasAlteradas[_ke(d.id)] = d.copiaCom(estado: EstadoDenuncia.removida, motivoRemocao: m);
      }
    }
    _avisarMural(p.autorId, 'Sua publicação foi tirada do ar pelo RH: $m', '/inicio/post/$postId');
    notifyListeners();
    return true;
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

  // Publicações programadas (V2) ------------------------------------------
  final Map<String, List<PublicacaoProgramada>> _pubsV2 = {};
  final Map<String, ConfigAniversarios> _configAniv = {};
  final Set<String> _anivPulados = {};
  int _idPub = 100;

  List<PublicacaoProgramada> get _pubsDaEmpresa =>
      _pubsV2.putIfAbsent(empresa.id, () => Exemplos.publicacoesProgramadas(empresa));

  /// Programada cuja hora já passou conta como publicada (no protótipo, ao abrir a tela).
  PublicacaoProgramada _efetiva(PublicacaoProgramada p, DateTime agora) =>
      p.status == StatusPublicacao.programada && p.quando != null && !p.quando!.isAfter(agora)
          ? p.copiaCom(status: StatusPublicacao.publicada)
          : p;

  /// Todas as publicações visíveis para o perfil: Gestor vê só as próprias (público da equipe).
  List<PublicacaoProgramada> get publicacoesProgramadas {
    final agora = DateTime.now();
    final todas = [for (final p in _pubsDaEmpresa) _efetiva(p, agora)];
    if (perfil == Perfil.gestor) return [for (final p in todas) if (p.autorId == eu.id) p];
    return todas;
  }

  PublicacaoProgramada? publicacaoProgramada(String id) {
    for (final p in publicacoesProgramadas) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Publicadas com "Mostrar no mural de notícias" e dentro do prazo (V10: dias e máximo vêm da configuração).
  List<PublicacaoProgramada> get publicacoesNoMuralNoticias {
    final agora = DateTime.now();
    final dias = Duration(days: configIntranet.diasMural);
    final lista = [
      for (final p in _pubsDaEmpresa)
        if (_efetiva(p, agora).status == StatusPublicacao.publicada && p.noMural && (p.quando ?? agora).add(dias).isAfter(agora))
          _efetiva(p, agora),
    ]..sort((a, b) => (b.quando ?? agora).compareTo(a.quando ?? agora));
    return lista.take(configIntranet.maxMural).toList();
  }

  // Administração da Intranet (V10) -----------------------------------------
  final Map<String, ConfigIntranet> _configIntranet = {};
  final Map<String, Privacidade> _privacidade = {};

  ConfigIntranet get configIntranet => _configIntranet[empresa.id] ?? const ConfigIntranet();

  /// Só Admin e RH salvam.
  bool salvarConfigIntranet(ConfigIntranet c) {
    if (perfil != Perfil.admin && perfil != Perfil.rh) return false;
    _configIntranet[empresa.id] = c;
    notifyListeners();
    return true;
  }

  /// Quem pode postar no mural do Início (V10 › Mural de notícias › Publica no mural).
  bool get podePublicarNoMural => switch (configIntranet.quemPublica) {
        'Só RH' => perfil == Perfil.admin || perfil == Perfil.rh,
        'Só gestores e RH' => perfil != Perfil.colaborador,
        _ => true,
      };

  /// Privacidade escolhida na Ficha (padrão: celular escondido, aniversário à vista).
  Privacidade privacidadeDe(String pessoaId) => _privacidade['${empresa.id}|$pessoaId'] ?? const Privacidade();

  /// Cada pessoa muda só a própria privacidade.
  void alterarPrivacidade(String pessoaId, Privacidade p) {
    if (pessoaId != eu.id) return;
    _privacidade['${empresa.id}|$pessoaId'] = p;
    notifyListeners();
  }

  bool escondeAniversario(String pessoaId) => privacidadeDe(pessoaId).escondeAniversario;

  /// Celular aparece para a própria pessoa, RH, Admin e o gestor dela; os outros só se ela deixar.
  bool veCelularDe(Pessoa p) =>
      p.id == eu.id || perfil == Perfil.admin || perfil == Perfil.rh || p.gestorId == eu.id || !privacidadeDe(p.id).escondeCelular;

  void _trocarPub(String id, PublicacaoProgramada Function(PublicacaoProgramada) f) {
    final lista = _pubsDaEmpresa;
    final i = lista.indexWhere((p) => p.id == id);
    if (i < 0) return;
    lista[i] = f(lista[i]);
    notifyListeners();
  }

  String _novoIdPub() => '${empresa.id}-pub-${++_idPub}';

  /// Programa (ou atualiza) a publicação. Data no passado não programa e devolve null.
  PublicacaoProgramada? programar(PublicacaoProgramada p) {
    if (p.quando == null || !p.quando!.isAfter(DateTime.now())) return null;
    final nova = p.copiaCom(
      id: p.id.isEmpty ? _novoIdPub() : p.id,
      autorId: p.autorId.isEmpty ? eu.id : p.autorId,
      status: StatusPublicacao.programada,
      muralAte: p.noMural ? p.quando!.add(Duration(days: configIntranet.diasMural)) : null,
    );
    _salvarPub(nova);
    return nova;
  }

  /// Publica já: nova (id vazio) ou existente.
  PublicacaoProgramada publicarAgora(PublicacaoProgramada p) {
    final agora = DateTime.now();
    final nova = p.copiaCom(
      id: p.id.isEmpty ? _novoIdPub() : p.id,
      autorId: p.autorId.isEmpty ? eu.id : p.autorId,
      status: StatusPublicacao.publicada,
      quando: agora,
      muralAte: p.noMural ? agora.add(Duration(days: configIntranet.diasMural)) : null,
    );
    _salvarPub(nova);
    return nova;
  }

  void publicarAgoraId(String id) {
    final p = publicacaoProgramada(id);
    if (p != null) publicarAgora(p);
  }

  PublicacaoProgramada salvarRascunho(PublicacaoProgramada p) {
    final nova = p.copiaCom(
      id: p.id.isEmpty ? _novoIdPub() : p.id,
      autorId: p.autorId.isEmpty ? eu.id : p.autorId,
      status: StatusPublicacao.rascunho,
      limparQuando: true,
    );
    _salvarPub(nova);
    return nova;
  }

  void _salvarPub(PublicacaoProgramada p) {
    final lista = _pubsDaEmpresa;
    final i = lista.indexWhere((x) => x.id == p.id);
    if (i < 0) {
      lista.add(p);
    } else {
      lista[i] = p;
    }
    notifyListeners();
  }

  /// Cancelar a programação volta a publicação para rascunho.
  void cancelarProgramacao(String id) =>
      _trocarPub(id, (p) => p.copiaCom(status: StatusPublicacao.rascunho, limparQuando: true));

  void tirarDoMural(String id) => _trocarPub(id, (p) => p.copiaCom(noMural: false));

  PublicacaoProgramada? duplicar(String id) {
    final p = publicacaoProgramada(id);
    if (p == null) return null;
    final copia = p.copiaCom(id: _novoIdPub(), titulo: '${p.titulo} (cópia)', status: StatusPublicacao.rascunho, limparQuando: true, vistos: 0);
    _salvarPub(copia);
    return copia;
  }

  ConfigAniversarios get configAniversarios => _configAniv[empresa.id] ?? const ConfigAniversarios();

  void alterarConfigAniversarios(ConfigAniversarios c) {
    _configAniv[empresa.id] = c;
    notifyListeners();
  }

  bool pulouAniversario(String pessoaId) => _anivPulados.contains('${empresa.id}|$pessoaId');

  /// Pula (ou volta a publicar) o parabéns automático de uma pessoa.
  void pularAniversario(String pessoaId) {
    final k = '${empresa.id}|$pessoaId';
    if (!_anivPulados.remove(k)) _anivPulados.add(k);
    notifyListeners();
  }

  /// Aniversariantes de hoje até o fim do mês (aba Aniversários automáticos).
  List<Pessoa> get proximosAniversarios {
    final h = Exemplos.hoje;
    return [for (final p in pessoas) if (p.nascimento.month == h.month && p.nascimento.day >= h.day && !escondeAniversario(p.id)) p]
      ..sort((a, b) => a.nascimento.day.compareTo(b.nascimento.day));
  }

  // Mural v3 ----------------------------------------------------------------
  String _chaveReacao(String postId, Reacao r) => '${_chave(postId)}|${r.name}';

  bool reagiu(String postId, Reacao r) => _reacoes.contains(_chaveReacao(postId, r));

  void alternarReacao(String postId, Reacao r) {
    final k = _chaveReacao(postId, r);
    if (!_reacoes.remove(k)) {
      _reacoes.add(k);
      final p = post(postId);
      if (p != null && p.autorId != eu.id) {
        _avisarMural(p.autorId, '${eu.primeiroNome} ${r == Reacao.curtir ? 'curtiu' : 'aplaudiu'} sua publicação', '/inicio/post/$postId');
      }
    }
    notifyListeners();
  }

  int totalReacao(Publicacao p, Reacao r) {
    final base = r == Reacao.curtir ? p.curtidas : p.aplausos;
    return base + (reagiu(p.id, r) ? 1 : 0);
  }

  bool deuParabens(String pessoaId) => _parabens.contains(_chave(pessoaId));

  final Map<String, String> _msgParabens = {};

  /// Mensagem que eu mandei no parabéns (V2 item 9); nula se mandei sem texto.
  String? mensagemParabens(String pessoaId) => _msgParabens[_chave(pessoaId)];

  void darParabens(String pessoaId, {String? mensagem}) {
    _parabens.add(_chave(pessoaId));
    final t = mensagem?.trim() ?? '';
    if (t.isNotEmpty) _msgParabens[_chave(pessoaId)] = t;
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

  int confirmados(Evento e) {
    // Eventos criados nesta sessão: conta convites "vai".
    if (_eventosNovos.any((x) => x.id == e.id)) {
      return convitesDo(e.id).where((c) => c.status == StatusConvite.vai).length;
    }
    // Eventos de exemplo (F11): base + presença da sessão.
    return e.vao + (vai(e.id) ? 1 : 0);
  }

  // Agenda · eventos (V5) -------------------------------------------------
  final List<Evento> _eventosNovos = [];
  final Map<String, Evento> _eventosEditados = {};
  final Set<String> _eventosCancelados = {};
  final List<Convite> _convites = [];
  final Map<String, StatusConvite> _respostasConvite = {};
  final Set<String> _presencaLista = {};
  final List<Sala> _salasExtra = [];
  final Map<int, Sala> _salasEditadas = {};
  final Set<int> _salasDesativadas = {};
  int _idEventoSess = 1;
  final Map<String, List<Notificacao>> _avisosAgenda = {};

  List<Evento> eventos() {
    final base = [
      for (final e in Exemplos.eventos())
        if (!_eventosCancelados.contains(e.id)) _eventosEditados[e.id] ?? e,
      for (final e in _eventosNovos)
        if (!_eventosCancelados.contains(e.id)) e,
    ];
    return base;
  }

  Evento? evento(String id) {
    for (final e in eventos()) {
      if (e.id == id) return e;
    }
    return null;
  }

  List<Convite> convitesDo(String eventoId) {
    final seed = _convitesSeed(eventoId);
    final mapa = <String, Convite>{for (final c in seed) c.pessoaId: c};
    for (final c in _convites.where((c) => c.eventoId == eventoId)) {
      mapa[c.pessoaId] = c;
    }
    for (final e in _respostasConvite.entries) {
      final parts = e.key.split('|');
      if (parts.length == 2 && parts[0] == eventoId) {
        mapa[parts[1]] = Convite(eventoId: eventoId, pessoaId: parts[1], status: e.value);
      }
    }
    return mapa.values.toList();
  }

  List<Convite> _convitesSeed(String eventoId) {
    final e = evento(eventoId);
    if (e == null || !e.pedeConfirmacao) return const [];
    // Seeds estáveis para o evento de hoje (demo do mock).
    if (eventoId == 'e-hoje') {
      final eId = empresa.id;
      final ids = ['$eId-4', '$eId-2', '$eId-3', '$eId-9', '$eId-5', '$eId-0', '$eId-1', '$eId-7'];
      const statuses = [
        StatusConvite.vai,
        StatusConvite.vai,
        StatusConvite.talvez,
        StatusConvite.naoVai,
        StatusConvite.convidado,
        StatusConvite.vai,
        StatusConvite.convidado,
        StatusConvite.vai,
      ];
      return [for (var i = 0; i < ids.length; i++) Convite(eventoId: eventoId, pessoaId: ids[i], status: statuses[i])];
    }
    return [for (final p in pessoas.where(e.publico.inclui)) if (p.id != e.organizadorId) Convite(eventoId: eventoId, pessoaId: p.id)];
  }

  String _hh(double h) {
    final m = ((h - h.floor()) * 60).round();
    return '${h.floor().toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
  }

  /// Conflito de sala: devolve a reserva que ocupa o horário (se houver).
  Reserva? conflitoDeSala({
    required int salaIdx,
    required DateTime dia,
    required double inicio,
    required double fim,
    String? ignorarId,
  }) {
    bool mesmo(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
    for (final r in reservasAtivas()) {
      if (ignorarId != null && r.id == ignorarId) continue;
      if (r.salaIdx != salaIdx || !mesmo(r.dia, dia)) continue;
      if (inicio < r.fim && fim > r.inicio) return r;
    }
    return null;
  }

  String mensagemConflito(Reserva r) {
    final sala = salas()[r.salaIdx].nome;
    final quem = pessoa(r.autorId)?.nome.split(' ').first ?? 'Alguém';
    return '$sala ocupada das ${_hh(r.inicio)} às ${_hh(r.fim)} por $quem';
  }

  Evento criarEvento({
    required String titulo,
    required DateTime data,
    required double inicio,
    required double fim,
    required String local,
    required Color cor,
    Publico publico = const Publico.todos(),
    int? salaIdx,
    String lembrete = 'Sem lembrete',
    bool pedeConfirmacao = false,
    String descricao = '',
    bool diaInteiro = false,
    bool criarAlbumDepois = false,
  }) {
    final id = 'ev-sess-${_idEventoSess++}';
    final e = Evento(
      id: id,
      titulo: titulo.trim(),
      data: data,
      hora: diaInteiro ? 'Dia inteiro' : _hh(inicio),
      local: local,
      vao: 0,
      cor: cor,
      inicio: inicio,
      fim: fim,
      organizadorId: eu.id,
      publico: publico,
      salaIdx: salaIdx,
      lembrete: lembrete,
      pedeConfirmacao: pedeConfirmacao,
      descricao: descricao,
      diaInteiro: diaInteiro,
      criarAlbumDepois: criarAlbumDepois,
    );
    _eventosNovos.insert(0, e);
    for (final p in pessoas.where(publico.inclui)) {
      if (p.id == eu.id) continue;
      _convites.add(Convite(eventoId: id, pessoaId: p.id));
    }
    if (salaIdx != null && !diaInteiro) {
      reservar(Reserva(
        id: 'r-ev-$id',
        salaIdx: salaIdx,
        dia: DateTime(data.year, data.month, data.day),
        inicio: inicio,
        fim: fim,
        assunto: titulo.trim(),
        autorId: eu.id,
      ));
    }
    if (criarAlbumDepois) {
      criarAlbum(
        titulo: titulo.trim(),
        categoria: 'Eventos',
        eventoId: id,
        rascunho: true,
        fotos: const [],
      );
    }
    notifyListeners();
    return e;
  }

  void cancelarEvento(String id) {
    final e = evento(id);
    if (e == null) return;
    if (!_gestaoAgenda && e.organizadorId != eu.id) return;
    _eventosCancelados.add(id);
    if (e.salaIdx != null) {
      for (final r in [...reservasAtivas()]) {
        if (r.assunto == e.titulo && r.salaIdx == e.salaIdx) cancelarReserva(r.id);
      }
    }
    for (final c in convitesDo(id)) {
      _avisarAgenda(c.pessoaId, 'Evento cancelado: ${e.titulo}', '/agenda');
    }
    notifyListeners();
  }

  /// Edita título, onde, descrição, lembrete e pedido de confirmação. Organizador ou RH/Admin.
  /// Convidados são avisados. Falso se não pode ou se o título tem menos de 3 letras.
  bool editarEvento(String id, {String? titulo, String? local, String? descricao, String? lembrete, bool? pedeConfirmacao}) {
    final e = evento(id);
    if (e == null || (!_gestaoAgenda && e.organizadorId != eu.id)) return false;
    if (titulo != null && titulo.trim().length < 3) return false;
    final novo = e.copiaCom(
      titulo: titulo?.trim(),
      local: local?.trim(),
      descricao: descricao?.trim(),
      lembrete: lembrete,
      pedeConfirmacao: pedeConfirmacao,
    );
    final i = _eventosNovos.indexWhere((x) => x.id == id);
    if (i >= 0) {
      _eventosNovos[i] = novo;
    } else {
      _eventosEditados[id] = novo;
    }
    for (final c in convitesDo(id)) {
      if (c.pessoaId != eu.id) _avisarAgenda(c.pessoaId, 'Evento atualizado: ${novo.titulo}', '/agenda/$id');
    }
    notifyListeners();
    return true;
  }

  /// Avisa quem ainda não respondeu. Devolve quantas pessoas foram lembradas (0 se não pode).
  int lembrarConvidados(String eventoId) {
    final e = evento(eventoId);
    if (e == null || (!_gestaoAgenda && e.organizadorId != eu.id)) return 0;
    var n = 0;
    for (final c in convitesDo(eventoId)) {
      if (c.status != StatusConvite.convidado || c.pessoaId == eu.id) continue;
      _avisarAgenda(c.pessoaId, 'Confirme sua presença: ${e.titulo}', '/agenda/$eventoId');
      n++;
    }
    if (n > 0) notifyListeners();
    return n;
  }

  void responderConvite(String eventoId, StatusConvite status) {
    _respostasConvite['$eventoId|${eu.id}'] = status;
    notifyListeners();
  }

  StatusConvite? minhaResposta(String eventoId) => _respostasConvite['$eventoId|${eu.id}'];

  void marcarPresenca(String eventoId, String pessoaId, bool presente) {
    final k = '$eventoId|$pessoaId';
    if (presente) {
      _presencaLista.add(k);
    } else {
      _presencaLista.remove(k);
    }
    notifyListeners();
  }

  bool presenteEm(String eventoId, String pessoaId) => _presencaLista.contains('$eventoId|$pessoaId');

  void _avisarAgenda(String pessoaId, String titulo, String caminho) {
    (_avisosAgenda[pessoaId] ??= []).insert(
      0,
      Notificacao(titulo: titulo, quando: 'agora', produto: Produto.intranet, caminho: caminho),
    );
  }

  List<Notificacao> avisosAgendaDe(String pessoaId) => List.unmodifiable(_avisosAgenda[pessoaId] ?? const []);

  bool get _gestaoAgenda => perfil == Perfil.rh || perfil == Perfil.admin;

  List<Reserva> reservarRecorrente({
    required int salaIdx,
    required DateTime inicio,
    required DateTime ate,
    required double horaIni,
    required double horaFim,
    required String assunto,
    required String repeticao,
  }) {
    final criadas = <Reserva>[];
    var dia = DateTime(inicio.year, inicio.month, inicio.day);
    final fim = DateTime(ate.year, ate.month, ate.day);
    while (!dia.isAfter(fim)) {
      final livre = conflitoDeSala(salaIdx: salaIdx, dia: dia, inicio: horaIni, fim: horaFim) == null;
      final util = dia.weekday >= DateTime.monday && dia.weekday <= DateTime.friday;
      final inclui = switch (repeticao) {
        'Não repete' => dia == DateTime(inicio.year, inicio.month, inicio.day),
        'Todo dia útil' => util,
        'Toda semana' => dia.weekday == inicio.weekday,
        'Todo mês' => dia.day == inicio.day,
        _ => false,
      };
      if (inclui && livre) {
        final r = novaReserva(salaIdx: salaIdx, dia: dia, inicio: horaIni, fim: horaFim, assunto: assunto);
        reservar(r);
        criadas.add(r);
      }
      if (repeticao == 'Não repete') break;
      dia = dia.add(const Duration(days: 1));
    }
    notifyListeners();
    return criadas;
  }

  List<Sala> salas() {
    final base = [
      for (var i = 0; i < Exemplos.salas.length; i++)
        _salasEditadas[i] ??
            (_salasDesativadas.contains(i) ? Exemplos.salas[i].copiaCom(ativa: false) : Exemplos.salas[i]),
      ..._salasExtra,
    ];
    return base;
  }

  void salvarSala(Sala sala, {int? indice}) {
    if (!_gestaoAgenda) return;
    if (indice != null && indice < Exemplos.salas.length) {
      _salasEditadas[indice] = sala;
      if (sala.ativa) {
        _salasDesativadas.remove(indice);
      } else {
        _salasDesativadas.add(indice);
      }
    } else {
      _salasExtra.add(sala);
    }
    notifyListeners();
  }

  void alternarSalaAtiva(int indice, bool ativa) {
    if (!_gestaoAgenda) return;
    final atual = salas()[indice];
    salvarSala(atual.copiaCom(ativa: ativa), indice: indice);
  }

  // Tarefas de integração ---------------------------------------------------
  String _chaveTarefa(String id) => '${empresa.id}|$id';

  ModeloChecklist _modelo = ModeloChecklist.padrao();
  final List<IntegracaoNova> _integracoesNovas = [];
  final Map<String, List<Tarefa>> _checklistsGerados = {};
  final Map<String, List<Tarefa>> _tarefasExtras = {};
  final Map<String, ({DateTime em, String por, String? comentario})> _conclusoes = {};
  final Map<String, List<Notificacao>> _avisosTarefas = {};
  int _idTarefaSess = 1;
  int _idIntegracaoSess = 1;

  static DateTime _dia(DateTime d) => DateTime(d.year, d.month, d.day);

  bool get _gestaoTarefas => perfil == Perfil.rh || perfil == Perfil.admin;

  /// Modelo vigente. Quem edita trabalha numa cópia e grava com [salvarModeloChecklist].
  ModeloChecklist get modeloChecklist => _modelo;

  /// Vale só para quem for cadastrado depois: checklists já gerados não mudam.
  void salvarModeloChecklist(ModeloChecklist novo) {
    if (!_gestaoTarefas) return;
    _modelo = novo.copia();
    notifyListeners();
  }

  List<String> pessoasEmIntegracao() => [
        for (final x in Exemplos.emIntegracao(empresa)) x.$1,
        for (final n in _integracoesNovas) if (n.id.startsWith('${empresa.id}-')) n.id,
      ];

  IntegracaoNova? integracaoNova(String id) {
    for (final n in _integracoesNovas) {
      if (n.id == id) return n;
    }
    return null;
  }

  String nomeIntegrante(String id) => integracaoNova(id)?.nome ?? pessoa(id)?.nome ?? 'Pessoa';

  String cargoIntegrante(String id) {
    final n = integracaoNova(id);
    if (n != null) return n.cargo;
    final p = pessoa(id);
    return p == null ? '' : '${p.cargo} · ${p.departamento}';
  }

  /// Data de entrada: os prazos relativos do modelo contam a partir dela.
  DateTime entradaDe(String id) {
    final n = integracaoNova(id);
    if (n != null) return n.entrada;
    final h = _dia(Exemplos.hoje);
    return DateTime(h.year, h.month, h.day - 4);
  }

  String? _gestorDe(String id) => integracaoNova(id)?.gestorId ?? pessoa(id)?.gestorId;

  String? _idResp(RespTarefa r, {String? gestorId, String? escolhida}) {
    switch (r) {
      case RespTarefa.rh:
        for (final p in pessoas) {
          if (p.perfil == Perfil.rh) return p.id;
        }
        return '${empresa.id}-1';
      case RespTarefa.ti:
        return '${empresa.id}-0';
      case RespTarefa.gestor:
        if (gestorId != null) return gestorId;
        for (final p in pessoas) {
          if (p.perfil == Perfil.gestor) return p.id;
        }
        return '${empresa.id}-3';
      case RespTarefa.propria:
        return null;
      case RespTarefa.escolhida:
        return escolhida;
    }
  }

  /// Quem faz a tarefa, para agrupar ("Quem faz o quê").
  RespTarefa respDe(Tarefa t) {
    if (t.resp != null) return t.resp!;
    if (t.responsavelId == null) return RespTarefa.propria;
    if (t.responsavelId == '${empresa.id}-0') return RespTarefa.ti;
    return pessoa(t.responsavelId!)?.perfil == Perfil.rh ? RespTarefa.rh : RespTarefa.gestor;
  }

  /// Cadastro de pessoa nova: monta o checklist do modelo, com prazo contado da entrada
  /// e o responsável padrão de cada tarefa, e avisa cada responsável.
  IntegracaoNova gerarChecklist({
    String? pessoaId,
    required String nome,
    required String cargo,
    required DateTime entrada,
    String? gestorId,
  }) {
    final id = pessoaId ?? '${empresa.id}-novo-${_idIntegracaoSess++}';
    final dia = _dia(entrada);
    final nova = IntegracaoNova(id: id, nome: nome, cargo: cargo, entrada: dia, gestorId: gestorId);
    _integracoesNovas.removeWhere((n) => n.id == id);
    _integracoesNovas.add(nova);
    final tarefas = <Tarefa>[];
    for (final f in _modelo.fases) {
      for (final t in f.tarefas) {
        final prazo = DateTime(dia.year, dia.month, dia.day + t.prazoDias);
        tarefas.add(Tarefa(
          id: '$id|${t.id}',
          fase: f.nome,
          titulo: t.titulo,
          responsavelId: _idResp(t.resp, gestorId: gestorId),
          pessoaId: id,
          prazo: Fmt.diaMes(prazo),
          prazoDia: prazo,
          resp: t.resp,
          obrigatoria: t.obrigatoria,
          status: StatusTarefa.aFazer,
          atrasada: false,
        ));
      }
    }
    _checklistsGerados[id] = tarefas;
    final porResp = <String, int>{};
    for (final t in tarefas) {
      final r = t.responsavelId;
      if (r != null) porResp[r] = (porResp[r] ?? 0) + 1;
    }
    porResp.forEach((resp, n) {
      _avisarTarefa(resp, '${Fmt.plural(n, 'tarefa', 'tarefas')} de integração de $nome para você', '/tarefas/minhas');
    });
    notifyListeners();
    return nova;
  }

  List<Tarefa> _base(String id) => _checklistsGerados[id] ?? Exemplos.checklist(id, empresa);

  List<Tarefa> _comExtras(String id, List<Tarefa> base) {
    final lista = [...base];
    for (final e in _tarefasExtras[id] ?? const <Tarefa>[]) {
      var pos = -1;
      for (var i = 0; i < lista.length; i++) {
        if (lista[i].fase == e.fase) pos = i;
      }
      pos < 0 ? lista.add(e) : lista.insert(pos + 1, e);
    }
    return lista;
  }

  Tarefa _montar(Tarefa t) {
    final k = _chaveTarefa(t.id);
    final status = _statusTarefas[k] ?? t.status;
    if (status != StatusTarefa.feito) {
      final atras = t.prazoDia != null && t.prazoDia!.isBefore(_dia(Exemplos.hoje));
      return t.copiaCom(status: status, atrasada: atras, limparConclusao: true);
    }
    final c = _conclusoes[k];
    return t.copiaCom(status: status, atrasada: false, concluidaEm: c?.em, concluidaPor: c?.por, comentario: c?.comentario);
  }

  List<Tarefa> tarefasIntegracao(String pessoaNovaId) => [for (final t in _comExtras(pessoaNovaId, _base(pessoaNovaId))) _montar(t)];

  List<Tarefa> todasTarefas() => [for (final id in pessoasEmIntegracao()) ...tarefasIntegracao(id)];

  Tarefa? _acharTarefa(String id) {
    for (final t in todasTarefas()) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// Colaborador só age nas próprias; gestor, nas próprias e nas da equipe; RH e Admin, em todas.
  bool podeAgirNaTarefa(Tarefa t) {
    if (_gestaoTarefas) return true;
    if (t.responsavelId == eu.id) return true;
    if (t.doIntegrante && t.pessoaId == eu.id) return true;
    if (perfil == Perfil.gestor && t.pessoaId != null && _gestorDe(t.pessoaId!) == eu.id) return true;
    return false;
  }

  /// O que esta pessoa pode ver em "Minhas tarefas".
  List<Tarefa> minhasTarefas() => [for (final t in todasTarefas()) if (podeAgirNaTarefa(t)) t];

  ({int feitas, int total}) progressoDe(String pessoaId) {
    final l = tarefasIntegracao(pessoaId);
    return (feitas: l.where((t) => t.feita).length, total: l.length);
  }

  bool integracaoConcluida(String pessoaId) {
    final l = tarefasIntegracao(pessoaId);
    return l.isNotEmpty && l.where((t) => t.obrigatoria).every((t) => t.feita);
  }

  StatusTarefa statusTarefa(String id, {StatusTarefa? padrao}) => _statusTarefas[_chaveTarefa(id)] ?? padrao ?? StatusTarefa.aFazer;

  void mudarTarefa(String id, StatusTarefa status) {
    _aplicarStatus(id, status, null);
    notifyListeners();
  }

  /// Conclui com comentário opcional; fica registrado quem e quando. Falso se a pessoa não pode agir nela.
  bool concluirTarefa(String id, {String? comentario}) {
    final t = _acharTarefa(id);
    if (t == null || !podeAgirNaTarefa(t)) return false;
    final c = comentario?.trim();
    _aplicarStatus(id, StatusTarefa.feito, c == null || c.isEmpty ? null : c);
    notifyListeners();
    return true;
  }

  void _aplicarStatus(String id, StatusTarefa status, String? comentario) {
    final k = _chaveTarefa(id);
    _statusTarefas[k] = status;
    if (status != StatusTarefa.feito) {
      _conclusoes.remove(k);
      return;
    }
    _conclusoes[k] = (em: DateTime.now(), por: eu.id, comentario: comentario);
    final pessoaId = id.split('|').first;
    if (integracaoConcluida(pessoaId)) {
      for (final p in pessoas) {
        if (p.perfil == Perfil.rh) _avisarTarefa(p.id, 'Integração concluída: ${nomeIntegrante(pessoaId)}', '/tarefas');
      }
    }
  }

  /// Tarefa avulsa de uma integração em andamento; não muda o modelo.
  Tarefa? criarTarefa({
    required String pessoaId,
    required String titulo,
    required String fase,
    required RespTarefa resp,
    required int prazoDias,
    String? responsavelEscolhidoId,
    String? observacao,
  }) {
    if (perfil == Perfil.colaborador || titulo.trim().isEmpty) return null;
    final entrada = entradaDe(pessoaId);
    final prazo = DateTime(entrada.year, entrada.month, entrada.day + prazoDias);
    final t = Tarefa(
      id: '$pessoaId|x${_idTarefaSess++}',
      fase: fase,
      titulo: titulo.trim(),
      responsavelId: _idResp(resp, gestorId: _gestorDe(pessoaId), escolhida: responsavelEscolhidoId),
      pessoaId: pessoaId,
      prazo: Fmt.diaMes(prazo),
      prazoDia: prazo,
      resp: resp,
      observacao: observacao == null || observacao.trim().isEmpty ? null : observacao.trim(),
      status: StatusTarefa.aFazer,
      atrasada: false,
    );
    (_tarefasExtras[pessoaId] ??= []).add(t);
    _avisarTarefa(t.responsavelId ?? pessoaId, 'Nova tarefa de integração: ${t.titulo}', '/tarefas/minhas');
    notifyListeners();
    return t;
  }

  void _avisarTarefa(String pessoaId, String titulo, String caminho) {
    // R1: aviso de tarefa acompanha o produto de Tarefas (Ponto Ágil).
    (_avisosTarefas[pessoaId] ??= []).insert(0, Notificacao(titulo: titulo, quando: 'agora', produto: Produto.pontoAgil, caminho: caminho));
  }

  /// Avisos guardados mais os de tarefa atrasada, que vão para o responsável e para o RH.
  List<Notificacao> avisosTarefasDe(String pessoaId) {
    final ehRh = pessoa(pessoaId)?.perfil == Perfil.rh;
    return [
      for (final t in todasTarefas())
        if (t.atrasada && ((t.responsavelId ?? t.pessoaId) == pessoaId || ehRh))
          Notificacao(
            titulo: 'Tarefa atrasada: ${t.titulo} · ${nomeIntegrante(t.pessoaId ?? '')}',
            quando: 'hoje 08:00',
            produto: Produto.pontoAgil, // R1: Tarefas é do Ponto Ágil.
            caminho: '/tarefas/minhas',
          ),
      ...?_avisosTarefas[pessoaId],
    ];
  }

  // Biblioteca --------------------------------------------------------------
  final Map<String, List<ConteudoBiblioteca>> _conteudosNovos = {};
  final Map<String, List<EtapaTrilha>> _etapasTrilha = {};
  final Map<String, ConfigQuiz> _quizzes = {};
  final Set<String> _concluidosBib = {};
  final Map<String, List<ResultadoQuiz>> _resultadosQuiz = {};
  final Set<String> _selosBib = {};
  final Map<String, List<Notificacao>> _avisosBib = {};
  int _idConteudoSess = 1;

  bool get _gestaoBib => perfil == Perfil.rh || perfil == Perfil.admin;

  String _kBib(String id) => '${empresa.id}|$id';
  String _kBibEu(String id) => '${empresa.id}|${eu.id}|$id';

  List<ConteudoBiblioteca> _todosConteudos() => [...Exemplos.conteudos(empresa), ...?_conteudosNovos[empresa.id]];

  List<EtapaTrilha> etapasDaTrilha() => List.unmodifiable(_etapasTrilha[empresa.id] ??= Exemplos.etapasTrilha(empresa));

  bool _visivelBib(ConteudoBiblioteca c) {
    if (_gestaoBib) return true;
    return switch (c.publico) {
      'Gestores' => perfil == Perfil.gestor,
      'Só quem está em integração' => pessoasEmIntegracao().contains(eu.id),
      _ => true,
    };
  }

  /// Conteúdo como a pessoa logada o vê: etapa pela ordem atual da trilha, progresso dela e info do quiz.
  ConteudoBiblioteca _vistaBib(ConteudoBiblioteca c) {
    final etapas = etapasDaTrilha();
    final idx = etapas.indexWhere((e) => e.conteudoId == c.id);
    final feito = _concluidosBib.contains(_kBibEu(c.id));
    return c.copiaCom(
      etapaTrilha: idx >= 0 ? idx + 1 : null,
      progresso: feito ? 1 : c.progresso,
      info: c.tipo == TipoConteudoBiblioteca.quiz ? Fmt.plural(quizDe(c.id)?.perguntas.length ?? 0, 'pergunta', 'perguntas') : null,
    );
  }

  ConteudoBiblioteca? conteudo(String id) {
    for (final c in _todosConteudos()) {
      if (c.id == id) return _vistaBib(c);
    }
    return null;
  }

  List<ConteudoBiblioteca> conteudosBiblioteca() => [for (final c in _todosConteudos()) if (_visivelBib(c)) _vistaBib(c)];

  /// Trilha na ordem de hoje, valendo para todos.
  List<({ConteudoBiblioteca conteudo, EtapaTrilha etapa})> trilhaCompleta() {
    final out = <({ConteudoBiblioteca conteudo, EtapaTrilha etapa})>[];
    for (final e in etapasDaTrilha()) {
      final c = conteudo(e.conteudoId);
      if (c != null) out.add((conteudo: c, etapa: e));
    }
    return out;
  }

  bool conteudoConcluido(String id) => conteudo(id)?.progresso == 1;

  /// Todas as etapas obrigatórias feitas por quem está logado.
  bool get integracaoBibConcluida {
    final obrigatorias = trilhaCompleta().where((x) => x.etapa.obrigatoria).toList();
    return obrigatorias.isNotEmpty && obrigatorias.every((x) => x.conteudo.progresso >= 1);
  }

  bool get temSeloIntegracao => _selosBib.contains('${empresa.id}|${eu.id}');

  void _avisarBib(String pessoaId, String titulo, String caminho) {
    (_avisosBib[pessoaId] ??= []).insert(0, Notificacao(titulo: titulo, quando: 'agora', produto: Produto.intranet, caminho: caminho));
  }

  List<Notificacao> avisosBibliotecaDe(String pessoaId) => List.unmodifiable(_avisosBib[pessoaId] ?? const []);

  void _verificarSelo() {
    final k = '${empresa.id}|${eu.id}';
    if (!integracaoBibConcluida || _selosBib.contains(k)) return;
    _selosBib.add(k);
    for (final p in pessoas) {
      if (p.perfil == Perfil.rh) _avisarBib(p.id, '${eu.nome} concluiu a trilha de integração', '/biblioteca/progresso');
    }
  }

  /// Marcação manual de vídeo ou documento. Quiz só conclui passando na nota.
  bool marcarConcluido(String id) {
    final c = conteudo(id);
    if (c == null || c.tipo == TipoConteudoBiblioteca.quiz) return false;
    _concluidosBib.add(_kBibEu(id));
    _verificarSelo();
    notifyListeners();
    return true;
  }

  ConfigQuiz? quizDe(String id) {
    final k = _kBib(id);
    if (id == 'b5') return _quizzes[k] ??= Exemplos.quizSeguranca();
    return _quizzes[k];
  }

  List<ResultadoQuiz> resultadosDoQuiz(String id) => List.unmodifiable(_resultadosQuiz[_kBibEu(id)] ?? const []);

  bool aprovadoNoQuiz(String id) => resultadosDoQuiz(id).any((r) => r.passou);

  bool podeTentarQuiz(String id) {
    final q = quizDe(id);
    if (q == null || aprovadoNoQuiz(id)) return false;
    return q.tentativas == null || resultadosDoQuiz(id).length < q.tentativas!;
  }

  /// Corrige o quiz. Passou: etapa concluída (e selo se fechar a trilha obrigatória).
  /// Abaixo da nota: não conclui; se acabarem as tentativas o RH é avisado.
  ResultadoQuiz? responderQuiz(String id, List<int?> respostas) {
    final q = quizDe(id);
    if (q == null || !podeTentarQuiz(id) || respostas.length != q.perguntas.length) return null;
    var acertos = 0;
    for (final (i, p) in q.perguntas.indexed) {
      if (respostas[i] == p.certa) acertos++;
    }
    final lista = _resultadosQuiz[_kBibEu(id)] ??= [];
    final r = ResultadoQuiz(
      conteudoId: id,
      respostas: List.of(respostas),
      acertos: acertos,
      total: q.perguntas.length,
      notaMinima: q.notaMinima,
      tentativa: lista.length + 1,
      em: DateTime.now(),
    );
    lista.add(r);
    if (r.passou) {
      _concluidosBib.add(_kBibEu(id));
      _verificarSelo();
    } else if (q.tentativas != null && lista.length >= q.tentativas!) {
      for (final p in pessoas) {
        if (p.perfil == Perfil.rh) _avisarBib(p.id, '${eu.nome} ficou sem tentativas em "${conteudo(id)?.titulo}"', '/biblioteca/progresso');
      }
    }
    notifyListeners();
    return r;
  }

  /// Publica um conteúdo. Nulo se não for RH/Admin, se o título for curto ou se o quiz for inválido
  /// (pergunta sem texto, alternativa vazia ou sem alternativa certa).
  ConteudoBiblioteca? criarConteudo({
    required TipoConteudoBiblioteca tipo,
    required String titulo,
    required String categoria,
    String descricao = '',
    String? link,
    String? arquivo,
    String publico = 'Toda a empresa',
    bool naTrilha = false,
    int etapa = 1,
    bool obrigatorio = false,
    int? prazoDias,
    ConfigQuiz? quiz,
  }) {
    if (!_gestaoBib || titulo.trim().length < 3) return null;
    if (tipo == TipoConteudoBiblioteca.quiz && (quiz == null || !quiz.valido)) return null;
    final id = 'bn${_idConteudoSess++}';
    final (cor, icone, info) = switch (tipo) {
      TipoConteudoBiblioteca.video => (LfCores.primaria, Icons.play_circle_outline, 'Vídeo'),
      TipoConteudoBiblioteca.documento => (LfCores.erroTexto, Icons.description_outlined, arquivo ?? 'Documento'),
      TipoConteudoBiblioteca.quiz => (LfCores.secundariaTexto, Icons.quiz_outlined, Fmt.plural(quiz!.perguntas.length, 'pergunta', 'perguntas')),
    };
    final c = ConteudoBiblioteca(
      id: id,
      titulo: titulo.trim(),
      categoria: categoria,
      tipo: tipo,
      info: info,
      cor: cor,
      icone: icone,
      descricao: descricao.trim(),
      publico: publico,
      link: link == null || link.trim().isEmpty ? null : link.trim(),
      arquivo: arquivo,
      obrigatorio: obrigatorio,
      prazoDias: obrigatorio ? (prazoDias ?? 7) : null,
    );
    (_conteudosNovos[empresa.id] ??= []).add(c);
    if (quiz != null) _quizzes[_kBib(id)] = quiz.copia();
    if (naTrilha) {
      final etapas = [...etapasDaTrilha()];
      etapas.insert((etapa - 1).clamp(0, etapas.length), EtapaTrilha(conteudoId: id, obrigatoria: obrigatorio, prazoDias: prazoDias ?? 7));
      _etapasTrilha[empresa.id] = etapas;
    }
    notifyListeners();
    return c;
  }

  /// Nova ordem, obrigatoriedade e prazos: vale para todos. Quem já concluiu uma etapa não perde o que fez.
  bool editarTrilha(List<EtapaTrilha> novas) {
    if (!_gestaoBib) return false;
    final atuais = etapasDaTrilha().map((e) => e.conteudoId).toSet();
    if (novas.length != atuais.length || !novas.every((e) => atuais.contains(e.conteudoId))) return false;
    _etapasTrilha[empresa.id] = List.of(novas);
    notifyListeners();
    return true;
  }

  /// Andamento das pessoas novas na trilha. Atrasado = há etapa obrigatória vencida que ainda não fez.
  List<({String nome, int feitas, int total, bool atrasado})> andamentoTrilha() {
    final etapas = etapasDaTrilha();
    final diasDeCasa = _dia(Exemplos.hoje).difference(entradaDe('')).inDays;
    final vencidas = etapas.where((e) => e.obrigatoria && e.prazoDias < diasDeCasa).length;
    return [
      for (final a in Exemplos.andamentoNovosColaboradores)
        (nome: a.nome, feitas: a.etapasFeitas, total: etapas.length, atrasado: a.etapasFeitas < vencidas),
    ];
  }

  // Sobre a empresa ---------------------------------------------------------
  final Map<String, DadosSobre> _sobrePublicado = {};
  final Map<String, DadosSobre> _sobreRascunho = {};
  final Map<String, List<DadosSobre>> _sobreAnteriores = {};
  final Map<String, List<AlteracaoSobre>> _sobreHistorico = {};

  bool get _gestaoSobre => perfil == Perfil.rh || perfil == Perfil.admin;

  /// Página como todos veem: a última publicada (nunca o rascunho).
  DadosSobre sobre() => _sobrePublicado[empresa.id] ?? Exemplos.sobre(empresa);

  /// Rascunho em edição (só RH/Admin). Nulo quando não há.
  DadosSobre? get rascunhoSobre => _gestaoSobre ? _sobreRascunho[empresa.id] : null;

  /// Guarda o rascunho sem avisar a árvore: só quem edita o vê, e a tela de edição guarda o próprio estado.
  void salvarRascunhoSobre(DadosSobre d) {
    if (!_gestaoSobre) return;
    _sobreRascunho[empresa.id] = d;
  }

  void descartarRascunhoSobre() {
    if (!_gestaoSobre) return;
    _sobreRascunho.remove(empresa.id);
    notifyListeners();
  }

  List<AlteracaoSobre> historicoSobre() {
    final base = [
      AlteracaoSobre(em: DateTime(2026, 12, 3, 14, 20), por: 'Marina Couto', resumo: 'Atualizou a missão e adicionou o valor "Time antes do eu"'),
      AlteracaoSobre(em: DateTime(2026, 11, 18, 9, 5), por: 'Paula Ribeiro', resumo: 'Trocou o Código de conduta (versão 03/2026)'),
      AlteracaoSobre(em: DateTime(2026, 10, 2, 16, 40), por: 'Marina Couto', resumo: 'Adicionou o marco 2024 na história'),
    ];
    return List.unmodifiable([...?_sobreHistorico[empresa.id], ...base]);
  }

  AlteracaoSobre get ultimaAlteracaoSobre => historicoSobre().first;

  bool get podeDesfazerSobre => _gestaoSobre && (_sobreAnteriores[empresa.id]?.isNotEmpty ?? false);

  static String _assinaturaSobre(DadosSobre d) => [
        d.desde,
        d.tagline,
        d.missao,
        d.visao,
        for (final v in d.valores) 'v:${v.titulo}|${v.texto}',
        for (final m in d.historia) 'm:${m.ano}|${m.titulo}|${m.texto}',
        for (final x in d.documentos) 'd:${x.nome}|${x.info}',
        for (final c in d.contatos) 'c:${c.rotulo}|${c.valor}',
      ].join('\n');

  /// Há diferença entre [d] e o que está publicado?
  bool sobreMudou(DadosSobre d) => _assinaturaSobre(d) != _assinaturaSobre(sobre());

  static String? _mudancaLista(String sing, String plural, List<String> antes, List<String> depois) {
    final novos = [for (final x in depois) if (!antes.contains(x)) x];
    final fora = [for (final x in antes) if (!depois.contains(x)) x];
    if (fora.isEmpty && novos.isNotEmpty) return 'Adicionou o $sing "${novos.first}"${novos.length > 1 ? ' e mais ${novos.length - 1}' : ''}';
    if (novos.isEmpty && fora.isNotEmpty) return 'Removeu ${Fmt.plural(fora.length, sing, plural)}';
    if (novos.isNotEmpty) return 'Alterou os $plural';
    return 'Ajustou os $plural';
  }

  String _resumoSobre(DadosSobre a, DadosSobre b) {
    String? lista(String sing, String plural, List<String> tA, List<String> tB, List<String> sA, List<String> sB) =>
        sA.join('§') == sB.join('§') ? null : _mudancaLista(sing, plural, tA, tB);

    final partes = <String>[
      if (a.tagline != b.tagline || a.desde != b.desde) 'Atualizou a identidade',
      if (a.missao != b.missao) 'Atualizou a missão',
      if (a.visao != b.visao) 'Atualizou a visão',
      ?lista('valor', 'valores', [for (final v in a.valores) v.titulo], [for (final v in b.valores) v.titulo], [for (final v in a.valores) '${v.titulo}|${v.texto}'], [for (final v in b.valores) '${v.titulo}|${v.texto}']),
      ?lista('marco', 'marcos', [for (final m in a.historia) '${m.ano} ${m.titulo}'], [for (final m in b.historia) '${m.ano} ${m.titulo}'], [for (final m in a.historia) '${m.ano}|${m.titulo}|${m.texto}'], [for (final m in b.historia) '${m.ano}|${m.titulo}|${m.texto}']),
      ?lista('documento', 'documentos', [for (final x in a.documentos) x.nome], [for (final x in b.documentos) x.nome], [for (final x in a.documentos) '${x.nome}|${x.info}'], [for (final x in b.documentos) '${x.nome}|${x.info}']),
      ?lista('contato', 'contatos', [for (final c in a.contatos) c.rotulo], [for (final c in b.contatos) c.rotulo], [for (final c in a.contatos) '${c.rotulo}|${c.valor}'], [for (final c in b.contatos) '${c.rotulo}|${c.valor}']),
    ];
    return partes.join(', ');
  }

  /// Publica a página inteira. Só RH/Admin, só com missão e só se algo mudou. Guarda a versão anterior.
  bool publicarSobre(DadosSobre d) {
    if (!_gestaoSobre || d.missao.trim().isEmpty || !sobreMudou(d)) return false;
    final antes = sobre();
    (_sobreAnteriores[empresa.id] ??= []).add(antes);
    _sobrePublicado[empresa.id] = d;
    _sobreRascunho.remove(empresa.id);
    (_sobreHistorico[empresa.id] ??= []).insert(0, AlteracaoSobre(em: DateTime.now(), por: eu.nome, resumo: _resumoSobre(antes, d)));
    notifyListeners();
    return true;
  }

  /// Volta para a versão anterior à última publicação. O registro do que foi desfeito fica no histórico.
  bool desfazerPublicacaoSobre() {
    if (!podeDesfazerSobre) return false;
    final pilha = _sobreAnteriores[empresa.id]!;
    _sobrePublicado[empresa.id] = pilha.removeLast();
    _sobreRascunho.remove(empresa.id);
    (_sobreHistorico[empresa.id] ??= []).insert(0, AlteracaoSobre(em: DateTime.now(), por: eu.nome, resumo: 'Desfez a última publicação'));
    notifyListeners();
    return true;
  }

  // Galeria -----------------------------------------------------------------
  final Set<String> _seedGaleria = {};
  final List<Album> _albunsNovos = [];
  final Set<String> _albunsRemovidos = {};
  final Map<String, Album> _albunsEditados = {};
  final List<FotoAlbum> _fotosAlbum = [];
  final Map<String, List<Notificacao>> _avisosGaleria = {};
  int _idAlbumSess = 1;
  int _idFotoSess = 1;

  bool get _gestaoGaleria => perfil == Perfil.rh || perfil == Perfil.admin;

  void _garantirSeedGaleria() {
    if (!_seedGaleria.add(empresa.id)) return;
    final base = Exemplos.albuns(empresa);
    Album a(String id) => base.firstWhere((x) => x.id == id);
    final agora = Exemplos.hoje;
    void add(String id, String albumId, FotoExemplo foto, String autorId, String legenda) {
      _fotosAlbum.add(FotoAlbum(
        id: id,
        albumId: albumId,
        foto: FotoExemplo(legenda, foto.icone, foto.corDe, foto.corAte),
        autorId: autorId,
        enviadaEm: agora.subtract(const Duration(hours: 1)),
        legenda: legenda,
        status: StatusFoto.aguardando,
      ));
    }

    final b2 = a('gal-2');
    final b3 = a('gal-3');
    final b4 = a('gal-4');
    add('gf-seed-1', 'gal-2', b2.fotos[0], '${empresa.id}-9', 'Laje do bloco B concretada');
    add('gf-seed-2', 'gal-2', b2.fotos[1], '${empresa.id}-9', 'Vistoria com o engenheiro');
    add('gf-seed-3', 'gal-3', b3.fotos[0], '${empresa.id}-5', 'Primeiro dia da turma nova');
    add('gf-seed-4', 'gal-4', b4.fotos[0], '${empresa.id}-4', 'Treino de resgate em altura');
  }

  List<Album> albuns() {
    _garantirSeedGaleria();
    final out = <Album>[
      for (final a in _albunsNovos)
        if (!_albunsRemovidos.contains(a.id)) a,
      for (final a in Exemplos.albuns(empresa))
        if (!_albunsRemovidos.contains(a.id) && !_albunsNovos.any((n) => n.id == a.id)) _albunsEditados[a.id] ?? a,
    ];
    if (!_gestaoGaleria) {
      return [for (final a in out) if (!a.rascunho && a.publico.inclui(eu)) a];
    }
    return out;
  }

  Album? album(String id) {
    for (final a in albuns()) {
      if (a.id == id) return a;
    }
    return null;
  }

  List<FotoAlbum> get _todasFotos {
    _garantirSeedGaleria();
    return _fotosAlbum;
  }

  List<FotoAlbum> fotosAguardando({String? albumId}) => [
        for (final f in _todasFotos)
          if (f.status == StatusFoto.aguardando && (albumId == null || f.albumId == albumId)) f,
      ];

  List<FotoAlbum> fotosDoAlbum(String albumId, {bool soAprovadas = true}) => [
        for (final f in _todasFotos)
          if (f.albumId == albumId && (!soAprovadas || f.status == StatusFoto.aprovada)) f,
      ];

  List<FotoAlbum> minhasFotos() => [for (final f in _todasFotos) if (f.autorId == eu.id) f];

  int aguardandoNoAlbum(String albumId) => fotosAguardando(albumId: albumId).length;

  /// Fotos visíveis no álbum: base de exemplo + aprovadas desta sessão.
  List<FotoExemplo> fotosVisiveis(Album a) {
    final extras = [
      for (final f in fotosDoAlbum(a.id))
        if (!_fotoJaNaBase(a, f)) f.foto,
    ];
    return [...a.fotos, ...extras];
  }

  bool _fotoJaNaBase(Album a, FotoAlbum f) => a.fotos.any((x) => identical(x, f.foto) || x.legenda == f.foto.legenda);

  FotoAlbum? fotoAlbum(String id) {
    for (final f in _todasFotos) {
      if (f.id == id) return f;
    }
    return null;
  }

  List<Notificacao> avisosDe(String pessoaId) => List.unmodifiable(_avisosGaleria[pessoaId] ?? const []);

  void _avisar(String pessoaId, String titulo, String caminho) {
    (_avisosGaleria[pessoaId] ??= []).insert(
      0,
      Notificacao(titulo: titulo, quando: 'agora', produto: Produto.intranet, caminho: caminho),
    );
  }

  void enviarFotos({
    required String albumId,
    required List<FotoExemplo> fotos,
    String legenda = '',
    List<String> marcadosIds = const [],
  }) {
    final status = _gestaoGaleria ? StatusFoto.aprovada : StatusFoto.aguardando;
    final agora = DateTime.now();
    for (final foto in fotos) {
      _fotosAlbum.add(FotoAlbum(
        id: 'gf-sess-${_idFotoSess++}',
        albumId: albumId,
        foto: FotoExemplo(legenda.isEmpty ? foto.legenda : legenda, foto.icone, foto.corDe, foto.corAte),
        autorId: eu.id,
        enviadaEm: agora,
        legenda: legenda,
        marcadosIds: marcadosIds,
        status: status,
      ));
    }
    notifyListeners();
  }

  void aprovarFoto(String id) {
    final i = _fotosAlbum.indexWhere((f) => f.id == id);
    if (i < 0 || !_gestaoGaleria) return;
    final f = _fotosAlbum[i];
    _fotosAlbum[i] = f.copiaCom(status: StatusFoto.aprovada, limparMotivo: true);
    _avisar(f.autorId, 'Sua foto foi aprovada na Galeria', '/galeria/${f.albumId}');
    notifyListeners();
  }

  void aprovarTodas() {
    if (!_gestaoGaleria) return;
    for (final f in [...fotosAguardando()]) {
      aprovarFoto(f.id);
    }
  }

  void recusarFoto(String id, String motivo) {
    final i = _fotosAlbum.indexWhere((f) => f.id == id);
    if (i < 0 || !_gestaoGaleria || motivo.trim().isEmpty) return;
    final f = _fotosAlbum[i];
    _fotosAlbum[i] = f.copiaCom(status: StatusFoto.recusada, motivoRecusa: motivo.trim());
    _avisar(f.autorId, 'Sua foto foi recusada: ${motivo.trim()}', '/galeria/aprovar');
    notifyListeners();
  }

  Album criarAlbum({
    required String titulo,
    required String categoria,
    String? eventoId,
    Publico publico = const Publico.todos(),
    bool aceitarFotos = true,
    bool permitirBaixar = true,
    bool postarMural = false,
    int capaIdx = 0,
    List<FotoExemplo> fotos = const [],
    bool rascunho = false,
  }) {
    if (!_gestaoGaleria) {
      throw StateError('Só RH e Admin criam álbum');
    }
    final agora = Exemplos.hoje;
    final a = Album(
      id: 'gal-sess-${_idAlbumSess++}',
      titulo: titulo.trim(),
      categoria: categoria,
      quando: '${Fmt.mesCurto(agora.month)}. de ${agora.year}',
      autorId: eu.id,
      fotos: fotos,
      eventoId: eventoId,
      publico: publico,
      aceitarFotos: aceitarFotos,
      permitirBaixar: permitirBaixar,
      postarMural: postarMural,
      capaIdx: capaIdx,
      rascunho: rascunho || fotos.isEmpty,
    );
    _albunsNovos.insert(0, a);
    if (fotos.isNotEmpty) {
      for (final foto in fotos) {
        _fotosAlbum.add(FotoAlbum(
          id: 'gf-sess-${_idFotoSess++}',
          albumId: a.id,
          foto: foto,
          autorId: eu.id,
          enviadaEm: DateTime.now(),
          legenda: foto.legenda,
          status: StatusFoto.aprovada,
        ));
      }
    }
    notifyListeners();
    return a;
  }

  void apagarFoto(String id) {
    final i = _fotosAlbum.indexWhere((f) => f.id == id);
    if (i < 0) return;
    final f = _fotosAlbum[i];
    if (!_gestaoGaleria && f.autorId != eu.id) return;
    _fotosAlbum.removeAt(i);
    notifyListeners();
  }

  void marcarPessoas(String fotoId, List<String> marcadosIds) {
    final i = _fotosAlbum.indexWhere((f) => f.id == fotoId);
    if (i < 0) return;
    _fotosAlbum[i] = _fotosAlbum[i].copiaCom(marcadosIds: List.of(marcadosIds));
    notifyListeners();
  }

  void excluirAlbum(String id) {
    if (!_gestaoGaleria) return;
    _albunsRemovidos.add(id);
    _albunsNovos.removeWhere((a) => a.id == id);
    _albunsEditados.remove(id);
    _fotosAlbum.removeWhere((f) => f.albumId == id);
    notifyListeners();
  }

  int pendentesDe(Modulo m) {
    if (m == Modulo.galeria && _gestaoGaleria) return fotosAguardando().length;
    if (m == Modulo.tarefas) {
      return todasTarefas().where((t) => !t.feita && (t.responsavelId == eu.id || (t.doIntegrante && t.pessoaId == eu.id))).length;
    }
    return 0;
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
