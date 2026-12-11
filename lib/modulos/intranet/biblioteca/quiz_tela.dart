import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../core/util/formatos.dart';
import '../../../dados/modelos.dart';
import 'biblioteca_pecas.dart';

/// Fazer o quiz (V6): responde tudo, envia e vê a nota com certas e erradas. Refazer enquanto sobrar tentativa.
class QuizTela extends StatefulWidget {
  const QuizTela({super.key, required this.id});

  final String id;

  @override
  State<QuizTela> createState() => _QuizTelaState();
}

class _QuizTelaState extends State<QuizTela> {
  List<int?>? _r;
  ResultadoQuiz? _res;
  bool _iniciou = false;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final c = s.conteudo(widget.id);
    final q = s.quizDe(widget.id);
    if (c == null || q == null) {
      return LfPagina(filhos: [
        LfVazio(
          titulo: 'Quiz não encontrado',
          icone: Icons.search_off,
          acao: LfBotao.contorno(rotulo: 'Voltar à Biblioteca', aoTocar: () => context.go('/biblioteca')),
        ),
      ]);
    }
    final feitos = s.resultadosDoQuiz(widget.id);
    if (!_iniciou) {
      _iniciou = true;
      // Quem já passou, ou já gastou as tentativas, abre direto no último resultado.
      if (feitos.isNotEmpty && !s.podeTentarQuiz(widget.id)) _res = feitos.where((r) => r.passou).lastOrNull ?? feitos.last;
    }
    _r ??= List.filled(q.perguntas.length, null);
    final respostas = _r!;
    final res = _res;
    final max = q.tentativas;
    final tentativaTexto = res != null ? '${feitos.length} de ${max ?? 'ilimitadas'}' : '${feitos.length + 1} de ${max ?? 'ilimitadas'}';
    final todas = !respostas.contains(null);

    final principal = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (res != null)
        LfBlocoNumerado(
          numero: 1,
          titulo: 'Seu resultado',
          filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Text(
                '${res.pct}%',
                style: LfTexto.corpo2.copyWith(fontSize: 28, fontWeight: FontWeight.w700, color: res.passou ? LfCores.okTexto : LfCores.erroTexto),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text('${Fmt.plural(res.acertos, 'certa', 'certas')} de ${res.total} · nota mínima ${res.notaMinima}%', style: LfTexto.corpo2)),
              LfSelo(texto: res.passou ? 'Aprovado' : 'Abaixo da nota', cor: res.passou ? LfCores.okTexto : LfCores.erroTexto),
            ]),
            const SizedBox(height: 8),
            for (final (i, p) in q.perguntas.indexed) ...[
              const LfRegra(),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(res.respostas[i] == p.certa ? Icons.check_circle : Icons.cancel, color: res.respostas[i] == p.certa ? LfCores.ok : LfCores.erro, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${i + 1}. ${p.texto}', style: LfTexto.forte),
                      if (res.respostas[i] != p.certa && res.respostas[i] != null)
                        Text('Você marcou: ${p.alternativas[res.respostas[i]!]}', style: LfTexto.rotulo.copyWith(color: LfCores.erroTexto)),
                      Text('Certa: ${p.alternativas[p.certa!]}', style: LfTexto.rotulo.copyWith(color: LfCores.okTexto)),
                      if (p.explicacao.isNotEmpty) Text(p.explicacao, style: LfTexto.legenda),
                    ]),
                  ),
                ]),
              ),
            ],
          ]),
        )
      else
        for (final (i, p) in q.perguntas.indexed) ...[
          if (i > 0) const SizedBox(height: 16),
          LfBlocoNumerado(
            numero: i + 1,
            titulo: p.texto,
            filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (final (j, a) in p.alternativas.indexed)
                InkWell(
                  onTap: () => setState(() => respostas[i] = j),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(children: [
                      Icon(respostas[i] == j ? Icons.radio_button_checked : Icons.radio_button_unchecked, color: respostas[i] == j ? LfCores.primaria : LfCores.textoFraco),
                      const SizedBox(width: 10),
                      Expanded(child: Text(a, style: LfTexto.corpo2)),
                    ]),
                  ),
                ),
            ]),
          ),
        ],
    ]);

    final podeRefazer = res != null && !res.passou && s.podeTentarQuiz(widget.id);
    final faltamObrig = s.trilhaCompleta().where((x) => x.etapa.obrigatoria && x.conteudo.progresso < 1).length;
    final naTrilha = s.trilhaCompleta().any((x) => x.conteudo.id == widget.id);

    final lateral = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LfCartao(
        titulo: c.titulo,
        descricao: c.etapaTrilha == null ? 'Fora da trilha' : '${c.etapaTrilha}ª etapa da trilha',
        icone: Icons.quiz_outlined,
        filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final e in [('Perguntas', '${q.perguntas.length}'), ('Nota mínima', '${q.notaMinima}%'), ('Tentativa', tentativaTexto)])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(children: [Expanded(child: Text(e.$1, style: LfTexto.rotulo)), Text(e.$2, style: LfTexto.forte)]),
            ),
        ]),
      ),
      const SizedBox(height: 16),
      if (res == null)
        LfBotao(
          rotulo: 'Enviar respostas',
          icone: Icons.send,
          expandir: true,
          aoTocar: todas
              ? () {
                  final r = s.responderQuiz(widget.id, respostas);
                  if (r == null) {
                    lfAviso(context, 'Não há mais tentativas neste quiz', ok: false);
                    return;
                  }
                  setState(() => _res = r);
                }
              : null,
        )
      else if (res.passou) ...[
        BibliotecaNota(
          texto: !naTrilha
              ? 'Quiz concluído.'
              : (faltamObrig == 0
                  ? 'Etapa concluída. Você fechou a trilha: selo "Integração concluída" e o RH foi avisado.'
                  : 'Etapa concluída. ${faltamObrig == 1 ? 'Falta 1 etapa obrigatória' : 'Faltam $faltamObrig etapas obrigatórias'} para o selo "Integração concluída".'),
          icone: Icons.workspace_premium_outlined,
          aviso: false,
        ),
        const SizedBox(height: 12),
        LfBotao.contorno(rotulo: 'Voltar ao meu progresso', expandir: true, aoTocar: () => context.go('/biblioteca/progresso')),
      ] else ...[
        BibliotecaNota(
          texto: podeRefazer
              ? 'Abaixo da nota mínima. ${q.tentativas == null ? 'Você pode tentar de novo quantas vezes quiser.' : 'Você ainda tem ${Fmt.plural(q.tentativas! - feitos.length, 'tentativa', 'tentativas')}.'}'
              : 'Sem tentativas. O RH foi avisado para te ajudar.',
        ),
        const SizedBox(height: 12),
        if (podeRefazer)
          LfBotao(
            rotulo: 'Refazer',
            icone: Icons.refresh,
            expandir: true,
            aoTocar: () => setState(() {
              _r = List.filled(q.perguntas.length, null);
              _res = null;
            }),
          )
        else
          LfBotao.contorno(rotulo: 'Voltar ao meu progresso', expandir: true, aoTocar: () => context.go('/biblioteca/progresso')),
      ],
    ]);

    return LfPagina(filhos: [
      BibliotecaTrilha(folha: c.titulo, voltar: () => context.go('/biblioteca')),
      const SizedBox(height: 10),
      LfCabecalhoTela(titulo: c.titulo, descricao: 'Responda tudo e envie. A nota aparece na hora'),
      const SizedBox(height: LfMedidas.e14),
      LfLayoutLateral(principal: principal, lateral: lateral, larguraLateral: 380),
    ]);
  }
}
