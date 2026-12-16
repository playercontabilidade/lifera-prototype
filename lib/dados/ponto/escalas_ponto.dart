import 'enums_ponto.dart';

class Jornada {
  const Jornada(this.entrada, this.saida, {this.noturna = false});

  /// Minutos desde 00:00 (08:00 = 480).
  final int entrada;

  /// Minutos desde 00:00. `saida <= entrada` significa que passa da meia-noite.
  final int saida;
  final bool noturna;

  int get minutos => saida > entrada ? saida - entrada : saida + 1440 - entrada;
}

class Escala {
  const Escala({
    required this.id,
    required this.nome,
    required this.tipo,
    required this.semana,
    this.toleranciaMin = 10,
    this.cargaSemanalMin = 2640,
    this.descricao = '',
    this.ativa = true,
  });

  final String id;
  final String nome;
  final TipoEscala tipo;
  final int toleranciaMin;
  final int cargaSemanalMin;
  final String descricao;
  final bool ativa;

  /// 1 = segunda … 7 = domingo; lista vazia ou ausente = folga.
  /// Tipos de ciclo único (12x36, 24x48) usam só a chave 0 com a jornada-modelo.
  final Map<int, List<Jornada>> semana;

  List<Jornada> jornadasDoDia(int dia) => semana[dia] ?? const [];

  int previstoDia(int dia) => jornadasDoDia(dia).fold(0, (s, j) => s + j.minutos);

  /// Soma dos vazios entre jornadas do mesmo dia (almoço).
  int intervaloDia(int dia) {
    final js = [...jornadasDoDia(dia)]..sort((a, b) => a.entrada.compareTo(b.entrada));
    var soma = 0;
    for (var i = 0; i < js.length - 1; i++) {
      final vazio = js[i + 1].entrada - js[i].saida;
      if (vazio > 0) soma += vazio;
    }
    return soma;
  }

  int get previstoSemana =>
      tipo.cicloUnico ? 0 : [for (var d = 1; d <= 7; d++) previstoDia(d)].fold(0, (a, b) => a + b);

  /// O que passa da carga normal. Fórmula não verificada no Ponto real: só guarda o cálculo.
  int get excedenteMin => previstoSemana > cargaSemanalMin ? previstoSemana - cargaSemanalMin : 0;
}
