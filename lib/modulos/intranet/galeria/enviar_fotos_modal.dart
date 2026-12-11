import 'package:flutter/material.dart';

import '../../../core/acesso/modulo.dart';
import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../dados/modelos.dart';
import '../inicio/foto_exemplo.dart';

class _EstadoEnvio {
  _EstadoEnvio(this.albumId);
  String albumId;
  String legenda = '';
  final marcadosIds = <String>[];
  final fotos = <FotoExemplo>[
    const FotoExemplo('Foto enviada 1', Icons.photo_camera_outlined, LfCores.primaria, LfCores.primaria2),
    const FotoExemplo('Foto enviada 2', Icons.landscape_outlined, LfCores.secundariaTexto, LfCores.secundaria),
    const FotoExemplo('Foto enviada 3', Icons.groups_outlined, LfCores.avisoTexto, LfCores.aviso),
  ];
}

/// Modal "Enviar fotos" (V4). Fotos de exemplo; RH publica direto, colaborador aguarda.
void abrirEnviarFotos(BuildContext context, {String? albumId}) {
  final s = context.sessao;
  final gestao = s.perfil == Perfil.rh || s.perfil == Perfil.admin;
  final albuns = s.albuns();
  if (albuns.isEmpty) {
    lfAviso(context, 'Não há álbum para enviar fotos', ok: false);
    return;
  }
  final id = albumId ?? (albuns.any((a) => a.id == 'gal-2') ? 'gal-2' : albuns.first.id);
  final estado = _EstadoEnvio(id);

  lfAbrirModal<void>(
    context,
    titulo: 'Enviar fotos',
    subtitulo: gestao ? 'As fotos entram direto no álbum.' : 'Passam pela aprovação do RH antes de aparecer.',
    rotuloAcao: gestao ? 'Publicar fotos' : 'Enviar para aprovação',
    formulario: true,
    validar: () => estado.fotos.isNotEmpty,
    corpo: _CorpoEnvio(estado: estado),
    aoConfirmar: () {
      s.enviarFotos(
        albumId: estado.albumId,
        fotos: List.of(estado.fotos),
        legenda: estado.legenda,
        marcadosIds: List.of(estado.marcadosIds),
      );
      lfAviso(
        context,
        gestao ? '${estado.fotos.length} fotos publicadas' : '${estado.fotos.length} fotos enviadas para aprovação',
      );
    },
  );
}

class _CorpoEnvio extends StatefulWidget {
  const _CorpoEnvio({required this.estado});
  final _EstadoEnvio estado;

  @override
  State<_CorpoEnvio> createState() => _CorpoEnvioState();
}

class _CorpoEnvioState extends State<_CorpoEnvio> {
  late final _legenda = TextEditingController(text: widget.estado.legenda);
  String _pessoa = 'Marcar uma pessoa';

  static const _pool = [
    FotoExemplo('Foto enviada 1', Icons.photo_camera_outlined, LfCores.primaria, LfCores.primaria2),
    FotoExemplo('Foto enviada 2', Icons.landscape_outlined, LfCores.secundariaTexto, LfCores.secundaria),
    FotoExemplo('Foto enviada 3', Icons.groups_outlined, LfCores.avisoTexto, LfCores.aviso),
    FotoExemplo('Foto enviada 4', Icons.apartment_outlined, LfCores.moldura2, LfCores.primaria2),
  ];

  @override
  void dispose() {
    _legenda.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final estado = widget.estado;
    final albuns = s.albuns().where((a) => a.aceitarFotos || s.perfil == Perfil.rh || s.perfil == Perfil.admin).toList();
    if (albuns.isEmpty) {
      return Text('Não há álbum aceitando fotos agora.', style: LfTexto.corpo2);
    }
    if (!albuns.any((a) => a.id == estado.albumId)) estado.albumId = albuns.first.id;
    final pessoas = s.pessoas;
    final rotulos = ['Marcar uma pessoa', ...pessoas.map((p) => p.nome)];

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      LfSelecao<String>(
        rotulo: 'Álbum',
        valor: estado.albumId,
        opcoes: [for (final a in albuns) a.id],
        rotuloDe: (id) => albuns.firstWhere((a) => a.id == id).titulo,
        aoMudar: (v) => setState(() => estado.albumId = v),
      ),
      const SizedBox(height: 12),
      Text('Fotos', style: LfTexto.rotulo.copyWith(fontWeight: FontWeight.w600, color: LfCores.texto)),
      const SizedBox(height: 6),
      Row(children: [
        for (final f in estado.fotos) ...[
          SizedBox(
            width: 72,
            height: 72,
            child: ClipRRect(borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa), child: FotoExemploImagem(foto: f)),
          ),
          const SizedBox(width: 8),
        ],
        InkWell(
          onTap: () {
            if (estado.fotos.length >= 20) return;
            setState(() => estado.fotos.add(_pool[estado.fotos.length % _pool.length]));
          },
          borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              border: Border.all(color: LfCores.bordaForte),
              borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
            ),
            child: const Icon(Icons.add_photo_alternate_outlined, color: LfCores.primaria),
          ),
        ),
      ]),
      const SizedBox(height: 4),
      Text('${estado.fotos.length} fotos selecionadas · até 20 por envio', style: LfTexto.legenda),
      const SizedBox(height: 12),
      LfCampo(
        rotulo: 'Legenda (opcional)',
        controlador: _legenda,
        dica: 'Ex.: Concretagem da laje do bloco B',
        aoMudar: (v) => estado.legenda = v.trim(),
      ),
      const SizedBox(height: 12),
      LfSelecao<String>(
        rotulo: 'Quem aparece nas fotos',
        valor: _pessoa,
        opcoes: rotulos,
        rotuloDe: (x) => x,
        aoMudar: (v) => setState(() {
          if (v != rotulos.first) {
            final p = pessoas.firstWhere((x) => x.nome == v);
            if (!estado.marcadosIds.contains(p.id)) estado.marcadosIds.add(p.id);
          }
          _pessoa = rotulos.first;
        }),
      ),
      if (estado.marcadosIds.isNotEmpty) ...[
        const SizedBox(height: 8),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final id in estado.marcadosIds)
            LfFiltroChip(
              rotulo: s.pessoa(id)?.nome ?? id,
              ativo: true,
              aoTocar: () => setState(() => estado.marcadosIds.remove(id)),
            ),
        ]),
      ],
    ]);
  }
}
