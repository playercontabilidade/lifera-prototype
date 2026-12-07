import 'enums_ponto.dart';
import 'escalas_ponto.dart';

class Feriado {
  const Feriado({
    required this.id,
    required this.descricao,
    required this.data,
    required this.tipo,
    this.recorrente = false,
    this.ativo = true,
    this.automatico = false,
    this.localIds = const [],
  });

  final String id;
  final String descricao;
  final DateTime data;
  final TipoFeriado tipo;
  final bool recorrente;
  final bool ativo;
  final bool automatico;
  final List<String> localIds;
}

class Lembrete {
  const Lembrete({
    required this.id,
    required this.titulo,
    required this.descricao,
    required this.data,
    required this.hora,
    required this.destinatarioIds,
  });

  final String id;
  final String titulo;
  final String descricao;
  final DateTime data;
  final String hora;
  final List<String> destinatarioIds;
}

class FeriasColetivas {
  const FeriasColetivas({
    required this.id,
    required this.inicio,
    required this.fim,
    required this.departamentoIds,
    this.comunicacaoArquivo,
    this.comunicadaEm,
  });

  final String id;
  final DateTime inicio;
  final DateTime fim;
  final List<String> departamentoIds;
  final String? comunicacaoArquivo;
  final DateTime? comunicadaEm;

  int get dias => fim.difference(inicio).inDays + 1;
  bool get periodoOk => dias >= 10;
  bool get antecedenciaOk => comunicadaEm != null && inicio.difference(comunicadaEm!).inDays >= 15;
}

class Substituicao {
  const Substituicao({
    required this.id,
    required this.tipo,
    required this.data,
    required this.originalId,
    required this.substitutoId,
    required this.jornada,
    this.motivo = '',
    this.observacao = '',
  });

  final String id;
  final TipoSubstituicao tipo;
  final DateTime data;
  final String originalId;
  final String substitutoId;
  final Jornada jornada;
  final String motivo;
  final String observacao;
}

class BloqueioAcesso {
  const BloqueioAcesso({
    required this.id,
    required this.pessoaId,
    required this.quando,
    required this.ip,
    required this.dispositivo,
    required this.origemUtilizada,
    required this.origemIdentificada,
    required this.origensPermitidas,
    required this.userAgent,
    this.motivo = 'Acesso não permitido por restrição de origem do dispositivo.',
  });

  final String id;
  final String pessoaId;
  final DateTime quando;
  final String ip;
  final String dispositivo;
  final CanalPonto origemUtilizada;
  final String origemIdentificada;
  final List<CanalPonto> origensPermitidas;
  final String userAgent;
  final String motivo;
}
