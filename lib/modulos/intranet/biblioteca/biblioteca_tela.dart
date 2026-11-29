import 'package:flutter/material.dart';

import '../../../core/acesso/modulo.dart';
import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../dados/exemplos.dart';
import '../../../dados/modelos.dart';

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
    final todos = Exemplos.conteudos(s.empresa);
    final cats = <String>{for (final c in todos) c.categoria}.toList()..sort();
    final lista = todos.where((c) {
      if (_cat != null && c.categoria != _cat) return false;
      if (_busca.isNotEmpty && !c.titulo.toLowerCase().contains(_busca.toLowerCase())) return false;
      return true;
    }).toList();
    final trilha = Exemplos.trilha(s.empresa);
    final feitas = trilha.where((c) => c.progresso >= 1).length;
    final atual = trilha.firstWhere((c) => c.progresso < 1, orElse: () => trilha.last);
    final concluiuTrilha = Exemplos.andamentoNovosColaboradores.where((a) => a.etapasFeitas >= trilha.length).length;

    final grade = LayoutBuilder(builder: (context, c) {
      final colunas = c.maxWidth >= 760 ? 3 : c.maxWidth >= 460 ? 2 : 1;
      final largura = (c.maxWidth - 12 * (colunas - 1)) / colunas;
      return Wrap(spacing: 12, runSpacing: 12, children: [
        for (final x in lista) SizedBox(width: largura, child: _CartaoConteudo(c: x)),
      ]);
    });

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
            for (final a in Exemplos.andamentoNovosColaboradores)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(children: [
                  SizedBox(width: 120, child: Text(a.nome, style: LfTexto.corpo, overflow: TextOverflow.ellipsis)),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: a.etapasFeitas / trilha.length,
                        minHeight: 8,
                        backgroundColor: LfCores.regra,
                        valueColor: AlwaysStoppedAnimation(a.etapasFeitas >= trilha.length ? LfCores.secundaria : LfCores.primaria2),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 40,
                    child: Text(
                      '${a.etapasFeitas}/${trilha.length}',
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
        acoes: [if (gestao) LfBotao(rotulo: 'Novo conteúdo', icone: Icons.add, aoTocar: () => lfAviso(context, 'Em breve no Lifera'))],
      ),
      const SizedBox(height: LfMedidas.e14),
      LfHeroi(
        cor: LfCores.primaria,
        icone: Icons.route_outlined,
        etiqueta: 'Trilha de integração',
        titulo: gestao
            ? '$concluiuTrilha de ${Exemplos.andamentoNovosColaboradores.length} novos colaboradores concluiu a trilha'
            : 'Bem-vindo(a), ${s.eu.primeiroNome}! Faltam ${trilha.length - feitas} etapas',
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
            ? LfBotao.claro(rotulo: 'Editar trilha', icone: Icons.edit_outlined, aoTocar: () => lfAviso(context, 'Em breve no Lifera'))
            : LfBotao.claro(rotulo: 'Continuar: ${atual.titulo}', icone: Icons.play_arrow_rounded, aoTocar: () => lfAviso(context, 'Abrindo ${atual.titulo}')),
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
        onTap: c.tipo == TipoConteudoBiblioteca.quiz ? () => _abrirQuiz(context) : () => lfAviso(context, 'Abrindo ${c.titulo}'),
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
                  Text('$tipoTexto · ${c.categoria}', style: LfTexto.legenda),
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

void _abrirQuiz(BuildContext context) {
  lfAbrirModal<void>(context, titulo: 'Quiz: segurança no trabalho', soFechar: true, corpo: const SizedBox(width: 460, child: _QuizSeguranca()));
}

class _QuizSeguranca extends StatefulWidget {
  const _QuizSeguranca();

  @override
  State<_QuizSeguranca> createState() => _QuizSegurancaState();
}

class _QuizSegurancaState extends State<_QuizSeguranca> {
  int? _r;
  static const _opcoes = ['Só quando o supervisor estiver olhando', 'Sempre que estiver na área da obra', 'Só em trabalho em altura'];
  static const _certa = 1;

  @override
  Widget build(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Text('Pergunta 1 de 5', style: LfTexto.rotulo),
          const Spacer(),
          SizedBox(
            width: 120,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: const LinearProgressIndicator(value: 0.2, minHeight: 6, backgroundColor: LfCores.regra, valueColor: AlwaysStoppedAnimation(LfCores.primaria)),
            ),
          ),
        ]),
        const SizedBox(height: 12),
        const Text('Quando o capacete é obrigatório?', style: LfTexto.tituloCartao),
        const SizedBox(height: 12),
        for (var k = 0; k < _opcoes.length; k++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              onTap: _r == null ? () => setState(() => _r = k) : null,
              borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _r == null
                      ? LfCores.superficie
                      : (k == _certa ? LfCores.secundaria50 : (k == _r ? LfCores.humorRuimFundo : LfCores.superficie)),
                  border: Border.all(
                    color: _r == null ? LfCores.borda : (k == _certa ? LfCores.secundaria : (k == _r ? LfCores.erro : LfCores.borda)),
                  ),
                  borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
                ),
                child: Row(children: [
                  Expanded(child: Text(_opcoes[k], style: LfTexto.corpo)),
                  if (_r != null && k == _certa) const Icon(Icons.check_circle, color: LfCores.secundaria, size: 18),
                  if (_r != null && k == _r && k != _certa) const Icon(Icons.cancel, color: LfCores.erro, size: 18),
                ]),
              ),
            ),
          ),
        if (_r != null) ...[
          const SizedBox(height: 4),
          Text(
            _r == _certa ? 'Isso! Na área da obra o capacete é sempre obrigatório.' : 'Quase. Na área da obra o capacete é sempre obrigatório, com ou sem supervisor.',
            style: LfTexto.corpo2,
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: LfBotao(rotulo: 'Próxima pergunta', icone: Icons.arrow_forward, iconeDireita: true, aoTocar: () => setState(() => _r = null)),
          ),
        ],
      ]);
}