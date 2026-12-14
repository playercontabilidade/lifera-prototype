import '../modelos.dart';
import 'agenda_ponto.dart';
import 'enums_ponto.dart';
import 'escalas_ponto.dart';

/// Batida de ponto (com segundos). Humor só na primeira do dia.
class Marcacao {
  const Marcacao({
    required this.id,
    required this.pessoaId,
    required this.quando,
    required this.nsr,
    required this.hash,
    this.humor,
    this.ajustada = false,
    this.justificativa = '',
    this.canal = CanalPonto.aplicativoMobile,
  });

  final String id;
  final String pessoaId;
  final DateTime quando;
  final int nsr;
  final String hash;
  final Humor? humor;
  final bool ajustada;
  final String justificativa;
  final CanalPonto canal;
}

/// Período em que a pessoa ficou numa escala.
class VigenciaEscala {
  const VigenciaEscala({
    required this.pessoaId,
    required this.escalaId,
    required this.inicio,
    this.fim,
  });

  final String pessoaId;
  final String escalaId;
  final DateTime inicio;
  final DateTime? fim;
}

enum TipoDiaEspelho { util, folga, feriado }

/// Um dia do espelho, com os getters da §5.3 (minutos inteiros; segundos ignorados).
class DiaEspelho {
  DiaEspelho({
    required this.data,
    required this.tipo,
    this.escala,
    required this.jornadas,
    required this.marcacoes,
    this.observacao = '',
    this.nomeFeriado,
    required this.ehHoje,
  });

  final DateTime data;
  final TipoDiaEspelho tipo;
  final Escala? escala;
  final List<Jornada> jornadas;
  final List<Marcacao> marcacoes;
  final String observacao;
  final String? nomeFeriado;
  final bool ehHoje;

  int get previsto => tipo == TipoDiaEspelho.util ? jornadas.fold(0, (s, j) => s + j.minutos) : 0;

  int get esperadas => tipo == TipoDiaEspelho.util ? 2 * jornadas.length : 0;

  int get faltando => (esperadas - marcacoes.length).clamp(0, esperadas);

  /// Soma dos pares (1ª–2ª, 3ª–4ª…); marcação ímpar sobrando não conta.
  int get trabalhado {
    var soma = 0;
    for (var i = 0; i + 1 < marcacoes.length; i += 2) {
      soma += _minutosEntre(marcacoes[i].quando, marcacoes[i + 1].quando);
    }
    return soma;
  }

  bool get falta => tipo == TipoDiaEspelho.util && marcacoes.isEmpty && !ehHoje;

  int get bruto {
    if (tipo == TipoDiaEspelho.util) return trabalhado - previsto;
    return trabalhado;
  }

  int get desconsiderado {
    if (tipo != TipoDiaEspelho.util || marcacoes.isEmpty || ehHoje) return 0;
    final t = escala?.toleranciaMin ?? 0;
    final b = bruto;
    return b.abs() <= t ? b.abs() : 0;
  }

  int get saldo {
    if (ehHoje) return 0;
    if (tipo == TipoDiaEspelho.util && marcacoes.isEmpty) return -previsto;
    if (tipo == TipoDiaEspelho.util && marcacoes.isNotEmpty) {
      final t = escala?.toleranciaMin ?? 0;
      if (bruto.abs() <= t) return 0;
    }
    return bruto;
  }

  int get he1 {
    if (tipo != TipoDiaEspelho.util || saldo <= 0) return 0;
    return saldo < 60 ? saldo : 60;
  }

  int get he2 {
    if (tipo == TipoDiaEspelho.util) return saldo > 60 ? saldo - 60 : 0;
    return saldo > 0 ? saldo : 0;
  }

  int get noturno {
    var soma = 0;
    for (var i = 0; i + 1 < marcacoes.length; i += 2) {
      soma += _minutosNoturnos(marcacoes[i].quando, marcacoes[i + 1].quando);
    }
    return soma;
  }
}

/// Resultado de [calcularEspelho] para um período.
class ResumoEspelho {
  ResumoEspelho({
    required this.dias,
    required this.escalasPeriodo,
    required this.saldoAnterior,
  });

  /// Mais antigo → mais novo.
  final List<DiaEspelho> dias;
  final List<(VigenciaEscala, Escala)> escalasPeriodo;
  final int saldoAnterior;

  int get credito => dias.fold(0, (s, d) => s + (d.saldo > 0 ? d.saldo : 0));

  /// Somas dos saldos negativos **sem** os dias de falta (fica negativo).
  int get debito => dias.fold(0, (s, d) => s + (!d.falta && d.saldo < 0 ? d.saldo : 0));

  int get faltas => dias.where((d) => d.falta).length;

  int get saldoTotal => credito + debito;

  int get aPagar {
    final v = he1 + he2 + debito;
    return v > 0 ? v : 0;
  }

  int get banco => saldoAnterior + saldoTotal;

  int get trabalhado => dias.fold(0, (s, d) => s + d.trabalhado);
  int get he1 => dias.fold(0, (s, d) => s + d.he1);
  int get he2 => dias.fold(0, (s, d) => s + d.he2);
  int get noturno => dias.fold(0, (s, d) => s + d.noturno);
  int get desconsiderado => dias.fold(0, (s, d) => s + d.desconsiderado);
}

/// `hh:mm:ss` (formatação do espelho, §5.4).
String horaSeg(DateTime d) {
  String d2(int n) => n.toString().padLeft(2, '0');
  return '${d2(d.hour)}:${d2(d.minute)}:${d2(d.second)}';
}

/// `-hh:mm`, `+hh:mm` (com sinal só se pedido e > 0) ou `00:00`. Horas podem passar de 99.
String saldoHoras(int min, {bool sinal = false}) {
  if (min == 0) return '00:00';
  final neg = min < 0;
  final a = min.abs();
  final t = '${(a ~/ 60).toString().padLeft(2, '0')}:${(a % 60).toString().padLeft(2, '0')}';
  if (neg) return '-$t';
  if (sinal) return '+$t';
  return t;
}

DateTime _soData(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime _semSeg(DateTime d) => DateTime(d.year, d.month, d.day, d.hour, d.minute);

int _minutosEntre(DateTime a, DateTime b) {
  final x = _semSeg(a);
  final y = _semSeg(b);
  final m = y.difference(x).inMinutes;
  return m > 0 ? m : 0;
}

/// Minutos do par que caem entre 22:00 e 05:00 do dia seguinte.
int _minutosNoturnos(DateTime a, DateTime b) {
  var t = _semSeg(a);
  final fim = _semSeg(b);
  if (!fim.isAfter(t)) return 0;
  var soma = 0;
  while (t.isBefore(fim)) {
    final m = t.hour * 60 + t.minute;
    if (m >= 22 * 60 || m < 5 * 60) soma++;
    t = t.add(const Duration(minutes: 1));
  }
  return soma;
}

VigenciaEscala? _vigenciaDoDia(List<VigenciaEscala> vigencias, String pessoaId, DateTime dia) {
  final d = _soData(dia);
  VigenciaEscala? melhor;
  for (final v in vigencias) {
    if (v.pessoaId != pessoaId) continue;
    final ini = _soData(v.inicio);
    if (d.isBefore(ini)) continue;
    if (v.fim != null && d.isAfter(_soData(v.fim!))) continue;
    if (melhor == null || ini.isAfter(_soData(melhor.inicio))) melhor = v;
  }
  return melhor;
}

Escala? _escalaDoDia({
  required Pessoa pessoa,
  required DateTime dia,
  required List<Escala> escalas,
  required List<VigenciaEscala> vigencias,
}) {
  final v = _vigenciaDoDia(vigencias, pessoa.id, dia);
  final id = v?.escalaId ?? pessoa.escalaId;
  if (id == null) return null;
  for (final e in escalas) {
    if (e.id == id) return e;
  }
  return null;
}

List<Jornada> _jornadasDoDia(Escala escala, DateTime dia, DateTime? inicioVigencia) {
  if (escala.tipo.cicloUnico) {
    // Regra provisória (§5.2): 12x36 útil em dias pares desde a vigência; 24x48 a cada 3 dias.
    final base = inicioVigencia ?? dia;
    final diff = _soData(dia).difference(_soData(base)).inDays;
    final util = escala.tipo == TipoEscala.doze36 ? diff.isEven : diff % 3 == 0;
    return util ? escala.jornadasDoDia(0) : const [];
  }
  return escala.jornadasDoDia(dia.weekday);
}

Feriado? _feriadoDoDia(List<Feriado> feriados, DateTime dia, String? localId) {
  final d = _soData(dia);
  for (final f in feriados) {
    if (!f.ativo) continue;
    final okData = f.recorrente
        ? f.data.month == d.month && f.data.day == d.day
        : _soData(f.data) == d;
    if (!okData) continue;
    if (f.localIds.isEmpty || (localId != null && f.localIds.contains(localId))) return f;
  }
  return null;
}

/// Função pura: monta o espelho de [pessoa] de [inicio] a [fim] (datas inclusivas).
ResumoEspelho calcularEspelho({
  required Pessoa pessoa,
  required DateTime inicio,
  required DateTime fim,
  required DateTime hoje,
  required List<Escala> escalas,
  required List<VigenciaEscala> vigencias,
  required List<Feriado> feriados,
  required List<Marcacao> marcacoes,
  int saldoAnterior = 0,
}) {
  final ini = _soData(inicio);
  final fimD = _soData(fim);
  final hojeD = _soData(hoje);
  final marcasPessoa = [
    for (final m in marcacoes)
      if (m.pessoaId == pessoa.id) m,
  ]..sort((a, b) => a.quando.compareTo(b.quando));

  final dias = <DiaEspelho>[];
  for (var d = ini; !d.isAfter(fimD); d = d.add(const Duration(days: 1))) {
    final vig = _vigenciaDoDia(vigencias, pessoa.id, d);
    final esc = _escalaDoDia(pessoa: pessoa, dia: d, escalas: escalas, vigencias: vigencias);
    final jornadas = esc == null ? const <Jornada>[] : _jornadasDoDia(esc, d, vig?.inicio);
    final fer = _feriadoDoDia(feriados, d, pessoa.localId);

    late final TipoDiaEspelho tipo;
    String? nomeFer;
    if (fer != null) {
      tipo = TipoDiaEspelho.feriado;
      nomeFer = fer.descricao;
    } else if (esc == null || jornadas.isEmpty) {
      tipo = TipoDiaEspelho.folga;
    } else {
      tipo = TipoDiaEspelho.util;
    }

    final doDia = [
      for (final m in marcasPessoa)
        if (_soData(m.quando) == d) m,
    ];

    final String obs;
    if (tipo == TipoDiaEspelho.feriado) {
      obs = '(FERIADO)';
    } else if (tipo == TipoDiaEspelho.folga) {
      obs = '(ABONO FOLGA)';
    } else if (doDia.isEmpty && d != hojeD) {
      obs = '(AUSÊNCIA)';
    } else {
      obs = doDia.map((m) => m.justificativa).firstWhere((j) => j.isNotEmpty, orElse: () => '');
    }

    dias.add(DiaEspelho(
      data: d,
      tipo: tipo,
      escala: esc,
      jornadas: jornadas,
      marcacoes: doDia,
      observacao: obs,
      nomeFeriado: nomeFer,
      ehHoje: d == hojeD,
    ));
  }

  // Escalas do período: vigências que tocam [ini, fim], a atual primeiro.
  final vistas = <String>{};
  final listaEscalas = <(VigenciaEscala, Escala)>[];
  final daPessoa = [
    for (final v in vigencias)
      if (v.pessoaId == pessoa.id) v,
  ]..sort((a, b) => b.inicio.compareTo(a.inicio));
  for (final v in daPessoa) {
    final vIni = _soData(v.inicio);
    final vFim = v.fim == null ? null : _soData(v.fim!);
    if (vFim != null && vFim.isBefore(ini)) continue;
    if (vIni.isAfter(fimD)) continue;
    Escala? esc;
    for (final e in escalas) {
      if (e.id == v.escalaId) {
        esc = e;
        break;
      }
    }
    if (esc == null || !vistas.add(v.escalaId + vIni.toIso8601String())) continue;
    listaEscalas.add((v, esc));
  }

  return ResumoEspelho(dias: dias, escalasPeriodo: listaEscalas, saldoAnterior: saldoAnterior);
}
