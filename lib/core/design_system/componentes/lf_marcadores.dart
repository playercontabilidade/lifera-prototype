import 'package:flutter/material.dart';

import '../../util/formatos.dart';
import '../lf_tokens.dart';

enum LfTom { ok, aviso, erro, info, neutro }

Color lfCorDoTom(LfTom tom) => switch (tom) {
      LfTom.ok => LfCores.ok,
      LfTom.aviso => LfCores.aviso,
      LfTom.erro => LfCores.erro,
      LfTom.info => LfCores.primaria,
      LfTom.neutro => LfCores.neutro,
    };

/// Status: ponto 8 + texto 12 (sem pílula).
class LfStatus extends StatelessWidget {
  const LfStatus({super.key, required this.rotulo, required this.tom});

  final String rotulo;
  final LfTom tom;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: lfCorDoTom(tom), shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(rotulo, style: LfTexto.rotulo.copyWith(color: LfCores.texto)),
      ],
    );
  }
}

/// Etiqueta: canto 4, altura 20, texto 11/600.
class LfEtiqueta extends StatelessWidget {
  const LfEtiqueta({super.key, required this.rotulo, this.destaque = false, this.icone});

  final String rotulo;
  final bool destaque;
  final IconData? icone;

  @override
  Widget build(BuildContext context) {
    final fundo = destaque ? LfCores.secundaria50 : LfCores.regra;
    final cor = destaque ? LfCores.secundariaTexto : LfCores.texto2;
    return Container(
      height: 20,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(color: fundo, borderRadius: BorderRadius.circular(LfMedidas.cantoEtiqueta)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icone != null) ...[Icon(icone, size: 12, color: cor), const SizedBox(width: 4)],
          Text(rotulo, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: cor, height: 1)),
        ],
      ),
    );
  }
}

/// Avatar colorido por pessoa (4 pares de tokens). Sem `id`, fica primaria50/primariaForte.
(Color, Color) corDoAvatar(String id) {
  const pares = [
    (LfCores.primaria50, LfCores.primariaForte),
    (LfCores.secundaria50, LfCores.secundariaTexto),
    (LfCores.nota, LfCores.avisoTexto),
    (LfCores.primaria100, LfCores.moldura),
  ];
  return pares[id.codeUnits.fold<int>(0, (a, b) => a + b) % pares.length];
}

/// Avatar com iniciais: círculo 36 (pequeno 28).
class LfAvatar extends StatelessWidget {
  const LfAvatar({super.key, required this.nome, this.tamanho = 36, this.id, this.anel = false});

  final String nome;
  final double tamanho;
  final String? id;
  final bool anel;

  static String iniciais(String nome) {
    final partes = nome.trim().split(RegExp(r'\s+')).where((p) => p.length > 2 || p == p.toUpperCase()).toList();
    if (partes.isEmpty) return '?';
    final primeira = partes.first[0];
    final ultima = partes.length > 1 ? partes.last[0] : '';
    return (primeira + ultima).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final (fundo, texto) = id != null ? corDoAvatar(id!) : (LfCores.primaria50, LfCores.primariaForte);
    return Container(
      width: tamanho,
      height: tamanho,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fundo,
        shape: BoxShape.circle,
        border: anel ? Border.all(color: LfCores.superficie, width: 2) : null,
      ),
      child: Text(
        iniciais(nome),
        style: TextStyle(fontSize: tamanho * 0.36, fontWeight: FontWeight.w700, color: texto),
      ),
    );
  }
}

/// Fileira de avatares sobrepostos (passo 0,82 do diâmetro; o primeiro por cima).
class LfFileiraAvatares extends StatelessWidget {
  const LfFileiraAvatares({super.key, required this.pessoas, this.tamanho = 28});

  final List<(String id, String nome)> pessoas;
  final double tamanho;

  static const passo = 0.82;

  @override
  Widget build(BuildContext context) {
    if (pessoas.isEmpty) return SizedBox(height: tamanho, width: 0);
    return SizedBox(
      height: tamanho,
      width: tamanho + (pessoas.length - 1) * tamanho * passo,
      child: Stack(
        children: [
          for (var i = pessoas.length - 1; i >= 0; i--)
            Positioned(
              left: i * tamanho * passo,
              child: LfAvatar(id: pessoas[i].$1, nome: pessoas[i].$2, tamanho: tamanho, anel: true),
            ),
        ],
      ),
    );
  }
}

/// Bloco de data (eventos): dia + mês curto. Ativo = fundo primaria / texto branco.
class LfBlocoData extends StatelessWidget {
  const LfBlocoData({super.key, required this.data, this.ativo = false});

  final DateTime data;
  final bool ativo;

  @override
  Widget build(BuildContext context) {
    final cor = ativo ? Colors.white : LfCores.primariaForte;
    return Container(
      width: 46,
      padding: const EdgeInsets.symmetric(vertical: 5),
      decoration: BoxDecoration(
        color: ativo ? LfCores.primaria : LfCores.primaria50,
        borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
      ),
      child: Column(
        children: [
          Text(
            '${data.day}',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, height: 1.1, color: cor),
          ),
          Text(
            Fmt.mesCurto(data.month).toUpperCase(),
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: cor),
          ),
        ],
      ),
    );
  }
}
