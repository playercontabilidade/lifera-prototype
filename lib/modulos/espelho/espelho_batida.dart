import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/design_system/lf.dart';
import '../../core/sessao/sessao.dart';
import '../../core/util/formatos.dart';
import '../../dados/modelos.dart';
import '../../dados/ponto/espelho_ponto.dart';

const _diasSemana = [
  'Segunda-feira',
  'Terça-feira',
  'Quarta-feira',
  'Quinta-feira',
  'Sexta-feira',
  'Sábado',
  'Domingo',
];

/// Painel da marcação escolhida e bloco "Só para a gestão" (§6.5, D6 a D11).
class EspelhoBatida extends StatelessWidget {
  const EspelhoBatida({super.key, required this.marcacao, required this.pessoa, required this.gestao});

  final Marcacao? marcacao;
  final Pessoa pessoa;
  final bool gestao;

  @override
  Widget build(BuildContext context) {
    final m = marcacao;
    if (m == null) {
      return const LfCartao(
        key: ValueKey('espelho-cartao-marcacao'),
        filho: LfVazio(
          icone: Icons.fingerprint_outlined,
          titulo: 'Nenhuma marcação no período',
          texto: 'Escolha outro período ou outro colaborador.',
        ),
      );
    }

    final local = context.sessao.locais.where((l) => l.id == pessoa.localId).firstOrNull;
    final localTxt = m.ajustada || local == null ? '—' : '${local.apelido} · raio de ${local.raioMetros} m';
    final curto = m.hash.length >= 18 ? '${m.hash.substring(0, 12)}…${m.hash.substring(m.hash.length - 6)}' : m.hash;

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LfCartao(
        key: const ValueKey('espelho-cartao-marcacao'),
        filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(horaSeg(m.quando), style: LfTexto.kpi.copyWith(fontSize: 30, fontFeatures: const [FontFeature.tabularFigures()])),
                Text('${_diasSemana[m.quando.weekday - 1]}, ${Fmt.data(m.quando)}', style: LfTexto.corpo2),
              ]),
            ),
            if (m.humor != null)
              Tooltip(
                message: 'Humor informado na batida: ${m.humor!.rotulo}',
                child: Column(children: [
                  Icon(m.humor!.icone, size: 28, color: LfCores.primaria),
                  Text(m.humor!.rotulo, style: LfTexto.legenda),
                ]),
              ),
          ]),
          const SizedBox(height: 12),
          Wrap(spacing: 6, runSpacing: 6, children: [
            if (m.ajustada)
              const LfSelo(texto: 'Inserida por ajuste', icone: Icons.edit_outlined, cor: LfCores.avisoTexto, fundo: LfCores.nota)
            else ...[
              const LfSelo(texto: 'Rosto confirmado', icone: Icons.face_retouching_natural_outlined, cor: LfCores.okTexto, fundo: LfCores.secundaria50),
              const LfSelo(texto: 'Dentro do raio', icone: Icons.my_location_outlined, cor: LfCores.okTexto, fundo: LfCores.secundaria50),
            ],
            const LfSelo(texto: 'Online', icone: Icons.wifi, cor: LfCores.texto2),
          ]),
          const SizedBox(height: 12),
          const LfRegra(),
          const SizedBox(height: 8),
          LfLinhaDado(icone: Icons.tag, rotulo: 'NSR', valor: '${m.nsr}', copiar: '${m.nsr}'),
          LfLinhaDado(icone: Icons.fingerprint, rotulo: 'Hash SHA-256', valor: curto, copiar: m.hash),
          LfLinhaDado(
            icone: Icons.smartphone_outlined,
            rotulo: 'Origem',
            valor: m.ajustada ? 'Ajuste aprovado pelo RH' : m.canal.rotulo,
          ),
          LfLinhaDado(icone: Icons.place_outlined, rotulo: 'Local', valor: localTxt),
          const LfLinhaDado(icone: Icons.verified_outlined, rotulo: 'Registro do programa (INPI)', valor: 'Não cadastrado'),
          const SizedBox(height: 4),
          Text('Foto e mapa não são mostrados: a validação fica registrada só como resultado.', style: LfTexto.legenda),
          const SizedBox(height: 12),
          LfBotao.contorno(
            rotulo: 'Compartilhar comprovante',
            icone: Icons.ios_share_outlined,
            expandir: true,
            aoTocar: () {
              Clipboard.setData(ClipboardData(text: 'NSR ${m.nsr} · ${Fmt.data(m.quando)} ${horaSeg(m.quando)} · ${m.hash}'));
              lfAviso(context, 'Comprovante copiado (no app real, abre o compartilhar do celular).');
            },
          ),
        ]),
      ),
      if (gestao) ...[
        const SizedBox(height: 16),
        // Borda esquerda 3 `aviso` sem borderRadius+Border não uniforme (Flutter não pinta isso).
        Container(
          decoration: BoxDecoration(
            color: LfCores.superficie,
            borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
            border: Border.all(color: LfCores.borda),
          ),
          clipBehavior: Clip.antiAlias,
          child: IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const ColoredBox(color: LfCores.aviso, child: SizedBox(width: 3)),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Text('Só para a gestão', style: LfTexto.forte.copyWith(color: LfCores.avisoTexto)),
                    const SizedBox(height: 4),
                    Text('Desconsiderar tira a marcação do cálculo. Ela continua guardada, com NSR e hash.', style: LfTexto.corpo2),
                    const SizedBox(height: 10),
                    LfBotao.contorno(
                      rotulo: 'Desconsiderar marcação',
                      icone: Icons.visibility_off_outlined,
                      expandir: true,
                      aoTocar: () => lfAbrirModal<void>(
                        context,
                        titulo: 'Desconsiderar a marcação de ${Fmt.hora(m.quando)}?',
                        subtitulo: 'NSR ${m.nsr} · ${Fmt.data(m.quando)}',
                        perigo: true,
                        rotuloAcao: 'Desconsiderar',
                        aoConfirmar: () => lfAviso(context, 'Protótipo: nada foi salvo'),
                        corpo: Text(
                          'O que o sistema real pede ao desconsiderar (motivo, aviso ao colaborador) ainda não foi auditado; este modal é provisório.',
                          style: LfTexto.corpo2,
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
            ]),
          ),
        ),
      ],
    ]);
  }
}
