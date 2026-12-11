import 'package:flutter/material.dart';

import '../core/acesso/modulo.dart';
import '../core/design_system/componentes/lf_marcadores.dart';
import '../core/design_system/lf_tokens.dart';
import 'ponto/enums_ponto.dart';

enum SituacaoPonto {
  presente('Presente', LfTom.ok),
  naoIniciou('Não iniciou', LfTom.aviso),
  folga('Folga', LfTom.neutro),
  ferias('Férias', LfTom.info),
  licenca('Licença', LfTom.info),
  ausente('Ausente', LfTom.erro);

  const SituacaoPonto(this.rotulo, this.tom);
  final String rotulo;
  final LfTom tom;
}

enum Humor {
  muitoRuim('Muito ruim', Icons.sentiment_very_dissatisfied_outlined, 1),
  ruim('Ruim', Icons.sentiment_dissatisfied_outlined, 2),
  neutro('Neutro', Icons.sentiment_neutral_outlined, 3),
  bom('Bom', Icons.sentiment_satisfied_outlined, 4),
  otimo('Ótimo', Icons.sentiment_very_satisfied_outlined, 5);

  const Humor(this.rotulo, this.icone, this.nota);
  final String rotulo;
  final IconData icone;
  final int nota;
}

class Pessoa {
  const Pessoa({
    required this.id,
    required this.nome,
    required this.cargo,
    required this.departamento,
    required this.unidade,
    required this.turno,
    required this.email,
    required this.ramal,
    required this.matricula,
    required this.ingresso,
    required this.nascimento,
    required this.situacao,
    required this.perfil,
    this.gestorId,
    this.cpf,
    this.telefone,
    this.login,
    this.salario,
    this.controlePonto = true,
    this.alertaForaDoRaio = true,
    this.departamentoId,
    this.cargoId,
    this.localId,
    this.escalaId,
    this.dataInicio,
    this.dataDesligamento,
    this.motivoDesligamentoId,
    this.matriculaExterna,
    this.modalidade,
    this.regime = Regime.clt,
    this.dadosComplementares,
    this.canais = const {},
    this.campos = const {},
    this.cadastro = SituacaoCadastro.ativo,
  });

  final String id;
  final String nome;
  final String cargo;
  final String departamento;
  final String unidade;
  final String turno;
  final String email;
  final String ramal;
  final String matricula;
  final DateTime ingresso;
  final DateTime nascimento;
  final SituacaoPonto situacao;
  final Perfil perfil;
  final String? gestorId;
  final String? cpf;
  final String? telefone;
  final String? login;
  final double? salario;
  final bool controlePonto;
  final bool alertaForaDoRaio;
  final String? departamentoId;
  final String? cargoId;
  final String? localId;
  final String? escalaId;
  final DateTime? dataInicio;
  final DateTime? dataDesligamento;
  final String? motivoDesligamentoId;
  final String? matriculaExterna;
  final Modalidade? modalidade;
  final Regime regime;
  final String? dadosComplementares;
  final Set<CanalPonto> canais;
  final Map<String, String> campos;
  final SituacaoCadastro cadastro;

  String get primeiroNome => nome.split(' ').first;

  bool get ativo => cadastro == SituacaoCadastro.ativo;

  Pessoa copiaCom({
    String? id,
    String? nome,
    String? cargo,
    String? departamento,
    String? unidade,
    String? turno,
    String? email,
    String? ramal,
    String? matricula,
    DateTime? ingresso,
    DateTime? nascimento,
    SituacaoPonto? situacao,
    Perfil? perfil,
    String? gestorId,
    String? cpf,
    String? telefone,
    String? login,
    double? salario,
    bool? controlePonto,
    bool? alertaForaDoRaio,
    String? departamentoId,
    String? cargoId,
    String? localId,
    String? escalaId,
    DateTime? dataInicio,
    DateTime? dataDesligamento,
    String? motivoDesligamentoId,
    String? matriculaExterna,
    Modalidade? modalidade,
    Regime? regime,
    String? dadosComplementares,
    Set<CanalPonto>? canais,
    Map<String, String>? campos,
    SituacaoCadastro? cadastro,
  }) =>
      Pessoa(
        id: id ?? this.id,
        nome: nome ?? this.nome,
        cargo: cargo ?? this.cargo,
        departamento: departamento ?? this.departamento,
        unidade: unidade ?? this.unidade,
        turno: turno ?? this.turno,
        email: email ?? this.email,
        ramal: ramal ?? this.ramal,
        matricula: matricula ?? this.matricula,
        ingresso: ingresso ?? this.ingresso,
        nascimento: nascimento ?? this.nascimento,
        situacao: situacao ?? this.situacao,
        perfil: perfil ?? this.perfil,
        gestorId: gestorId ?? this.gestorId,
        cpf: cpf ?? this.cpf,
        telefone: telefone ?? this.telefone,
        login: login ?? this.login,
        salario: salario ?? this.salario,
        controlePonto: controlePonto ?? this.controlePonto,
        alertaForaDoRaio: alertaForaDoRaio ?? this.alertaForaDoRaio,
        departamentoId: departamentoId ?? this.departamentoId,
        cargoId: cargoId ?? this.cargoId,
        localId: localId ?? this.localId,
        escalaId: escalaId ?? this.escalaId,
        dataInicio: dataInicio ?? this.dataInicio,
        dataDesligamento: dataDesligamento ?? this.dataDesligamento,
        motivoDesligamentoId: motivoDesligamentoId ?? this.motivoDesligamentoId,
        matriculaExterna: matriculaExterna ?? this.matriculaExterna,
        modalidade: modalidade ?? this.modalidade,
        regime: regime ?? this.regime,
        dadosComplementares: dadosComplementares ?? this.dadosComplementares,
        canais: canais ?? this.canais,
        campos: campos ?? this.campos,
        cadastro: cadastro ?? this.cadastro,
      );
}

enum CategoriaComunicado {
  aviso('Aviso'),
  noticia('Notícia'),
  rh('RH'),
  ponto('Ponto'),
  evento('Evento');

  const CategoriaComunicado(this.rotulo);
  final String rotulo;
}

enum TipoPublico {
  todos('Toda a empresa'),
  unidade('Unidade'),
  departamento('Departamento'),
  turno('Turno');

  const TipoPublico(this.rotulo);
  final String rotulo;
}

class Publico {
  const Publico(this.tipo, [this.valor]);
  const Publico.todos() : tipo = TipoPublico.todos, valor = null;

  final TipoPublico tipo;
  final String? valor;

  String get rotulo => tipo == TipoPublico.todos ? tipo.rotulo : '${tipo.rotulo}: $valor';

  bool inclui(Pessoa p) => switch (tipo) {
        TipoPublico.todos => true,
        TipoPublico.unidade => p.unidade == valor,
        TipoPublico.departamento => p.departamento == valor,
        TipoPublico.turno => p.turno == valor,
      };
}

class Comunicado {
  const Comunicado({
    required this.id,
    required this.titulo,
    required this.resumo,
    required this.conteudo,
    required this.categoria,
    required this.autorId,
    required this.publicadoEm,
    this.publico = const Publico.todos(),
    this.fixado = false,
    this.exigeConfirmacao = false,
    this.confirmaramIds = const {},
    this.editado = false,
  });

  final String id;
  final String titulo;
  final String resumo;
  final String conteudo;
  final CategoriaComunicado categoria;
  final String autorId;
  final DateTime publicadoEm;
  final Publico publico;
  final bool fixado;
  final bool exigeConfirmacao;

  /// Quem já confirmou a leitura (dados de exemplo).
  final Set<String> confirmaramIds;

  /// V9: aparece "editado" quando muda depois de publicado.
  final bool editado;

  Comunicado copiaCom({String? titulo, String? resumo, String? conteudo, bool? fixado, bool? editado}) => Comunicado(
        id: id,
        titulo: titulo ?? this.titulo,
        resumo: resumo ?? this.resumo,
        conteudo: conteudo ?? this.conteudo,
        categoria: categoria,
        autorId: autorId,
        publicadoEm: publicadoEm,
        publico: publico,
        fixado: fixado ?? this.fixado,
        exigeConfirmacao: exigeConfirmacao,
        confirmaramIds: confirmaramIds,
        editado: editado ?? this.editado,
      );
}

class Notificacao {
  const Notificacao({required this.titulo, required this.quando, required this.produto, required this.caminho, this.lida = false});

  final String titulo;
  final String quando;
  final Produto produto;
  final String caminho;
  final bool lida;
}

/// Jornada de hoje de uma pessoa (dado do Ponto).
class JornadaHoje {
  const JornadaHoje({required this.escala, required this.marcacoes, required this.proxima, required this.horasFeitas, required this.horasPrevistas});

  final String escala;
  final List<String> marcacoes;
  final String? proxima;
  final String horasFeitas;
  final String horasPrevistas;
}

class Pendencia {
  const Pendencia({required this.titulo, required this.detalhe, required this.modulo, required this.tom});

  final String titulo;
  final String detalhe;
  final Modulo modulo;
  final LfTom tom;
}

class Oportunidade {
  const Oportunidade({required this.cargo, required this.departamento, required this.unidade, required this.encerraEm});

  final String cargo;
  final String departamento;
  final String unidade;
  final String encerraEm;
}

enum TipoPost { comunicado, reconhecimento, boasVindas, aniversario, fotos, enquete, texto }

/// Foto ilustrativa do mural (degradê + ícone, sem arquivo real).
class FotoExemplo {
  const FotoExemplo(this.legenda, this.icone, this.corDe, this.corAte);
  final String legenda;
  final IconData icone;
  final Color corDe;
  final Color corAte;
}

class AtalhoSistema {
  const AtalhoSistema({required this.nome, required this.descricao, required this.icone, required this.cor});
  final String nome;
  final String descricao;
  final IconData icone;
  final Color cor;
}

class FraseProntaGrupo {
  const FraseProntaGrupo(this.titulo, this.icone, this.frases);
  final String titulo;
  final IconData icone;
  final List<String> frases;
}

class ValorEmpresa {
  const ValorEmpresa({required this.icone, required this.titulo, required this.texto});
  final IconData icone;
  final String titulo;
  final String texto;
}

class MarcoHistoria {
  const MarcoHistoria({required this.ano, required this.titulo, required this.texto});
  final String ano;
  final String titulo;
  final String texto;
}

class DocumentoEmpresa {
  const DocumentoEmpresa({required this.nome, required this.info});
  final String nome;
  final String info;
}

class ContatoUtil {
  const ContatoUtil({required this.icone, required this.rotulo, required this.valor, required this.copiar});
  final IconData icone;
  final String rotulo;
  final String valor;
  final String copiar;
}

class DadosSobre {
  const DadosSobre({
    required this.desde,
    required this.tagline,
    required this.missao,
    required this.visao,
    required this.valores,
    required this.historia,
    required this.documentos,
    required this.contatos,
  });
  final String desde;
  final String tagline;
  final String missao;
  final String visao;
  final List<ValorEmpresa> valores;
  final List<MarcoHistoria> historia;
  final List<DocumentoEmpresa> documentos;
  final List<ContatoUtil> contatos;

  DadosSobre copiaCom({
    String? desde,
    String? tagline,
    String? missao,
    String? visao,
    List<ValorEmpresa>? valores,
    List<MarcoHistoria>? historia,
    List<DocumentoEmpresa>? documentos,
    List<ContatoUtil>? contatos,
  }) =>
      DadosSobre(
        desde: desde ?? this.desde,
        tagline: tagline ?? this.tagline,
        missao: missao ?? this.missao,
        visao: visao ?? this.visao,
        valores: valores ?? this.valores,
        historia: historia ?? this.historia,
        documentos: documentos ?? this.documentos,
        contatos: contatos ?? this.contatos,
      );
}

/// Uma publicação da página Sobre: quando, quem e o que mudou.
class AlteracaoSobre {
  const AlteracaoSobre({required this.em, required this.por, required this.resumo});
  final DateTime em;
  final String por;
  final String resumo;
}

enum TipoConteudoBiblioteca { video, documento, quiz }

class ConteudoBiblioteca {
  const ConteudoBiblioteca({
    required this.id,
    required this.titulo,
    required this.categoria,
    required this.tipo,
    required this.info,
    required this.cor,
    required this.icone,
    this.progresso = 0,
    this.etapaTrilha,
    this.descricao = '',
    this.publico = 'Toda a empresa',
    this.link,
    this.arquivo,
    this.obrigatorio = false,
    this.prazoDias,
  });
  final String id;
  final String titulo;
  final String categoria;
  final TipoConteudoBiblioteca tipo;
  final String info;
  final Color cor;
  final IconData icone;
  final double progresso;
  final int? etapaTrilha;
  final String descricao;

  /// "Toda a empresa", "Só quem está em integração" ou "Gestores".
  final String publico;
  final String? link;
  final String? arquivo;
  final bool obrigatorio;

  /// Dias após a entrada, quando obrigatório.
  final int? prazoDias;

  ConteudoBiblioteca copiaCom({String? info, double? progresso, int? etapaTrilha}) => ConteudoBiblioteca(
        id: id,
        titulo: titulo,
        categoria: categoria,
        tipo: tipo,
        info: info ?? this.info,
        cor: cor,
        icone: icone,
        progresso: progresso ?? this.progresso,
        etapaTrilha: etapaTrilha ?? this.etapaTrilha,
        descricao: descricao,
        publico: publico,
        link: link,
        arquivo: arquivo,
        obrigatorio: obrigatorio,
        prazoDias: prazoDias,
      );
}

class AndamentoTrilha {
  const AndamentoTrilha({required this.nome, required this.etapasFeitas});
  final String nome;
  final int etapasFeitas;
}

/// Uma etapa da trilha de integração: qual conteúdo, se é obrigatória e o prazo (dias após a entrada).
class EtapaTrilha {
  const EtapaTrilha({required this.conteudoId, this.obrigatoria = true, this.prazoDias = 7});

  final String conteudoId;
  final bool obrigatoria;
  final int prazoDias;

  EtapaTrilha copiaCom({bool? obrigatoria, int? prazoDias}) =>
      EtapaTrilha(conteudoId: conteudoId, obrigatoria: obrigatoria ?? this.obrigatoria, prazoDias: prazoDias ?? this.prazoDias);
}

class PerguntaQuiz {
  PerguntaQuiz({this.texto = '', List<String>? alternativas, this.certa, this.explicacao = ''}) : alternativas = alternativas ?? ['', ''];

  String texto;
  final List<String> alternativas;

  /// Índice da alternativa certa; nulo = ainda não marcada.
  int? certa;
  String explicacao;

  /// Texto preenchido, de 2 a 5 alternativas preenchidas e uma certa marcada.
  bool get valida =>
      texto.trim().isNotEmpty &&
      alternativas.length >= 2 &&
      alternativas.length <= 5 &&
      alternativas.every((a) => a.trim().isNotEmpty) &&
      certa != null &&
      certa! >= 0 &&
      certa! < alternativas.length;

  PerguntaQuiz copia() => PerguntaQuiz(texto: texto, alternativas: [...alternativas], certa: certa, explicacao: explicacao);
}

class ConfigQuiz {
  ConfigQuiz({required this.perguntas, this.notaMinima = 70, this.tentativas = 3});

  final List<PerguntaQuiz> perguntas;
  int notaMinima;

  /// Nulo = ilimitadas.
  int? tentativas;

  bool get valido => perguntas.isNotEmpty && perguntas.every((p) => p.valida);

  ConfigQuiz copia() => ConfigQuiz(perguntas: [for (final p in perguntas) p.copia()], notaMinima: notaMinima, tentativas: tentativas);
}

class ResultadoQuiz {
  const ResultadoQuiz({
    required this.conteudoId,
    required this.respostas,
    required this.acertos,
    required this.total,
    required this.notaMinima,
    required this.tentativa,
    required this.em,
  });

  final String conteudoId;
  final List<int?> respostas;
  final int acertos;
  final int total;
  final int notaMinima;
  final int tentativa;
  final DateTime em;

  int get pct => total == 0 ? 0 : (acertos * 100 / total).round();
  bool get passou => pct >= notaMinima;
}

enum Reacao { curtir, aplaudir }

/// Post do mural (intranet v3).
class Publicacao {
  const Publicacao({
    required this.id,
    required this.tipo,
    required this.autorId,
    required this.quando,
    this.comunicado,
    this.texto,
    this.alvoIds = const [],
    this.valor,
    required this.curtidas,
    required this.aplausos,
    required this.comentarios,
    this.fotos = const [],
    this.pergunta,
    this.opcoes = const [],
    this.encerraEm,
    this.publico = const Publico.todos(),
    this.editado = false,
  });

  final String id;
  final TipoPost tipo;
  final String autorId;
  final DateTime quando;
  final Comunicado? comunicado;
  final String? texto;
  final List<String> alvoIds;
  final String? valor;
  final int curtidas;
  final int aplausos;
  final int comentarios;
  final List<FotoExemplo> fotos;
  final String? pergunta;
  final List<(String, int)> opcoes;
  final String? encerraEm;

  /// V9: quem vê o post (toda a empresa ou a equipe de quem postou).
  final Publico publico;

  /// V9: o autor mudou o texto depois de postar.
  final bool editado;

  Publicacao copiaCom({String? texto, Publico? publico, bool? editado}) => Publicacao(
        id: id,
        tipo: tipo,
        autorId: autorId,
        quando: quando,
        comunicado: comunicado,
        texto: texto ?? this.texto,
        alvoIds: alvoIds,
        valor: valor,
        curtidas: curtidas,
        aplausos: aplausos,
        comentarios: comentarios,
        fotos: fotos,
        pergunta: pergunta,
        opcoes: opcoes,
        encerraEm: encerraEm,
        publico: publico ?? this.publico,
        editado: editado ?? this.editado,
      );
}

/// V9: comentário (ou resposta, quando [respostaDe] aponta outro comentário) de um post do mural.
class Comentario {
  const Comentario({required this.id, required this.postId, required this.autorId, required this.texto, required this.quando, this.respostaDe});
  final String id;
  final String postId;
  final String autorId;
  final String texto;
  final DateTime quando;
  final String? respostaDe;
}

enum EstadoDenuncia {
  aberta('Aguardando'),
  mantida('Mantida'),
  removida('Removida');

  const EstadoDenuncia(this.rotulo);
  final String rotulo;
}

/// V9: denúncia de um post do mural; só RH e Admin veem a fila.
class Denuncia {
  const Denuncia({
    required this.id,
    required this.postId,
    required this.motivo,
    required this.quando,
    this.explicacao = '',
    this.quantas = 1,
    this.estado = EstadoDenuncia.aberta,
    this.motivoRemocao,
  });
  final String id;
  final String postId;
  final String motivo;
  final DateTime quando;
  final String explicacao;
  final int quantas;
  final EstadoDenuncia estado;
  final String? motivoRemocao;

  Denuncia copiaCom({EstadoDenuncia? estado, String? motivoRemocao, int? quantas}) => Denuncia(
        id: id,
        postId: postId,
        motivo: motivo,
        quando: quando,
        explicacao: explicacao,
        quantas: quantas ?? this.quantas,
        estado: estado ?? this.estado,
        motivoRemocao: motivoRemocao ?? this.motivoRemocao,
      );
}

/// Motivos de denúncia oferecidos no modal.
const motivosDenuncia = ['Conteúdo ofensivo', 'Informação falsa', 'Assunto pessoal', 'Outro'];

enum StatusConvite { convidado, vai, naoVai, talvez }

class Convite {
  const Convite({
    required this.eventoId,
    required this.pessoaId,
    this.status = StatusConvite.convidado,
  });

  final String eventoId;
  final String pessoaId;
  final StatusConvite status;

  Convite copiaCom({StatusConvite? status}) =>
      Convite(eventoId: eventoId, pessoaId: pessoaId, status: status ?? this.status);
}

class Evento {
  const Evento({
    required this.id,
    required this.titulo,
    required this.data,
    required this.hora,
    required this.local,
    required this.vao,
    required this.cor,
    this.inicio = 9,
    this.fim = 10,
    this.organizadorId,
    this.publico = const Publico.todos(),
    this.salaIdx,
    this.lembrete = 'Sem lembrete',
    this.pedeConfirmacao = false,
    this.descricao = '',
    this.cancelado = false,
    this.diaInteiro = false,
    this.criarAlbumDepois = false,
  });

  final String id;
  final String titulo;
  final DateTime data;
  final String hora;
  final String local;
  final int vao;
  final Color cor;
  final double inicio;
  final double fim;
  final String? organizadorId;
  final Publico publico;
  final int? salaIdx;
  final String lembrete;
  final bool pedeConfirmacao;
  final String descricao;
  final bool cancelado;
  final bool diaInteiro;
  final bool criarAlbumDepois;

  Evento copiaCom({
    String? titulo,
    DateTime? data,
    String? hora,
    String? local,
    int? vao,
    Color? cor,
    double? inicio,
    double? fim,
    String? organizadorId,
    Publico? publico,
    int? salaIdx,
    String? lembrete,
    bool? pedeConfirmacao,
    String? descricao,
    bool? cancelado,
    bool? diaInteiro,
    bool limparSala = false,
  }) =>
      Evento(
        id: id,
        titulo: titulo ?? this.titulo,
        data: data ?? this.data,
        hora: hora ?? this.hora,
        local: local ?? this.local,
        vao: vao ?? this.vao,
        cor: cor ?? this.cor,
        inicio: inicio ?? this.inicio,
        fim: fim ?? this.fim,
        organizadorId: organizadorId ?? this.organizadorId,
        publico: publico ?? this.publico,
        salaIdx: limparSala ? null : (salaIdx ?? this.salaIdx),
        lembrete: lembrete ?? this.lembrete,
        pedeConfirmacao: pedeConfirmacao ?? this.pedeConfirmacao,
        descricao: descricao ?? this.descricao,
        cancelado: cancelado ?? this.cancelado,
        diaInteiro: diaInteiro ?? this.diaInteiro,
        criarAlbumDepois: criarAlbumDepois,
      );
}

enum StatusFoto { aprovada, aguardando, recusada }

/// Foto enviada a um álbum (com autor, legenda, marcados e status de aprovação).
class FotoAlbum {
  const FotoAlbum({
    required this.id,
    required this.albumId,
    required this.foto,
    required this.autorId,
    required this.enviadaEm,
    this.legenda = '',
    this.marcadosIds = const [],
    this.status = StatusFoto.aguardando,
    this.motivoRecusa,
  });

  final String id;
  final String albumId;
  final FotoExemplo foto;
  final String autorId;
  final DateTime enviadaEm;
  final String legenda;
  final List<String> marcadosIds;
  final StatusFoto status;
  final String? motivoRecusa;

  FotoAlbum copiaCom({
    List<String>? marcadosIds,
    StatusFoto? status,
    String? motivoRecusa,
    String? legenda,
    bool limparMotivo = false,
  }) =>
      FotoAlbum(
        id: id,
        albumId: albumId,
        foto: foto,
        autorId: autorId,
        enviadaEm: enviadaEm,
        legenda: legenda ?? this.legenda,
        marcadosIds: marcadosIds ?? this.marcadosIds,
        status: status ?? this.status,
        motivoRecusa: limparMotivo ? null : (motivoRecusa ?? this.motivoRecusa),
      );
}

class Album {
  const Album({
    required this.id,
    required this.titulo,
    required this.categoria,
    required this.quando,
    required this.autorId,
    required this.fotos,
    this.eventoId,
    this.publico = const Publico.todos(),
    this.aceitarFotos = true,
    this.permitirBaixar = true,
    this.postarMural = false,
    this.capaIdx = 0,
    this.rascunho = false,
  });

  final String id;
  final String titulo;
  final String categoria;
  final String quando;
  final String? eventoId;
  final String autorId;
  final List<FotoExemplo> fotos;
  final Publico publico;
  final bool aceitarFotos;
  final bool permitirBaixar;
  final bool postarMural;
  final int capaIdx;
  final bool rascunho;
}

class Sala {
  const Sala({
    required this.nome,
    required this.capacidade,
    required this.recursos,
    this.quemPodeReservar = 'Todos',
    this.limiteHoras = 2,
    this.ativa = true,
  });
  final String nome;
  final int capacidade;
  final String recursos;
  final String quemPodeReservar;
  final int limiteHoras;
  final bool ativa;

  Sala copiaCom({
    String? nome,
    int? capacidade,
    String? recursos,
    String? quemPodeReservar,
    int? limiteHoras,
    bool? ativa,
  }) =>
      Sala(
        nome: nome ?? this.nome,
        capacidade: capacidade ?? this.capacidade,
        recursos: recursos ?? this.recursos,
        quemPodeReservar: quemPodeReservar ?? this.quemPodeReservar,
        limiteHoras: limiteHoras ?? this.limiteHoras,
        ativa: ativa ?? this.ativa,
      );
}

class Reserva {
  const Reserva({
    required this.id,
    required this.salaIdx,
    required this.dia,
    required this.inicio,
    required this.fim,
    required this.assunto,
    required this.autorId,
  });

  final String id;
  final int salaIdx;
  final DateTime dia;
  final double inicio;
  final double fim;
  final String assunto;
  final String autorId;
}

enum StatusTarefa { aFazer, fazendo, feito }

class Tarefa {
  const Tarefa({
    required this.id,
    required this.fase,
    required this.titulo,
    required this.prazo,
    required this.status,
    required this.atrasada,
    this.responsavelId,
    this.pessoaId,
    this.prazoDia,
    this.resp,
    this.obrigatoria = true,
    this.observacao,
    this.concluidaEm,
    this.concluidaPor,
    this.comentario,
  });

  final String id;
  final String fase;
  final String titulo;
  final String? responsavelId;
  final String prazo;
  final StatusTarefa status;
  final bool atrasada;

  /// Quem está em integração (dono do checklist).
  final String? pessoaId;

  /// Data limite (só dia). Atrasada = prazo passou e status diferente de feito.
  final DateTime? prazoDia;
  final RespTarefa? resp;
  final bool obrigatoria;
  final String? observacao;
  final DateTime? concluidaEm;
  final String? concluidaPor;
  final String? comentario;

  bool get doIntegrante => responsavelId == null;
  bool get feita => status == StatusTarefa.feito;

  Tarefa copiaCom({
    StatusTarefa? status,
    bool? atrasada,
    DateTime? concluidaEm,
    String? concluidaPor,
    String? comentario,
    bool limparConclusao = false,
  }) =>
      Tarefa(
        id: id,
        fase: fase,
        titulo: titulo,
        prazo: prazo,
        status: status ?? this.status,
        atrasada: atrasada ?? this.atrasada,
        responsavelId: responsavelId,
        pessoaId: pessoaId,
        prazoDia: prazoDia,
        resp: resp,
        obrigatoria: obrigatoria,
        observacao: observacao,
        concluidaEm: limparConclusao ? null : (concluidaEm ?? this.concluidaEm),
        concluidaPor: limparConclusao ? null : (concluidaPor ?? this.concluidaPor),
        comentario: limparConclusao ? null : (comentario ?? this.comentario),
      );
}

/// Quem faz a tarefa no modelo de checklist.
enum RespTarefa {
  rh('RH'),
  gestor('Gestor da pessoa'),
  ti('TI'),
  propria('A própria pessoa'),
  escolhida('Outra pessoa');

  const RespTarefa(this.rotulo);
  final String rotulo;
}

class TarefaModelo {
  TarefaModelo({required this.id, required this.titulo, required this.resp, required this.prazoDias, this.obrigatoria = true});

  final String id;
  String titulo;
  RespTarefa resp;

  /// Dias a partir da entrada (negativo = antes).
  int prazoDias;
  bool obrigatoria;

  TarefaModelo copia() => TarefaModelo(id: id, titulo: titulo, resp: resp, prazoDias: prazoDias, obrigatoria: obrigatoria);
}

class FaseModelo {
  FaseModelo(this.nome, this.tarefas);

  String nome;
  final List<TarefaModelo> tarefas;

  FaseModelo copia() => FaseModelo(nome, [for (final t in tarefas) t.copia()]);
}

/// Modelo de checklist de integração da empresa. Mudar o modelo não altera checklists já gerados.
class ModeloChecklist {
  ModeloChecklist(this.fases);

  final List<FaseModelo> fases;

  int get total => fases.fold(0, (n, f) => n + f.tarefas.length);

  ModeloChecklist copia() => ModeloChecklist([for (final f in fases) f.copia()]);

  static ModeloChecklist padrao() => ModeloChecklist([
        FaseModelo('Antes do 1º dia', [
          TarefaModelo(id: 'm1', titulo: 'Enviar contrato e documentos para assinatura', resp: RespTarefa.rh, prazoDias: -3),
          TarefaModelo(id: 'm2', titulo: 'Criar e-mail e acesso ao Lifera', resp: RespTarefa.ti, prazoDias: -2),
          TarefaModelo(id: 'm3', titulo: 'Separar EPI e uniforme', resp: RespTarefa.gestor, prazoDias: -1),
        ]),
        FaseModelo('1º dia', [
          TarefaModelo(id: 'm4', titulo: 'Boas-vindas com a equipe', resp: RespTarefa.gestor, prazoDias: 0),
          TarefaModelo(id: 'm5', titulo: 'Cadastrar a digital no relógio de ponto', resp: RespTarefa.rh, prazoDias: 0),
          TarefaModelo(id: 'm6', titulo: 'Assistir "Boas-vindas da diretoria" na Biblioteca', resp: RespTarefa.propria, prazoDias: 0),
        ]),
        FaseModelo('1ª semana', [
          TarefaModelo(id: 'm7', titulo: 'Treinamento de segurança (NR-35)', resp: RespTarefa.gestor, prazoDias: 4),
          TarefaModelo(id: 'm8', titulo: 'Completar a trilha de integração', resp: RespTarefa.propria, prazoDias: 5),
          TarefaModelo(id: 'm9', titulo: 'Conhecer as unidades e os canteiros', resp: RespTarefa.gestor, prazoDias: 5, obrigatoria: false),
        ]),
        FaseModelo('1º mês', [
          TarefaModelo(id: 'm10', titulo: 'Conversa de 30 dias com a gestora', resp: RespTarefa.gestor, prazoDias: 30),
          TarefaModelo(id: 'm11', titulo: 'Responder a pesquisa de integração', resp: RespTarefa.propria, prazoDias: 30),
        ]),
      ]);
}

/// Pessoa nova cadastrada nesta sessão que ganhou checklist de integração.
class IntegracaoNova {
  const IntegracaoNova({required this.id, required this.nome, required this.cargo, required this.entrada, this.gestorId});

  final String id;
  final String nome;
  final String cargo;
  final DateTime entrada;
  final String? gestorId;
}

// Publicações programadas (Intranet V2) -------------------------------------

enum TipoPublicacao {
  noticia('Notícia', Icons.newspaper_outlined, LfCores.primariaForte),
  aviso('Aviso', Icons.campaign_outlined, LfCores.avisoTexto),
  aniversario('Aniversário', Icons.cake_outlined, LfCores.secundariaTexto),
  reconhecimento('Reconhecimento', Icons.workspace_premium_outlined, LfCores.moldura2),
  evento('Evento', Icons.celebration_outlined, LfCores.erroTexto),
  fotos('Fotos', Icons.photo_library_outlined, LfCores.primaria);

  const TipoPublicacao(this.rotulo, this.icone, this.cor);
  final String rotulo;
  final IconData icone;
  final Color cor;
}

enum StatusPublicacao {
  rascunho('Rascunho'),
  programada('Programada'),
  publicada('Publicada'),
  arquivada('Arquivada');

  const StatusPublicacao(this.rotulo);
  final String rotulo;
}

enum Repeticao {
  nunca('Não repete'),
  semanal('Toda semana'),
  mensal('Todo mês'),
  anual('Todo ano');

  const Repeticao(this.rotulo);
  final String rotulo;
}

/// Publicação feita em Publicações (V2): pode ser rascunho, programada ou publicada.
/// Fica separada de [Publicacao] (post do feed) para não mexer no mural da v3.
class PublicacaoProgramada {
  const PublicacaoProgramada({
    required this.id,
    required this.tipo,
    required this.titulo,
    required this.autorId,
    required this.status,
    this.texto = '',
    this.quando,
    this.repetir = Repeticao.nunca,
    this.publico = const Publico.todos(),
    this.noMural = false,
    this.muralAte,
    this.reacoes = true,
    this.comentarios = true,
    this.pedeConfirmacao = false,
    this.notificar = true,
    this.vistos = 0,
  });

  final String id;
  final TipoPublicacao tipo;
  final String titulo;
  final String texto;
  final String autorId;
  final StatusPublicacao status;

  /// Data e hora de saída (programada) ou em que saiu (publicada). Nulo no rascunho.
  final DateTime? quando;
  final Repeticao repetir;
  final Publico publico;
  final bool noMural;
  final DateTime? muralAte;
  final bool reacoes;
  final bool comentarios;
  final bool pedeConfirmacao;
  final bool notificar;
  final int vistos;

  PublicacaoProgramada copiaCom({
    String? id,
    TipoPublicacao? tipo,
    String? titulo,
    String? texto,
    String? autorId,
    StatusPublicacao? status,
    DateTime? quando,
    bool limparQuando = false,
    Repeticao? repetir,
    Publico? publico,
    bool? noMural,
    DateTime? muralAte,
    bool? reacoes,
    bool? comentarios,
    bool? pedeConfirmacao,
    bool? notificar,
    int? vistos,
  }) =>
      PublicacaoProgramada(
        id: id ?? this.id,
        tipo: tipo ?? this.tipo,
        titulo: titulo ?? this.titulo,
        texto: texto ?? this.texto,
        autorId: autorId ?? this.autorId,
        status: status ?? this.status,
        quando: limparQuando ? null : (quando ?? this.quando),
        repetir: repetir ?? this.repetir,
        publico: publico ?? this.publico,
        noMural: noMural ?? this.noMural,
        muralAte: muralAte ?? this.muralAte,
        reacoes: reacoes ?? this.reacoes,
        comentarios: comentarios ?? this.comentarios,
        pedeConfirmacao: pedeConfirmacao ?? this.pedeConfirmacao,
        notificar: notificar ?? this.notificar,
        vistos: vistos ?? this.vistos,
      );
}

/// Parabéns automáticos de aniversário (V2).
class ConfigAniversarios {
  const ConfigAniversarios({
    this.ligado = true,
    this.hora = '08:00',
    this.publico = 'Toda a empresa',
    this.frase = 'Feliz aniversário! Que seu novo ano seja incrível.',
    this.noMural = true,
  });

  final bool ligado;
  final String hora;
  final String publico;
  final String frase;
  final bool noMural;

  ConfigAniversarios copiaCom({bool? ligado, String? hora, String? publico, String? frase, bool? noMural}) => ConfigAniversarios(
        ligado: ligado ?? this.ligado,
        hora: hora ?? this.hora,
        publico: publico ?? this.publico,
        frase: frase ?? this.frase,
        noMural: noMural ?? this.noMural,
      );
}

/// V10 · atalho cadastrado na Administração da Intranet (só cadastro; onde aparece é decisão aberta).
class AtalhoConfig {
  const AtalhoConfig({required this.nome, required this.link, this.cor = LfCores.primaria});
  final String nome;
  final String link;
  final Color cor;

  AtalhoConfig copiaCom({String? nome, String? link, Color? cor}) =>
      AtalhoConfig(nome: nome ?? this.nome, link: link ?? this.link, cor: cor ?? this.cor);
}

/// Grupos de frases prontas da V10 (a ordem é a das abas).
const gruposFrases = ['Aniversário', 'Tempo de casa', 'Boas-vindas', 'Reconhecimento'];

/// V10 · configuração da Intranet (Administração › Intranet).
class ConfigIntranet {
  const ConfigIntranet({
    this.atalhos = const [
      AtalhoConfig(nome: 'Contracheque', link: 'https://rh.exemplo.com.br/contracheque'),
      AtalhoConfig(nome: 'Portal de benefícios', link: 'https://beneficios.exemplo.com.br', cor: LfCores.ok),
      AtalhoConfig(nome: 'Reservar sala', link: '/agenda/salas', cor: LfCores.aviso),
    ],
    this.frases = const {
      'Aniversário': [
        'Feliz aniversário, [nome]! Que seu novo ano seja cheio de conquistas.',
        'Parabéns pelo seu dia, [nome]! Obrigado por fazer parte do nosso time.',
        'Parabéns, [nome]! Muita saúde, alegria e um dia especial.',
      ],
      'Tempo de casa': [
        'Parabéns pelos seus anos de casa, [nome]! Sua dedicação inspira o time.',
        'Obrigado pela parceria, [nome]! Seguimos juntos.',
      ],
      'Boas-vindas': [
        'Seja muito bem-vindo(a) ao time! Conte com a gente no que precisar.',
        'Que bom ter você com a gente! Desejamos uma ótima jornada.',
      ],
      'Reconhecimento': [
        'Quero reconhecer o empenho de [nome] na entrega de [projeto]. Fez diferença!',
        'Obrigado, [nome], por ir além e ajudar o time em [situação].',
      ],
    },
    this.diasMural = 7,
    this.maxMural = 5,
    this.quemMarca = 'Gestor e RH',
    this.quemPublica = 'Todos os colaboradores',
    this.fotoNaArte = true,
    this.arteIdade = 0,
    this.arteCasa = 0,
    this.modeloIdade,
    this.modeloCasa,
    this.escondeAnivPadrao = false,
    this.escondeCelularPadrao = true,
  });

  final List<AtalhoConfig> atalhos;
  final Map<String, List<String>> frases;
  final int diasMural;
  final int maxMural;
  final String quemMarca;
  final String quemPublica;
  final bool fotoNaArte;
  final int arteIdade;
  final int arteCasa;
  final String? modeloIdade;
  final String? modeloCasa;
  final bool escondeAnivPadrao;
  final bool escondeCelularPadrao;

  static const opcoesQuemMarca = ['Só RH', 'Gestor e RH', 'Todos que publicam'];
  static const opcoesQuemPublica = ['Todos os colaboradores', 'Só gestores e RH', 'Só RH'];

  List<String> frasesDe(String grupo) => frases[grupo] ?? const [];

  ConfigIntranet copiaCom({
    List<AtalhoConfig>? atalhos,
    Map<String, List<String>>? frases,
    int? diasMural,
    int? maxMural,
    String? quemMarca,
    String? quemPublica,
    bool? fotoNaArte,
    int? arteIdade,
    int? arteCasa,
    String? modeloIdade,
    String? modeloCasa,
    bool limparModeloIdade = false,
    bool limparModeloCasa = false,
    bool? escondeAnivPadrao,
    bool? escondeCelularPadrao,
  }) =>
      ConfigIntranet(
        atalhos: atalhos ?? this.atalhos,
        frases: frases ?? this.frases,
        diasMural: diasMural ?? this.diasMural,
        maxMural: maxMural ?? this.maxMural,
        quemMarca: quemMarca ?? this.quemMarca,
        quemPublica: quemPublica ?? this.quemPublica,
        fotoNaArte: fotoNaArte ?? this.fotoNaArte,
        arteIdade: arteIdade ?? this.arteIdade,
        arteCasa: arteCasa ?? this.arteCasa,
        modeloIdade: limparModeloIdade ? null : modeloIdade ?? this.modeloIdade,
        modeloCasa: limparModeloCasa ? null : modeloCasa ?? this.modeloCasa,
        escondeAnivPadrao: escondeAnivPadrao ?? this.escondeAnivPadrao,
        escondeCelularPadrao: escondeCelularPadrao ?? this.escondeCelularPadrao,
      );
}

/// V10 · o que a pessoa escolhe esconder na própria Ficha.
class Privacidade {
  const Privacidade({this.escondeAniversario = false, this.escondeCelular = true});
  final bool escondeAniversario;
  final bool escondeCelular;

  Privacidade copiaCom({bool? escondeAniversario, bool? escondeCelular}) => Privacidade(
        escondeAniversario: escondeAniversario ?? this.escondeAniversario,
        escondeCelular: escondeCelular ?? this.escondeCelular,
      );
}

/// 5 layouts da arte do parabéns automático (só tokens do design system).
const artesParabens = [
  ('Festa', LfCores.primaria, LfCores.primaria2),
  ('Confete', LfCores.avisoTexto, LfCores.aviso),
  ('Natureza', LfCores.secundariaTexto, LfCores.secundaria),
  ('Clássico', LfCores.moldura, LfCores.moldura2),
  ('Vinho', LfCores.erroTexto, LfCores.erro),
];
