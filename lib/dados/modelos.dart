import 'package:flutter/material.dart';

import '../core/acesso/modulo.dart';
import '../core/design_system/componentes/lf_marcadores.dart';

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
  otimo('Ótimo', Icons.sentiment_very_satisfied_outlined),
  bom('Bom', Icons.sentiment_satisfied_outlined),
  neutro('Neutro', Icons.sentiment_neutral_outlined),
  ruim('Ruim', Icons.sentiment_dissatisfied_outlined);

  const Humor(this.rotulo, this.icone);
  final String rotulo;
  final IconData icone;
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

  String get primeiroNome => nome.split(' ').first;

  Pessoa comPerfil(Perfil novo) => Pessoa(
        id: id,
        nome: nome,
        cargo: cargo,
        departamento: departamento,
        unidade: unidade,
        turno: turno,
        email: email,
        ramal: ramal,
        matricula: matricula,
        ingresso: ingresso,
        nascimento: nascimento,
        situacao: situacao,
        perfil: novo,
        gestorId: gestorId,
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

enum TipoPost { comunicado, reconhecimento, boasVindas, aniversario, fotos, enquete }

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
}

class AndamentoTrilha {
  const AndamentoTrilha({required this.nome, required this.etapasFeitas});
  final String nome;
  final int etapasFeitas;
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
  });

  final String id;
  final String titulo;
  final DateTime data;
  final String hora;
  final String local;
  final int vao;
  final Color cor;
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
  });

  final String id;
  final String titulo;
  final String categoria;
  final String quando;
  final String? eventoId;
  final String autorId;
  final List<FotoExemplo> fotos;
}

class Sala {
  const Sala({required this.nome, required this.capacidade, required this.recursos});
  final String nome;
  final int capacidade;
  final String recursos;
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
  });

  final String id;
  final String fase;
  final String titulo;
  final String? responsavelId;
  final String prazo;
  final StatusTarefa status;
  final bool atrasada;

  bool get doIntegrante => responsavelId == null;
}
