import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../dados/exemplos.dart';
import '../acesso/modulo.dart';
import '../design_system/lf.dart';
import '../sessao/sessao.dart';

/// Busca global do lote 1: pessoas (Diretório) e comunicados.
void abrirBuscaGlobal(BuildContext context) {
  final router = GoRouter.of(context);
  showDialog<void>(
    context: context,
    barrierColor: LfCores.barreira,
    builder: (ctx) => Dialog(
      alignment: Alignment.topCenter,
      insetPadding: const EdgeInsets.fromLTRB(16, 80, 16, 16),
      backgroundColor: LfCores.superficie,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(LfMedidas.cantoModal)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 520),
        child: _Busca(aoAbrir: (caminho) {
          Navigator.of(ctx).pop();
          router.go(caminho);
        }),
      ),
    ),
  );
}

class _Busca extends StatefulWidget {
  const _Busca({required this.aoAbrir});

  final ValueChanged<String> aoAbrir;

  @override
  State<_Busca> createState() => _BuscaState();
}

class _BuscaState extends State<_Busca> {
  String _termo = '';

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final t = _termo.trim().toLowerCase();
    final pessoas = !s.liberado(Modulo.diretorio) || t.isEmpty
        ? const []
        : s.pessoas.where((p) => '${p.nome} ${p.cargo} ${p.departamento} ${p.ramal}'.toLowerCase().contains(t)).take(6).toList();
    final comunicados = !s.liberado(Modulo.comunicacao) || t.isEmpty
        ? const []
        : s.comunicados.where((c) => '${c.titulo} ${c.resumo}'.toLowerCase().contains(t)).take(5).toList();
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            autofocus: true,
            onChanged: (v) => setState(() => _termo = v),
            style: LfTexto.corpo,
            decoration: const InputDecoration(
              hintText: 'Nome, cargo, ramal ou assunto do comunicado',
              prefixIcon: Icon(Icons.search, size: 18, color: LfCores.textoFraco),
            ),
          ),
        ),
        const LfRegra(),
        Flexible(
          child: t.isEmpty
              ? const LfVazio(icone: Icons.search, titulo: 'O que você procura?', texto: 'Digite para buscar pessoas e comunicados.')
              : pessoas.isEmpty && comunicados.isEmpty
                  ? LfVazio(icone: Icons.search_off, titulo: 'Nada encontrado', texto: 'Nenhuma pessoa ou comunicado com "$_termo".')
                  : ListView(
                      shrinkWrap: true,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      children: [
                        if (pessoas.isNotEmpty) const _Titulo('Pessoas'),
                        for (final p in pessoas)
                          _Linha(
                            inicio: LfAvatar(nome: p.nome, tamanho: 28),
                            titulo: p.nome,
                            sub: '${p.cargo} · ${p.departamento} · ramal ${p.ramal}',
                            aoTocar: () => widget.aoAbrir('/diretorio/${p.id}'),
                          ),
                        if (comunicados.isNotEmpty) const _Titulo('Comunicados'),
                        for (final c in comunicados)
                          _Linha(
                            inicio: const Icon(Icons.campaign_outlined, size: 20, color: LfCores.primaria),
                            titulo: c.titulo,
                            sub: c.categoria.rotulo,
                            aoTocar: () => widget.aoAbrir('/comunicacao/${c.id}'),
                          ),
                      ],
                    ),
        ),
      ],
    );
  }
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto);
  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
        child: Text(texto.toUpperCase(), style: LfTexto.legenda.copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.6)),
      );
}

class _Linha extends StatelessWidget {
  const _Linha({required this.inicio, required this.titulo, required this.sub, required this.aoTocar});

  final Widget inicio;
  final String titulo;
  final String sub;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: aoTocar,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              SizedBox(width: 28, child: Center(child: inicio)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titulo, style: LfTexto.forte, overflow: TextOverflow.ellipsis),
                    Text(sub, style: LfTexto.rotulo, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

/// Notificações de todos os produtos, com a etiqueta do produto de origem.
void abrirNotificacoes(BuildContext context) {
  final s = context.sessao;
  final router = GoRouter.of(context);
  final lista = Exemplos.notificacoes(s.empresa, s.perfil).where((n) {
    if (n.caminho.startsWith('/comunicacao') && !s.liberado(Modulo.comunicacao)) return false;
    if (n.caminho.startsWith('/aniversariantes') && !s.liberado(Modulo.aniversariantes)) return false;
    if (n.caminho.startsWith('/diretorio') && !s.liberado(Modulo.diretorio)) return false;
    return true;
  }).toList();
  showDialog<void>(
    context: context,
    barrierColor: LfCores.barreiraLeve,
    builder: (ctx) => Dialog(
      alignment: Alignment.topRight,
      insetPadding: const EdgeInsets.fromLTRB(16, 104, 16, 16),
      backgroundColor: LfCores.superficie,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(LfMedidas.cantoModal)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Text('Notificações', style: LfTexto.tituloCartao),
            ),
            const LfRegra(),
            for (final n in lista)
              InkWell(
                onTap: () {
                  Navigator.of(ctx).pop();
                  router.go(n.caminho);
                },
                child: Container(
                  color: n.lida ? null : LfCores.primaria50.withValues(alpha: 0.5),
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.only(top: 6, right: 10),
                        decoration: BoxDecoration(color: n.lida ? Colors.transparent : LfCores.secundaria, shape: BoxShape.circle),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(n.titulo, style: LfTexto.corpo.copyWith(fontWeight: n.lida ? FontWeight.w400 : FontWeight.w600)),
                            const SizedBox(height: 4),
                            Row(children: [
                              LfEtiqueta(rotulo: n.produto.rotulo),
                              const SizedBox(width: 8),
                              Text(n.quando, style: LfTexto.legenda),
                            ]),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
