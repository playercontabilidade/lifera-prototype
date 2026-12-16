import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/acesso/modulo.dart';
import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../core/util/formatos.dart';
import '../../../dados/modelos.dart';
import 'biblioteca_pecas.dart';

/// Biblioteca (F10): trilha de integração, grade de conteúdos e quiz de exemplo.
class BibliotecaTela extends StatefulWidget {
  const BibliotecaTela({super.key});

  @override
  State<BibliotecaTela> createState() => _BibliotecaTelaState();
}

class _BibliotecaTelaState extends State<BibliotecaTela> {
  String? _cat;
  String _busca = '';

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final gestao = s.perfil == Perfil.rh || s.perfil == Perfil.admin;
    final todos = s.conteudosBiblioteca();
    final cats = <String>{for (final c in todos) c.categoria}.toList()..sort();
    final lista = todos.where((c) {
      if (_cat != null && c.categoria != _cat) return false;
      if (_busca.isNotEmpty && !c.titulo.toLowerCase().contains(_busca.toLowerCase())) return false;
      return true;
    }).toList();
    final trilha = [for (final x in s.trilhaCompleta()) x.conteudo];
    final feitas = trilha.where((c) => c.progresso >= 1).length;
    final atual = trilha.firstWhere((c) => c.progresso < 1, orElse: () => trilha.last);
    final andamento = s.andamentoTrilha();
    final concluiuTrilha = andamento.where((a) => a.feitas >= a.total).length;
    final selo = s.temSeloIntegracao;

    final grade = LfGrade(
      larguraMinima: 260,
      filhos: [for (final x in lista) _CartaoConteudo(c: x)],
    );

    final lateral = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LfCartao(
        titulo: 'Sua trilha de integração',
        descricao: '$feitas de ${trilha.length} etapas',
        icone: Icons.route_outlined,
        filho: Column(children: [
          for (var i = 0; i < trilha.length; i++)
            Padding(
              padding: EdgeInsets.only(bottom: i < trilha.length - 1 ? 14 : 0),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Column(children: [
                  Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: trilha[i].progresso >= 1
                          ? LfCores.secundaria
                          : (trilha[i] == atual ? LfCores.primaria : LfCores.superficie),
                      border: Border.all(
                        color: trilha[i].progresso >= 1
                            ? LfCores.secundaria
                            : (trilha[i] == atual ? LfCores.primaria : LfCores.bordaForte),
                        width: 1.5,
                      ),
                    ),
                    child: trilha[i].progresso >= 1
                        ? const Icon(Icons.check, size: 14, color: Colors.white)
                        : Text(
                            '${i + 1}',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: trilha[i] == atual ? Colors.white : LfCores.texto2),
                          ),
                  ),
                  if (i < trilha.length - 1)
                    Container(
                      width: 2,
                      height: 36,
                      color: trilha[i].progresso >= 1 ? LfCores.secundaria200 : LfCores.regra,
                    ),
                ]),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(
                      trilha[i].titulo,
                      style: LfTexto.forte.copyWith(
                        fontWeight: trilha[i] == atual ? FontWeight.w700 : FontWeight.w500,
                        color: trilha[i].progresso >= 1 ? LfCores.texto2 : LfCores.texto,
                      ),
                    ),
                    Text(
                      trilha[i] == atual ? 'Você parou aqui · ${trilha[i].info}' : trilha[i].info,
                      style: LfTexto.legenda.copyWith(color: trilha[i] == atual ? LfCores.primaria : LfCores.texto2),
                    ),
                  ]),
                ),
              ]),
            ),
        ]),
      ),
      if (gestao) ...[
        const SizedBox(height: 16),
        LfCartao(
          titulo: 'Novos colaboradores',
          descricao: 'Andamento da trilha',
          icone: Icons.group_add_outlined,
          destaque: LfCores.aviso,
          filho: Column(children: [
            for (final a in andamento)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(children: [
                  SizedBox(width: 120, child: Text(a.nome, style: LfTexto.corpo, overflow: TextOverflow.ellipsis)),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: a.total == 0 ? 0 : a.feitas / a.total,
                        minHeight: 8,
                        backgroundColor: LfCores.regra,
                        valueColor: AlwaysStoppedAnimation(a.feitas >= a.total ? LfCores.secundaria : (a.atrasado ? LfCores.erro : LfCores.primaria2)),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 40,
                    child: Text(
                      '${a.feitas}/${a.total}',
                      textAlign: TextAlign.right,
                      style: LfTexto.rotulo.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                ]),
              ),
          ]),
        ),
      ],
    ]);

    return LfPagina(filhos: [
      LfCabecalhoTela(
        titulo: 'Biblioteca',
        descricao: 'Vídeos, materiais e a trilha de quem está chegando',
        acoes: [
          LfBotao.contorno(rotulo: 'Meu progresso', icone: Icons.route_outlined, aoTocar: () => context.go('/biblioteca/progresso')),
          if (gestao) LfBotao(rotulo: 'Novo conteúdo', icone: Icons.add, aoTocar: () => context.go('/biblioteca/novo')),
        ],
      ),
      const SizedBox(height: LfMedidas.e14),
      LfHeroi(
        cor: LfCores.primaria,
        icone: selo ? Icons.workspace_premium_outlined : Icons.route_outlined,
        etiqueta: selo ? 'Integração concluída' : 'Trilha de integração',
        titulo: gestao
            ? '$concluiuTrilha de ${andamento.length} novos colaboradores concluiu a trilha'
            : (selo ? 'Parabéns, ${s.eu.primeiroNome}! Trilha concluída' : 'Bem-vindo(a), ${s.eu.primeiroNome}! Faltam ${Fmt.plural(trilha.length - feitas, 'etapa', 'etapas')}'),
        texto: gestao
            ? 'São ${trilha.length} etapas, em ordem, com um quiz no fim. Abaixo, o seu progresso de exemplo; ao lado, o de cada pessoa nova.'
            : 'Assista na ordem. No fim tem um quiz rápido e você recebe o selo de integração concluída.',
        rodape: SizedBox(
          width: 360,
          child: Row(children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: feitas / trilha.length,
                  minHeight: 8,
                  backgroundColor: LfCores.sobreCapaFaixa,
                  valueColor: const AlwaysStoppedAnimation(Colors.white),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text('$feitas de ${trilha.length}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Colors.white)),
          ]),
        ),
        acao: gestao
            ? LfBotao.claro(rotulo: 'Editar trilha', icone: Icons.edit_outlined, aoTocar: () => context.go('/biblioteca/trilha'))
            : ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 260),
                child: LfBotao.claro(
                  rotulo: selo ? 'Rever a trilha' : 'Continuar: ${atual.titulo}',
                  icone: Icons.play_arrow_rounded,
                  aoTocar: () => selo ? context.go('/biblioteca/progresso') : abrirConteudo(context, atual),
                ),
              ),
      ),
      const SizedBox(height: LfMedidas.e16),
      LfAbas<String?>(
        abas: [
          LfAba(null, 'Todos', contagem: todos.length),
          for (final c in cats) LfAba(c, c, contagem: todos.where((x) => x.categoria == c).length),
        ],
        selecionada: _cat,
        aoTrocar: (v) => setState(() => _cat = v),
        direita: LfBusca(
          dica: 'Buscar conteúdo',
          largura: 220,
          compacta: true,
          aoMudar: (t) => setState(() => _busca = t),
        ),
      ),
      const SizedBox(height: LfMedidas.e16),
      LfLayoutLateral(principal: grade, lateral: lateral, larguraLateral: 360),
    ]);
  }
}

class _CartaoConteudo extends StatefulWidget {
  const _CartaoConteudo({required this.c});
  final ConteudoBiblioteca c;

  @override
  State<_CartaoConteudo> createState() => _CartaoConteudoState();
}

class _CartaoConteudoState extends State<_CartaoConteudo> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    final (tipoTexto, tipoIcone) = switch (c.tipo) {
      TipoConteudoBiblioteca.video => ('Vídeo', Icons.play_circle_outline),
      TipoConteudoBiblioteca.documento => ('Documento', Icons.description_outlined),
      TipoConteudoBiblioteca.quiz => ('Quiz', Icons.quiz_outlined),
    };
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: () => abrirConteudo(context, c),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: LfCores.superficie,
            borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
            border: Border.all(color: _hover ? LfCores.bordaForte : LfCores.borda),
            boxShadow: _hover ? const [BoxShadow(color: LfCores.sombra, blurRadius: 12, offset: Offset(0, 4))] : null,
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Container(
                color: c.cor,
                child: Stack(children: [
                  Positioned(right: -16, bottom: -24, child: Icon(c.icone, size: 110, color: LfCores.sobreCapaIcone)),
                  Center(
                    child: c.tipo == TipoConteudoBiblioteca.video
                        ? Container(
                            width: 44,
                            height: 44,
                            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                            child: Icon(Icons.play_arrow_rounded, size: 30, color: c.cor),
                          )
                        : Icon(c.icone, size: 38, color: Colors.white),
                  ),
                  Positioned(
                    right: 8,
                    bottom: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.45), borderRadius: BorderRadius.circular(4)),
                      child: Text(c.info, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white)),
                    ),
                  ),
                  if (c.etapaTrilha != null)
                    Positioned(
                      left: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: LfCores.sobreCapaEtiqueta, borderRadius: BorderRadius.circular(4)),
                        child: Text('TRILHA · ${c.etapaTrilha}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.5, color: Colors.white)),
                      ),
                    ),
                ]),
              ),
            ),
            if (c.progresso > 0 && c.progresso < 1)
              LinearProgressIndicator(value: c.progresso, minHeight: 3, backgroundColor: LfCores.regra, valueColor: const AlwaysStoppedAnimation(LfCores.primaria)),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Icon(tipoIcone, size: 14, color: LfCores.texto2),
                  const SizedBox(width: 4),
                  Flexible(child: Text('$tipoTexto · ${c.categoria}', style: LfTexto.legenda, maxLines: 1, overflow: TextOverflow.ellipsis)),
                ]),
                const SizedBox(height: 4),
                Text(c.titulo, style: LfTexto.forte, maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 8),
                if (c.progresso >= 1)
                  const LfSelo(icone: Icons.check, texto: 'Concluído', cor: LfCores.okTexto, fundo: LfCores.secundaria50)
                else if (c.progresso > 0)
                  LfSelo(texto: '${(c.progresso * 100).round()}% assistido', cor: LfCores.primaria, fundo: LfCores.primaria50)
                else
                  LfSelo(texto: c.tipo == TipoConteudoBiblioteca.quiz ? 'Fazer quiz' : 'Não iniciado'),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
