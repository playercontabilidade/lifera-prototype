import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/acesso/modulo.dart';
import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../core/util/formatos.dart';
import '../../../dados/capa.dart';
import '../../../dados/modelos.dart';

/// Comunicado v2 (F9): herói na cor da categoria + painel de confirmação.
class ComunicadoTela extends StatelessWidget {
  const ComunicadoTela({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final c = s.comunicado(id);
    final visivel = c != null && (s.comunicados.any((item) => item.id == c.id) || s.comunicadosArquivados.any((item) => item.id == c.id));
    if (c == null || !visivel) {
      return LfPagina(filhos: [
        LfVazio(
          titulo: 'Comunicado não encontrado',
          acao: LfBotao.contorno(rotulo: 'Voltar', aoTocar: () => context.go('/comunicacao')),
        ),
      ]);
    }

    final (cor, icone) = lfCapaDe(c.categoria);
    final autor = s.pessoa(c.autorId);
    final gestao = s.perfil != Perfil.colaborador;
    final confirmou = s.confirmou(c);

    final texto = Container(
      decoration: BoxDecoration(
        color: LfCores.superficie,
        borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
        border: Border.all(color: LfCores.borda),
      ),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          if (autor != null) LfAvatar(id: autor.id, nome: autor.nome, tamanho: 36),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(autor?.nome ?? 'RH', style: LfTexto.forte),
              Text('${autor?.cargo ?? ''} · ${Fmt.quando(c.publicadoEm)}', style: LfTexto.rotulo),
            ]),
          ),
        ]),
        const SizedBox(height: 18),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: LfMedidas.leitura),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(c.resumo, style: LfTexto.corpo.copyWith(fontSize: 16, fontWeight: FontWeight.w500, height: 1.55)),
            const SizedBox(height: 14),
            for (final par in c.conteudo.split('\n\n')) ...[
              Text(par, style: LfTexto.corpo.copyWith(fontSize: 15, height: 1.7)),
              const SizedBox(height: 12),
            ],
          ]),
        ),
        if (c.exigeConfirmacao) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: confirmou ? LfCores.secundaria50 : LfCores.primaria50,
              borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
            ),
            child: Row(children: [
              Icon(
                confirmou ? Icons.check_circle : Icons.mark_email_unread_outlined,
                color: confirmou ? LfCores.secundaria : LfCores.primaria,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  confirmou
                      ? 'Você confirmou a leitura ${s.leitura(c.id) == null ? '' : Fmt.quando(s.leitura(c.id)!)}'
                      : 'O RH pediu que você confirme que leu este comunicado.',
                  style: LfTexto.forte.copyWith(fontWeight: FontWeight.w500),
                ),
              ),
              if (!confirmou)
                LfBotao(rotulo: 'Li e entendi', icone: Icons.check, aoTocar: () {
                  s.confirmarLeitura(c.id);
                  lfAviso(context, 'Leitura confirmada');
                }),
            ]),
          ),
        ],
      ]),
    );

    final lateral = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (gestao && c.exigeConfirmacao) ...[
        _Confirmacoes(c: c),
        const SizedBox(height: 16),
      ],
      LfCartao(
        titulo: 'Sobre este comunicado',
        icone: Icons.info_outline,
        filho: Column(children: [
          LfLinhaDado(icone: Icons.groups_outlined, rotulo: 'Público', valor: c.publico.rotulo),
          const LfRegra(),
          LfLinhaDado(
            icone: Icons.event_outlined,
            rotulo: 'Publicado em',
            valor: '${Fmt.data(c.publicadoEm)} às ${Fmt.hora(c.publicadoEm)}',
          ),
          const LfRegra(),
          LfLinhaDado(icone: Icons.label_outline, rotulo: 'Categoria', valor: c.categoria.rotulo),
        ]),
      ),
    ]);

    return LfPagina(filhos: [
      _Trilha(atual: c.categoria.rotulo),
      const SizedBox(height: LfMedidas.e14),
      LfHeroi(
        cor: cor,
        icone: icone,
        etiqueta: [c.categoria.rotulo, if (c.fixado) 'fixado', if (c.editado) 'editado', if (s.arquivado(c.id)) 'arquivado'].join(' · '),
        titulo: c.titulo,
        rodape: Wrap(spacing: 8, runSpacing: 6, children: [
          if (c.exigeConfirmacao) const _SeloCapa(icone: Icons.task_alt, texto: 'Pede confirmação de leitura'),
          _SeloCapa(icone: Icons.groups_outlined, texto: c.publico.rotulo),
        ]),
      ),
      const SizedBox(height: LfMedidas.e16),
      LfLayoutLateral(principal: texto, lateral: lateral, larguraLateral: 340),
    ]);
  }
}

class _Trilha extends StatelessWidget {
  const _Trilha({required this.atual});
  final String atual;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: () => context.go('/comunicacao'),
        child: Row(children: [
          const Icon(Icons.arrow_back, size: 16, color: LfCores.primaria),
          const SizedBox(width: 6),
          Text('Comunicação interna', style: LfTexto.forte.copyWith(color: LfCores.primaria)),
          const Icon(Icons.chevron_right, size: 16, color: LfCores.textoFraco),
          Text(atual, style: LfTexto.rotulo),
        ]),
      );
}

class _SeloCapa extends StatelessWidget {
  const _SeloCapa({required this.icone, required this.texto});
  final IconData icone;
  final String texto;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: LfCores.sobreCapaFaixa,
          borderRadius: BorderRadius.circular(LfMedidas.cantoEtiqueta),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icone, size: 14, color: Colors.white),
          const SizedBox(width: 5),
          Text(texto, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
        ]),
      );
}

class _Confirmacoes extends StatelessWidget {
  const _Confirmacoes({required this.c});
  final Comunicado c;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final publico = s.audiencia(c);
    final ok = s.confirmaram(c);
    final faltam = publico.where((p) => !ok.contains(p.id)).toList();
    final pct = publico.isEmpty ? 0.0 : ok.length / publico.length;
    return LfCartao(
      titulo: 'Confirmação de leitura',
      icone: Icons.task_alt,
      destaque: LfCores.aviso,
      filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          SizedBox(
            width: 64,
            height: 64,
            child: Stack(alignment: Alignment.center, children: [
              SizedBox.expand(
                child: CircularProgressIndicator(
                  value: pct,
                  strokeWidth: 7,
                  backgroundColor: LfCores.regra,
                  valueColor: const AlwaysStoppedAnimation(LfCores.secundaria),
                  strokeCap: StrokeCap.round,
                ),
              ),
              Text('${(pct * 100).round()}%', style: LfTexto.forte),
            ]),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${ok.length} de ${publico.length} confirmaram', style: LfTexto.tituloCartao),
              Text('Faltam ${faltam.length} pessoas', style: LfTexto.rotulo),
            ]),
          ),
        ]),
        const SizedBox(height: 14),
        const LfTituloGrupo('Ainda não leram'),
        for (final p in faltam.take(5))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(children: [
              LfAvatar(id: p.id, nome: p.nome, tamanho: 28),
              const SizedBox(width: 10),
              Expanded(child: Text(p.nome, style: LfTexto.corpo, overflow: TextOverflow.ellipsis)),
              Text(p.departamento, style: LfTexto.legenda),
            ]),
          ),
        if (faltam.length > 5)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text('e mais ${faltam.length - 5}', style: LfTexto.rotulo),
          ),
        const SizedBox(height: 12),
        LfBotao.contorno(
          rotulo: 'Lembrar quem falta',
          icone: Icons.notifications_active_outlined,
          expandir: true,
          aoTocar: () => lfAviso(context, 'Lembrete enviado para ${faltam.length} pessoas'),
        ),
      ]),
    );
  }
}
