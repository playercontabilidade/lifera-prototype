import 'package:flutter/material.dart';

import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../dados/modelos.dart';

/// V9 · "Denunciar publicação": motivo + explicação opcional. Quem postou não vê quem denunciou.
Future<void> abrirDenunciaModal(BuildContext context, String postId) {
  final s = context.sessao;
  var motivo = motivosDenuncia.first;
  final explicacao = TextEditingController();
  return lfAbrirModal<void>(
    context,
    titulo: 'Denunciar publicação',
    subtitulo: 'O RH analisa. Quem postou não vê quem denunciou.',
    rotuloAcao: 'Enviar denúncia',
    formulario: true,
    corpo: StatefulBuilder(
      builder: (ctx, setState) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        LfSelecao<String>(
          rotulo: 'Motivo',
          valor: motivo,
          opcoes: motivosDenuncia,
          rotuloDe: (x) => x,
          aoMudar: (v) => setState(() => motivo = v),
        ),
        const SizedBox(height: 12),
        LfCampo(rotulo: 'Explique (opcional)', linhas: 2, controlador: explicacao),
      ]),
    ),
    aoConfirmar: () {
      s.denunciar(postId, motivo, explicacao: explicacao.text);
      lfAviso(context, 'Denúncia enviada ao RH');
    },
  );
}

/// V9 · RH/Admin tira um post do ar; o motivo é obrigatório e vai para quem postou.
Future<void> abrirTirarDoArModal(BuildContext context, String postId, {String? autorNome}) {
  final s = context.sessao;
  final motivo = TextEditingController();
  final tentou = ValueNotifier(false);
  final nome = autorNome ?? s.pessoa(s.post(postId)?.autorId ?? '')?.primeiroNome ?? 'quem postou';
  return lfAbrirModal<void>(
    context,
    titulo: 'Tirar do ar',
    subtitulo: 'A publicação some do mural e $nome recebe o motivo.',
    rotuloAcao: 'Tirar do ar',
    perigo: true,
    formulario: true,
    corpo: ValueListenableBuilder<bool>(
      valueListenable: tentou,
      builder: (ctx, t, _) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        LfCampo(
          key: const Key('motivo-remocao'),
          rotulo: 'Motivo (quem postou vai ler)',
          obrigatorio: true,
          linhas: 3,
          dica: 'Ex.: Assunto pessoal não cabe no mural',
          controlador: motivo,
        ),
        if (t && motivo.text.trim().isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text('Escreva o motivo', style: LfTexto.rotulo.copyWith(color: LfCores.erroTexto)),
          ),
      ]),
    ),
    validar: () {
      tentou.value = true;
      return motivo.text.trim().isNotEmpty;
    },
    aoConfirmar: () {
      s.removerPost(postId, motivo.text);
      lfAviso(context, 'Publicação tirada do ar e $nome foi avisado');
    },
  );
}

/// V9 · Reconhecimento pelo Compositor: 1 a 3 colegas, um valor da empresa, mensagem (com frase pronta).
Future<void> abrirReconhecimentoModal(BuildContext context, {bool soMinhaEquipe = false}) {
  final s = context.sessao;
  final colegas = [for (final p in s.pessoas) if (p.id != s.eu.id && p.ativo) p]..sort((a, b) => a.nome.compareTo(b.nome));
  final valores = [for (final v in s.sobre().valores) v.titulo];
  final escolhidos = <String>[];
  var valor = valores.isEmpty ? 'Reconhecimento' : valores.first;
  String? proximo = colegas.isEmpty ? null : colegas.first.id;
  final texto = TextEditingController();
  final tentou = ValueNotifier(false);
  String? erro() => escolhidos.isEmpty
      ? 'Escolha ao menos um colega'
      : texto.text.trim().isEmpty
          ? 'Escreva a mensagem'
          : null;
  return lfAbrirModal<void>(
    context,
    titulo: 'Reconhecer colegas',
    subtitulo: 'Aparece no mural e cada pessoa reconhecida é avisada.',
    rotuloAcao: 'Reconhecer',
    formulario: true,
    corpo: StatefulBuilder(
      builder: (ctx, setState) => ValueListenableBuilder<bool>(
        valueListenable: tentou,
        builder: (ctx, t, _) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(
              child: LfSelecao<String>(
                key: const Key('reconhecer-colega'),
                rotulo: 'Colega (até 3)',
                largura: double.infinity,
                valor: proximo ?? '',
                opcoes: [for (final p in colegas) p.id],
                rotuloDe: (id) => s.pessoa(id)?.nome ?? id,
                aoMudar: (v) => setState(() => proximo = v),
              ),
            ),
            const SizedBox(width: 8),
            LfBotao.contorno(
              rotulo: 'Adicionar',
              icone: Icons.person_add_alt,
              pequeno: true,
              aoTocar: escolhidos.length >= 3 || proximo == null || escolhidos.contains(proximo)
                  ? null
                  : () => setState(() => escolhidos.add(proximo!)),
            ),
          ]),
          const SizedBox(height: 8),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final id in escolhidos)
              LfFiltroChip(
                rotulo: '${s.pessoa(id)?.primeiroNome ?? id}  ×',
                ativo: true,
                aoTocar: () => setState(() => escolhidos.remove(id)),
              ),
          ]),
          const SizedBox(height: 12),
          LfSelecao<String>(
            rotulo: 'Valor da empresa',
            largura: double.infinity,
            valor: valor,
            opcoes: valores.isEmpty ? const ['Reconhecimento'] : valores,
            rotuloDe: (x) => x,
            aoMudar: (v) => setState(() => valor = v),
          ),
          const SizedBox(height: 12),
          LfCampo(key: const Key('reconhecer-texto'), rotulo: 'Mensagem', obrigatorio: true, linhas: 3, controlador: texto, aoMudar: (_) => setState(() {})),
          const SizedBox(height: 6),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final f in s.configIntranet.frasesDe('Reconhecimento'))
              LfFiltroChip(
                rotulo: f.length > 30 ? '${f.substring(0, 29).trimRight()}…' : f,
                ativo: false,
                aoTocar: () => setState(() {
                  final nome = escolhidos.isEmpty ? '[nome]' : s.pessoa(escolhidos.first)?.primeiroNome ?? '[nome]';
                  texto.text = f.replaceAll('[nome]', nome);
                }),
              ),
          ]),
          if (t && erro() != null)
            Padding(padding: const EdgeInsets.only(top: 8), child: Text(erro()!, style: LfTexto.rotulo.copyWith(color: LfCores.erroTexto))),
        ]),
      ),
    ),
    validar: () {
      tentou.value = true;
      return erro() == null;
    },
    aoConfirmar: () {
      s.reconhecer(alvoIds: escolhidos, valor: valor, texto: texto.text, soMinhaEquipe: soMinhaEquipe);
      lfAviso(context, escolhidos.length == 1 ? 'Reconhecimento publicado e a pessoa foi avisada' : 'Reconhecimento publicado e as pessoas foram avisadas');
    },
  );
}
