import '../../core/acesso/modulo.dart';
import '../../core/design_system/lf.dart';
import '../../core/sessao/sessao.dart';
import '../../core/util/formatos.dart';
import '../../dados/exemplos.dart';
import '../inicio/blocos_inicio.dart';
import '../inicio/kpi_inicio.dart';

enum AssuntoChat { ponto, empresa, gestao }

class LinhaChat {
  const LinhaChat(this.rotulo, this.valor, {this.nota, this.tom = LfTom.neutro});
  final String rotulo;
  final String valor;
  final String? nota;
  final LfTom tom;
}

class RespostaChat {
  const RespostaChat(this.texto, {this.linhas = const [], this.fonte, this.assunto});
  final String texto;
  final List<LinhaChat> linhas;
  final String? fonte;
  final AssuntoChat? assunto;
}

class PerguntaChat {
  const PerguntaChat(this.id, this.texto, this.assunto, this.chaves, this.resposta);
  final String id;
  final String texto;
  final AssuntoChat assunto;
  final List<String> chaves;
  final RespostaChat resposta;
}

String escopoChat(Perfil p) => switch (p) {
      Perfil.colaborador => 'Só os seus dados',
      Perfil.gestor => 'Seus dados e os do seu time',
      _ => 'Dados de toda a empresa',
    };

/// Monta a pergunta e repete o assunto na resposta.
PerguntaChat _pergunta(
  String id,
  AssuntoChat assunto,
  String texto,
  List<String> chaves, {
  required String resposta,
  required String fonte,
  List<LinhaChat> linhas = const [],
}) =>
    PerguntaChat(id, texto, assunto, chaves, RespostaChat(resposta, linhas: linhas, fonte: fonte, assunto: assunto));

List<PerguntaChat> perguntasChat(SessaoDemo s) {
  final eu = s.eu;
  final gestao = s.perfil.gereEquipe;
  final gestor = s.perfil == Perfil.gestor;
  final onde = gestor ? 'do seu time' : 'da empresa';
  final lista = <PerguntaChat>[];

  if (gestao) {
    final kpis = kpisGestao(s);
    lista.add(_pergunta(
      'ind',
      AssuntoChat.gestao,
      gestor ? 'Resuma os indicadores do meu time' : 'Resuma os indicadores da empresa',
      const ['indicador', 'absenteismo', 'resumo', 'inconsistencia', 'hora extra', 'horas extras', 'equipe', 'time'],
      resposta: 'O ponto de atenção $onde são os atrasos, que subiram. Os outros indicadores melhoraram em relação a novembro.',
      fonte: 'Início · indicadores',
      linhas: [
        for (final k in [...kpis.where((k) => k.bom == false), ...kpis.where((k) => k.bom != false)])
          LinhaChat(
            k.rotulo,
            k.valor,
            nota: switch (k.bom) {
              false => 'Piorou: ${k.variacao}',
              true => 'Melhorou: ${k.variacao}',
              null => k.variacao,
            },
            tom: switch (k.bom) {
              false => LfTom.erro,
              true => LfTom.ok,
              null => LfTom.neutro,
            },
          ),
      ],
    ));

    final pendencias = pendenciasGestao(s);
    final total = pendencias.fold<int>(0, (a, p) => a + p.total);
    final antigas = pendencias.fold<int>(0, (a, p) => a + p.faixas[2]);
    // Empate mantém a ordem original (List.sort não garante estabilidade).
    final ordem = [for (var i = 0; i < pendencias.length; i++) i]
      ..sort((a, b) {
        final c = pendencias[b].total.compareTo(pendencias[a].total);
        return c != 0 ? c : a.compareTo(b);
      });
    lista.add(_pergunta(
      'pend',
      AssuntoChat.gestao,
      'Quais pendências precisam de mim?',
      const ['pendencia', 'aprovar'],
      resposta: 'Há $total pendências $onde. ${antigas == 1 ? '1 espera' : '$antigas esperam'} há mais de 7 dias.',
      fonte: 'Início · Precisa de você',
      linhas: [
        for (final p in [for (final i in ordem) pendencias[i]])
          LinhaChat(
            p.tipo,
            '${p.total}',
            nota: p.faixas[2] > 0 ? '${p.faixas[2]} há mais de 7 dias' : null,
            tom: p.faixas[2] > 0 ? LfTom.erro : LfTom.neutro,
          ),
      ],
    ));
  }

  final j = Exemplos.jornada(eu);
  final ferias = Exemplos.proximosPonto.firstWhere((i) => i.$2 == 'Férias').$3;
  lista.addAll([
    _pergunta(
      'banco',
      AssuntoChat.ponto,
      'Como está meu banco de horas?',
      const ['banco', 'saldo'],
      resposta: 'Seu saldo no banco de horas é de ${Exemplos.saldoBanco(eu)}.',
      fonte: 'Banco de horas',
      linhas: [if (!gestao) const LinhaChat('Hoje', Exemplos.bancoHojeInicio)],
    ),
    _pergunta(
      'escala',
      AssuntoChat.ponto,
      'Qual é a minha escala de hoje?',
      const ['escala', 'jornada', 'horario', 'batida', 'ponto', 'hoje'],
      resposta: 'Hoje você já trabalhou ${j.horasFeitas} de ${j.horasPrevistas}.',
      fonte: 'Espelho de ponto',
      linhas: [
        LinhaChat('Escala', j.escala),
        LinhaChat('Batidas de hoje', j.marcacoes.join(' · ')),
        if (j.proxima != null) LinhaChat('Próxima', j.proxima!),
      ],
    ),
    _pergunta(
      'ferias',
      AssuntoChat.ponto,
      'Até quando posso programar férias?',
      const ['ferias'],
      resposta: 'Férias: $ferias.',
      fonte: 'Férias',
    ),
  ]);

  final c = s.liberado(Modulo.comunicacao) ? s.comunicados.where((c) => c.id == 'c2').firstOrNull : null;
  if (c != null) {
    lista.add(_pergunta(
      'ajuste',
      AssuntoChat.empresa,
      'Qual o prazo para ajustar o ponto?',
      const ['ajuste', 'ajustar', 'prazo', 'comunicado'],
      resposta: c.conteudo,
      fonte: 'Comunicado · ${c.titulo}',
    ));
  }

  final b = s.liberado(Modulo.biblioteca) ? s.conteudosBiblioteca().where((b) => b.id == 'b8').firstOrNull : null;
  if (b != null) {
    lista.add(_pergunta(
      'conduta',
      AssuntoChat.empresa,
      'Onde encontro o código de conduta?',
      const ['conduta', 'codigo', 'politica', 'etica'],
      resposta: 'Ele está na Biblioteca, na categoria ${b.categoria}.',
      fonte: 'Biblioteca · ${b.titulo}',
      linhas: [LinhaChat('Documento', b.info)],
    ));
  }

  return lista;
}

const _chavesGestao = [
  'indicador',
  'pendencia',
  'absenteismo',
  'equipe',
  'time',
  'resumo',
  'inconsistencia',
  'hora extra',
  'horas extras',
];

/// Chaves mais específicas primeiro: "prazo de ajuste do ponto" cai em ajuste, não em escala.
const _ordemBusca = ['pend', 'ajuste', 'conduta', 'ind', 'ferias', 'banco', 'escala'];

RespostaChat responderChat(SessaoDemo s, String texto) {
  final t = Fmt.semAcento(texto);
  final perguntas = perguntasChat(s);

  for (final p in perguntas) {
    if (Fmt.semAcento(p.texto) == t) return p.resposta;
  }

  bool tem(String chave) => RegExp('\\b$chave').hasMatch(t);

  if (!s.perfil.gereEquipe && _chavesGestao.any(tem)) {
    return const RespostaChat('Indicadores e pendências da equipe são só para a gestão. Posso responder sobre os seus dados.');
  }

  final porId = {for (final p in perguntas) p.id: p};
  for (final id in _ordemBusca) {
    final p = porId[id];
    if (p != null && p.chaves.any(tem)) return p.resposta;
  }

  return const RespostaChat('Não encontrei essa informação nos dados que você pode ver. Tente uma das sugestões ou fale com o RH.');
}
