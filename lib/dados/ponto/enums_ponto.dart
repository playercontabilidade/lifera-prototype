import '../../core/design_system/componentes/lf_marcadores.dart';

enum TipoEscala {
  padrao('Padrão (por dia da semana)'),
  doze36('12x36 (plantão)'),
  vinte4x48('24x48 (plantão)'),
  seisPorUm('6x1'),
  cincoPorDois('5x2'),
  quatroPorDois('4x2'),
  intermitente('Intermitente');

  const TipoEscala(this.rotulo);
  final String rotulo;

  /// 12x36 e 24x48 usam uma jornada-modelo e exigem [dataInicio] na pessoa.
  bool get cicloUnico => this == doze36 || this == vinte4x48;
}

enum TipoFeriado {
  nacional('Nacional'),
  estadual('Estadual'),
  municipal('Municipal'),
  facultativo('Facultativo'),
  religioso('Religioso'),
  empresa('Empresa');

  const TipoFeriado(this.rotulo);
  final String rotulo;
}

enum CanalPonto {
  aplicativoMobile('Aplicativo Mobile'),
  navegadorMobile('Navegador Mobile'),
  navegadorDesktop('Navegador Desktop'),
  aplicativoDesktop('Aplicativo Desktop'),
  quiosque('Quiosque');

  const CanalPonto(this.rotulo);
  final String rotulo;
}

enum Regime {
  clt('CLT'),
  pj('PJ');

  const Regime(this.rotulo);
  final String rotulo;
}

enum Modalidade {
  presencial('Presencial'),
  hibrido('Híbrido'),
  homeOffice('Home office');

  const Modalidade(this.rotulo);
  final String rotulo;
}

enum TipoCampo {
  texto('Texto'),
  data('Data'),
  simNao('Sim / não'),
  selecao('Seleção');

  const TipoCampo(this.rotulo);
  final String rotulo;
}

enum TipoDesligamento {
  voluntario('Voluntário'),
  involuntario('Involuntário');

  const TipoDesligamento(this.rotulo);
  final String rotulo;
}

enum TipoSubstituicao {
  programada('Substituição programada'),
  trocaDeTurno('Troca de turno'),
  coberturaPorAusencia('Cobertura por ausência');

  const TipoSubstituicao(this.rotulo);
  final String rotulo;
}

enum SituacaoCadastro {
  ativo('Ativo', LfTom.ok),
  inativo('Inativo', LfTom.neutro),
  transferido('Transferido', LfTom.info);

  const SituacaoCadastro(this.rotulo, this.tom);
  final String rotulo;
  final LfTom tom;
}

enum FusoHorario {
  brasilia('Brasília'),
  cuiaba('Cuiabá'),
  manaus('Manaus'),
  rioBranco('Rio Branco'),
  noronha('Fernando de Noronha');

  const FusoHorario(this.rotulo);
  final String rotulo;
}

/// Situação de um período de férias (Fase 5).
enum SituacaoFerias {
  pedido('Solicitações pendentes'),
  aVencer('Prestes a vencer (90 dias)'),
  programada('Férias programadas'),
  emGozo('Em gozo');

  const SituacaoFerias(this.rotulo);
  final String rotulo;
}
