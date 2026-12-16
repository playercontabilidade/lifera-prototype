import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/acesso/modulo.dart';
import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../core/util/formatos.dart';
import '../../../dados/modelos.dart';
import 'biblioteca_pecas.dart';

/// Meu progresso (V6): etapas da trilha na ordem de hoje. RH vê quem está na trilha e quem atrasou.
class MeuProgressoTela extends StatelessWidget {
  const MeuProgressoTela({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final gestao = s.perfil == Perfil.rh || s.perfil == Perfil.admin;
    final etapas = s.trilhaCompleta();
    final obrigatorias = etapas.where((x) => x.etapa.obrigatoria).toList();
    final feitasObrig = obrigatorias.where((x) => x.conteudo.progresso >= 1).length;
    final selo = s.temSeloIntegracao;
    final entrada = s.entradaDe(s.eu.id);
    final hoje = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    final proxima = etapas.where((x) => x.etapa.obrigatoria && x.conteudo.progresso < 1).firstOrNull;

    String prazoTexto(EtapaTrilha e) {
      final limite = DateTime(entrada.year, entrada.month, entrada.day + e.prazoDias);
      final d = DateTime.utc(limite.year, limite.month, limite.day).difference(DateTime.utc(hoje.year, hoje.month, hoje.day)).inDays;
      if (d < 0) return 'Prazo venceu há ${Fmt.plural(-d, 'dia', 'dias')}';
      if (d == 0) return 'Prazo é hoje';
      return 'Prazo em ${Fmt.plural(d, 'dia', 'dias')}';
    }

    final principal = Container(
      decoration: lfCaixa,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Column(children: [
        for (final (i, x) in etapas.indexed) ...[
          if (i > 0) const LfRegra(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: _EtapaLinha(
              posicao: i + 1,
              conteudo: x.conteudo,
              obrigatoria: x.etapa.obrigatoria,
              detalhe: x.conteudo.progresso >= 1
                  ? 'Concluído'
                  : (x.etapa.obrigatoria ? '${prazoTexto(x.etapa)}${x.conteudo.tipo == TipoConteudoBiblioteca.quiz ? ' · ${x.conteudo.info}' : ''}' : 'Opcional'),
            ),
          ),
        ],
      ]),
    );

    final andamento = s.andamentoTrilha();
    final lateral = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (gestao) ...[
        LfCartao(
          titulo: 'Quem está na trilha',
          icone: Icons.group_outlined,
          semPadding: true,
          filho: Column(children: [
            for (final (i, a) in andamento.indexed) ...[
              if (i > 0) const LfRegra(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(children: [
                  LfAvatar(nome: a.nome, tamanho: 32),
                  const SizedBox(width: 10),
                  Expanded(child: Text(a.nome, style: LfTexto.forte)),
                  LfSelo(
                    texto: a.atrasado ? 'Atrasado · ${a.feitas} de ${a.total}' : '${a.feitas} de ${a.total}',
                    cor: a.atrasado ? LfCores.erroTexto : LfCores.texto2,
                  ),
                ]),
              ),
            ],
          ]),
        ),
        const SizedBox(height: 16),
        LfBotao(rotulo: 'Novo conteúdo', icone: Icons.add, expandir: true, aoTocar: () => context.go('/biblioteca/novo')),
        const SizedBox(height: 8),
        LfBotao.contorno(rotulo: 'Editar trilha', icone: Icons.route_outlined, expandir: true, aoTocar: () => context.go('/biblioteca/trilha')),
      ] else
        BibliotecaNota(
          texto: selo
              ? 'Você fechou as etapas obrigatórias e ganhou o selo "Integração concluída". O RH foi avisado.'
              : 'Ao fechar as etapas obrigatórias você ganha o selo "Integração concluída" e o RH é avisado.',
          icone: Icons.workspace_premium_outlined,
          aviso: false,
        ),
    ]);

    return LfPagina(filhos: [
      BibliotecaTrilha(folha: 'Meu progresso', voltar: () => context.go('/biblioteca')),
      const SizedBox(height: 10),
      LfCabecalhoTela(
        titulo: 'Meu progresso',
        descricao: 'A trilha de integração, etapa por etapa',
        acoes: [if (gestao) LfBotao(rotulo: 'Novo conteúdo', icone: Icons.add, aoTocar: () => context.go('/biblioteca/novo'))],
      ),
      const SizedBox(height: LfMedidas.e14),
      LfHeroi(
        cor: LfCores.primaria,
        icone: selo ? Icons.workspace_premium_outlined : Icons.route_outlined,
        etiqueta: selo ? 'Integração concluída' : 'Trilha de integração',
        titulo: '$feitasObrig de ${Fmt.plural(obrigatorias.length, 'etapa obrigatória feita', 'etapas obrigatórias feitas')}',
        texto: selo
            ? 'Você fechou a trilha obrigatória.'
            : (proxima == null ? 'Nenhuma etapa obrigatória pendente.' : 'Próxima: ${proxima.conteudo.titulo} · ${prazoTexto(proxima.etapa).toLowerCase()}'),
      ),
      const SizedBox(height: LfMedidas.e16),
      LfLayoutLateral(principal: principal, lateral: lateral, larguraLateral: 380),
    ]);
  }
}

class _EtapaLinha extends StatelessWidget {
  const _EtapaLinha({required this.posicao, required this.conteudo, required this.obrigatoria, required this.detalhe});

  final int posicao;
  final ConteudoBiblioteca conteudo;
  final bool obrigatoria;
  final String detalhe;

  @override
  Widget build(BuildContext context) {
    final feito = conteudo.progresso >= 1;
    final quiz = conteudo.tipo == TipoConteudoBiblioteca.quiz;
    return Row(children: [
      Icon(feito ? Icons.check_circle : conteudo.tipo.iconeTipo, color: feito ? LfCores.ok : LfCores.primaria, size: 24),
      const SizedBox(width: 12),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('$posicao. ${conteudo.titulo}', style: LfTexto.forte),
          Text(detalhe, style: LfTexto.rotulo),
        ]),
      ),
      if (feito)
        const LfSelo(texto: 'Concluído', cor: LfCores.okTexto)
      else if (quiz)
        LfBotao(rotulo: 'Fazer o quiz', pequeno: true, aoTocar: () => abrirConteudo(context, conteudo))
      else
        LfBotao.contorno(rotulo: 'Abrir', pequeno: true, aoTocar: () => abrirConteudo(context, conteudo)),
      if (!obrigatoria && !feito) ...[const SizedBox(width: 8), const LfSelo(texto: 'Opcional')],
    ]);
  }
}
