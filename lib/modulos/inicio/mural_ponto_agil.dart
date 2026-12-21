import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/design_system/lf.dart';

class _Aviso {
  const _Aviso(this.etiqueta, this.titulo, this.texto, this.acao, this.icone);
  final String etiqueta;
  final String titulo;
  final String texto;
  final String acao;
  final IconData icone;
}

const _avisos = [
  _Aviso(
    'Treinamento',
    'Fechamento de ponto em 20 minutos',
    'Aula ao vivo com a equipe de suporte da Ponto Ágil: espelho, inconsistências e assinatura em lote.',
    'Ver data e inscrever-se',
    Icons.school_outlined,
  ),
  _Aviso(
    'Novo recurso',
    'Escala mensal montada no próprio sistema',
    'Monte, copie e publique a escala do mês com a conferência de descanso e de limite de horas.',
    'Conhecer o recurso',
    Icons.auto_awesome_outlined,
  ),
  _Aviso(
    'Legislação',
    'Atualização sobre registro de ponto',
    'Resumo do que muda para o cliente e o que o Lifera já faz por você.',
    'Ler o resumo',
    Icons.gavel_outlined,
  ),
];

/// Novidades do Ponto Ágil: a Ponto Ágil publica; o cliente só lê. Sem botão de fechar.
class MuralPontoAgil extends StatefulWidget {
  const MuralPontoAgil({super.key, this.rotacionar = true});
  final bool rotacionar;

  @override
  State<MuralPontoAgil> createState() => _MuralPontoAgilState();
}

class _MuralPontoAgilState extends State<MuralPontoAgil> {
  final _pagina = PageController();
  Timer? _t;
  int _i = 0;
  bool _pausa = false;

  static const _fundos = [
    [LfCores.moldura, LfCores.primaria],
    [LfCores.primaria, LfCores.primaria2],
    [LfCores.moldura, LfCores.moldura2],
  ];

  bool get _semAnimacao => MediaQuery.disableAnimationsOf(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _t?.cancel();
    _t = null;
    if (widget.rotacionar && !_semAnimacao) {
      _t = Timer.periodic(const Duration(seconds: 6), (_) {
        if (!_pausa && mounted) _ir(1);
      });
    }
  }

  @override
  void dispose() {
    _t?.cancel();
    _pagina.dispose();
    super.dispose();
  }

  void _ir(int d) {
    if (!_pagina.hasClients) return;
    final n = _avisos.length;
    final destino = ((_i + d) % n + n) % n;
    if (_semAnimacao) {
      _pagina.jumpToPage(destino);
    } else {
      _pagina.animateToPage(
        destino,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Widget _slide(int k, bool estreito) {
    final a = _avisos[k];
    final tons = _fundos[k % _fundos.length];
    return Container(
      padding: EdgeInsets.fromLTRB(estreito ? 16 : 28, 18, estreito ? 16 : 28, 44),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: tons,
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      child: Stack(
        children: [
          if (!estreito)
            Positioned(
              right: 8,
              top: 0,
              bottom: 0,
              child: Center(
                child: Container(
                  width: 112,
                  height: 112,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: LfCores.sobreCapaIcone,
                  ),
                  child: Icon(a.icone, color: LfCores.sobreCapaTexto, size: 52),
                ),
              ),
            ),
          Padding(
            padding: EdgeInsets.only(right: estreito ? 0 : 140),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: LfCores.sobreCapaEtiqueta,
                    borderRadius: BorderRadius.circular(LfMedidas.cantoEtiqueta),
                  ),
                  child: Text(
                    'NOVIDADES DO PONTO ÁGIL · ${a.etiqueta.toUpperCase()}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: LfTexto.legenda.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: LfCores.sobreCapaTexto,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  a.titulo,
                  maxLines: estreito ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
                  style: LfTexto.tituloTela.copyWith(
                    fontSize: 22,
                    color: LfCores.sobreCapaTexto,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  a.texto,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: LfTexto.corpo.copyWith(color: LfCores.sobreCapaTexto2),
                ),
                const Spacer(),
                Align(
                  alignment: Alignment.centerLeft,
                  child: LfBotao.claro(
                    rotulo: a.acao,
                    icone: Icons.arrow_forward,
                    iconeDireita: true,
                    pequeno: true,
                    aoTocar: () {},
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final estreito = MediaQuery.sizeOf(context).width < 640;
    return MouseRegion(
      onEnter: (_) => _pausa = true,
      onExit: (_) => _pausa = false,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
        child: SizedBox(
          height: estreito ? 290 : 212,
          child: Stack(
            children: [
              PageView.builder(
                controller: _pagina,
                itemCount: _avisos.length,
                onPageChanged: (k) => setState(() => _i = k),
                itemBuilder: (context, k) => _slide(k, estreito),
              ),
              Positioned(
                right: 12,
                bottom: 8,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var k = 0; k < _avisos.length; k++)
                      GestureDetector(
                        onTap: () {
                          if (_semAnimacao) {
                            _pagina.jumpToPage(k);
                          } else {
                            _pagina.animateToPage(
                              k,
                              duration: const Duration(milliseconds: 350),
                              curve: Curves.easeOut,
                            );
                          }
                        },
                        child: AnimatedContainer(
                          duration: _semAnimacao ? Duration.zero : const Duration(milliseconds: 250),
                          width: k == _i ? 22 : 8,
                          height: 8,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            color: k == _i ? LfCores.superficie : LfCores.sobreCapaPontoInativo,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    const SizedBox(width: 6),
                    _SetaMural(
                      icone: Icons.chevron_left,
                      dica: 'Aviso anterior',
                      aoTocar: () => _ir(-1),
                    ),
                    _SetaMural(
                      icone: Icons.chevron_right,
                      dica: 'Próximo aviso',
                      aoTocar: () => _ir(1),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SetaMural extends StatelessWidget {
  const _SetaMural({
    required this.icone,
    required this.dica,
    required this.aoTocar,
  });
  final IconData icone;
  final String dica;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: dica,
        child: Semantics(
          button: true,
          label: dica,
          child: InkWell(
            onTap: aoTocar,
            borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
            child: SizedBox(
              width: 32,
              height: 32,
              child: Icon(icone, color: LfCores.superficie, size: 20),
            ),
          ),
        ),
      );
}
