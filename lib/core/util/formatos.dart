/// Formatos de data em português, sem depender de pacote.
abstract final class Fmt {
  static const _meses = ['janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho', 'julho', 'agosto', 'setembro', 'outubro', 'novembro', 'dezembro'];
  static const _semana = ['segunda-feira', 'terça-feira', 'quarta-feira', 'quinta-feira', 'sexta-feira', 'sábado', 'domingo'];

  static String _d2(int n) => n.toString().padLeft(2, '0');

  static String mes(int m) => _meses[m - 1];
  static String mesCurto(int m) => _meses[m - 1].substring(0, 3);

  /// "sábado, 22 de novembro"
  static String dataLonga(DateTime d) => '${_semana[d.weekday - 1]}, ${d.day} de ${_meses[d.month - 1]}';

  /// "22/11"
  static String diaMes(DateTime d) => '${_d2(d.day)}/${_d2(d.month)}';

  /// "22/11/2026"
  static String data(DateTime d) => '${diaMes(d)}/${d.year}';

  static String hora(DateTime d) => '${_d2(d.hour)}:${_d2(d.minute)}';

  /// "44h00" a partir de minutos.
  static String horasMin(int m) => '${m ~/ 60}h${(m % 60).toString().padLeft(2, '0')}';

  /// "08:00" a partir de minutos desde 00:00 (aceita > 1440).
  static String horaDoDia(int m) => '${(m ~/ 60 % 24).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';

  /// Parse "HH:MM" → minutos; null se inválido (hora > 23, minuto > 59, ou formato frouxo).
  static int? minutosDeHora(String s) {
    final m = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(s);
    if (m == null) return null;
    final h = int.parse(m[1]!);
    final min = int.parse(m[2]!);
    if (h > 23 || min > 59) return null;
    return h * 60 + min;
  }

  /// "hoje às 08:30", "ontem às 10:00", "20/11 às 09:30"
  static String quando(DateTime d, {DateTime? agora}) {
    final a = agora ?? DateTime.now();
    final dia = DateTime(d.year, d.month, d.day);
    final hoje = DateTime(a.year, a.month, a.day);
    final diff = hoje.difference(dia).inDays;
    final prefixo = diff == 0 ? 'hoje' : diff == 1 ? 'ontem' : diaMes(d);
    return '$prefixo às ${hora(d)}';
  }

  static String saudacao(DateTime d) => d.hour < 12 ? 'Bom dia' : d.hour < 18 ? 'Boa tarde' : 'Boa noite';

  static String plural(int n, String um, String varios) => '$n ${n == 1 ? um : varios}';

  /// "há 1 dia", "há 40 dias".
  static String haDias(DateTime d, {DateTime? agora}) {
    final a = agora ?? DateTime.now();
    final n = DateTime(a.year, a.month, a.day).difference(DateTime(d.year, d.month, d.day)).inDays;
    return n == 1 ? 'há 1 dia' : 'há $n dias';
  }

  /// Anos completos entre duas datas.
  static int anos(DateTime de, DateTime ate) {
    var a = ate.year - de.year;
    if (ate.month < de.month || (ate.month == de.month && ate.day < de.day)) a--;
    return a;
  }

  /// Minúsculas sem acentos do português.
  static String semAcento(String t) => t
      .toLowerCase()
      .replaceAll(RegExp('[áàâãä]'), 'a')
      .replaceAll(RegExp('[éèêë]'), 'e')
      .replaceAll(RegExp('[íìîï]'), 'i')
      .replaceAll(RegExp('[óòôõö]'), 'o')
      .replaceAll(RegExp('[úùûü]'), 'u')
      .replaceAll('ç', 'c');

  /// Busca vazia ou contida em algum texto, sem acento e sem maiúscula.
  static bool casa(String busca, List<String?> textos) {
    final b = semAcento(busca.trim());
    return b.isEmpty || textos.any((t) => t != null && semAcento(t).contains(b));
  }
}
