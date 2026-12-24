import '../modelos.dart';
import 'escalas_ponto.dart';
import 'espelho_ponto.dart';
import 'agenda_ponto.dart';

/// Ciência de uma publicação, dado de exemplo do Espelho.
class CienciaPonto {
  const CienciaPonto({
    required this.id,
    required this.publicacao,
    required this.pessoaId,
    required this.nsc,
    required this.quando,
    required this.dispositivo,
    required this.resumo,
    required this.horarioDispositivo,
    required this.fuso,
    required this.ip,
    required this.hash,
    required this.versaoApp,
  });

  final String id;
  final String publicacao;
  final String pessoaId;
  final int nsc;
  final DateTime quando;
  final String dispositivo;
  final String resumo;
  final String horarioDispositivo;
  final String fuso;
  final String ip;
  final String hash;
  final String versaoApp;
}

/// Uma batida esperada do dia, preenchida pela marcação da mesma ordem.
class BatidaInconsistencia {
  const BatidaInconsistencia({
    required this.nome,
    required this.esperadoMin,
    this.real,
  });

  final String nome;

  /// Minutos desde 00:00, como em [Jornada].
  final int esperadoMin;
  final DateTime? real;

  bool get ausente => real == null;
}

/// Dia útil anterior a hoje em que faltou batida esperada.
class InconsistenciaDia {
  const InconsistenciaDia({
    required this.pessoa,
    required this.data,
    required this.batidas,
    required this.ausentes,
    required this.ciente,
  });

  final Pessoa pessoa;
  final DateTime data;
  final List<BatidaInconsistencia> batidas;

  /// Igual a [DiaEspelho.faltando].
  final int ausentes;
  final bool ciente;
}

const publicacaoInconsistencias = 'Inconsistências de ponto';

DateTime _soDia(DateTime d) => DateTime(d.year, d.month, d.day);

/// Ciente quando há ciência "Inconsistências de ponto" da pessoa no dia ou depois.
bool cienteDaInconsistencia({
  required String pessoaId,
  required DateTime dia,
  required List<CienciaPonto> ciencias,
}) {
  final d = _soDia(dia);
  return ciencias.any((c) =>
      c.pessoaId == pessoaId &&
      c.publicacao == publicacaoInconsistencias &&
      !_soDia(c.quando).isBefore(d));
}

List<String> _nomesBatida(int n) {
  if (n == 4) return const ['Entrada', 'Intervalo saída', 'Intervalo entrada', 'Saída'];
  if (n == 2) return const ['Entrada', 'Saída'];
  return [for (var i = 1; i <= n; i++) 'Batida $i'];
}

List<BatidaInconsistencia> batidasDoDia(DiaEspelho dia) {
  final esperados = <int>[
    for (final j in dia.jornadas) ...[j.entrada, j.saida],
  ];
  final nomes = _nomesBatida(esperados.length);
  final marcas = [...dia.marcacoes]..sort((a, b) => a.quando.compareTo(b.quando));
  return [
    for (var i = 0; i < esperados.length; i++)
      BatidaInconsistencia(
        nome: nomes[i],
        esperadoMin: esperados[i],
        real: i < marcas.length ? marcas[i].quando : null,
      ),
  ];
}

/// Inconsistências das [pessoas] no período, da data mais nova para a mais antiga.
List<InconsistenciaDia> inconsistenciasDoPeriodo({
  required List<Pessoa> pessoas,
  required DateTime inicio,
  required DateTime fim,
  required DateTime hoje,
  required List<Escala> escalas,
  required List<VigenciaEscala> vigencias,
  required List<Feriado> feriados,
  required List<Marcacao> marcacoes,
  required List<CienciaPonto> ciencias,
}) {
  final lista = <InconsistenciaDia>[];
  for (final pessoa in pessoas) {
    final resumo = calcularEspelho(
      pessoa: pessoa,
      inicio: inicio,
      fim: fim,
      hoje: hoje,
      escalas: escalas,
      vigencias: vigencias,
      feriados: feriados,
      marcacoes: marcacoes,
    );
    for (final dia in resumo.dias) {
      if (dia.tipo != TipoDiaEspelho.util || dia.ehHoje || dia.faltando <= 0) continue;
      lista.add(InconsistenciaDia(
        pessoa: pessoa,
        data: dia.data,
        batidas: batidasDoDia(dia),
        ausentes: dia.faltando,
        ciente: cienteDaInconsistencia(pessoaId: pessoa.id, dia: dia.data, ciencias: ciencias),
      ));
    }
  }
  lista.sort((a, b) {
    final porData = b.data.compareTo(a.data);
    if (porData != 0) return porData;
    return a.pessoa.nome.compareTo(b.pessoa.nome);
  });
  return lista;
}
