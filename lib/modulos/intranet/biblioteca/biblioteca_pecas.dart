import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../dados/modelos.dart';

extension TipoConteudoRotulo on TipoConteudoBiblioteca {
  String get rotulo => switch (this) {
        TipoConteudoBiblioteca.video => 'Vídeo por link',
        TipoConteudoBiblioteca.documento => 'Documento (arquivo)',
        TipoConteudoBiblioteca.quiz => 'Quiz',
      };

  String get curto => switch (this) {
        TipoConteudoBiblioteca.video => 'Vídeo',
        TipoConteudoBiblioteca.documento => 'Documento',
        TipoConteudoBiblioteca.quiz => 'Quiz',
      };

  IconData get iconeTipo => switch (this) {
        TipoConteudoBiblioteca.video => Icons.play_circle_outline,
        TipoConteudoBiblioteca.documento => Icons.description_outlined,
        TipoConteudoBiblioteca.quiz => Icons.quiz_outlined,
      };
}

const categoriasBiblioteca = ['Integração', 'Segurança', 'Cultura', 'Ferramentas', 'Políticas', 'Sistemas', 'Benefícios', 'Outros'];
const publicosBiblioteca = ['Toda a empresa', 'Só quem está em integração', 'Gestores'];
const prazosBiblioteca = [1, 3, 7, 15, 30];

String prazoDiasRotulo(int d) => '$d ${d == 1 ? 'dia' : 'dias'}';

/// Trilha de volta: "Biblioteca > folha".
class BibliotecaTrilha extends StatelessWidget {
  const BibliotecaTrilha({super.key, required this.folha, required this.voltar});

  final String folha;
  final VoidCallback voltar;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: voltar,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.arrow_back, size: 16, color: LfCores.primaria),
          const SizedBox(width: 6),
          Text('Biblioteca', style: LfTexto.forte.copyWith(color: LfCores.primaria)),
          const Icon(Icons.chevron_right, size: 16, color: LfCores.textoFraco),
          Flexible(child: Text(folha, style: LfTexto.rotulo, maxLines: 1, overflow: TextOverflow.ellipsis)),
        ]),
      );
}

/// Caixa de nota (aviso amarelo ou informação azul).
class BibliotecaNota extends StatelessWidget {
  const BibliotecaNota({super.key, required this.texto, this.icone = Icons.info_outline, this.aviso = true});

  final String texto;
  final IconData icone;
  final bool aviso;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: aviso ? LfCores.nota : LfCores.primaria50,
          borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
          border: aviso ? Border.all(color: LfCores.notaBorda) : null,
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icone, size: 18, color: aviso ? LfCores.avisoTexto : LfCores.primaria),
          const SizedBox(width: 10),
          Expanded(child: Text(texto, style: LfTexto.rotulo)),
        ]),
      );
}

/// Abre o conteúdo: quiz vai para a tela do quiz; vídeo e documento abrem um modal com
/// "Marcar como assistido/lido" (manual).
void abrirConteudo(BuildContext context, ConteudoBiblioteca c) {
  if (c.tipo == TipoConteudoBiblioteca.quiz) {
    context.go('/biblioteca/quiz/${c.id}');
    return;
  }
  final s = context.sessao;
  final feito = c.progresso >= 1;
  final video = c.tipo == TipoConteudoBiblioteca.video;
  lfAbrirModal<void>(
    context,
    titulo: c.titulo,
    subtitulo: '${c.tipo.curto} · ${c.categoria}',
    soFechar: feito,
    rotuloAcao: video ? 'Marcar como assistido' : 'Marcar como lido',
    corpo: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (c.descricao.isNotEmpty) ...[Text(c.descricao, style: LfTexto.corpo2), const SizedBox(height: 10)],
      Row(children: [
        Icon(c.tipo.iconeTipo, size: 18, color: LfCores.texto2),
        const SizedBox(width: 8),
        Expanded(child: Text(video ? (c.link ?? c.info) : (c.arquivo ?? c.info), style: LfTexto.rotulo)),
      ]),
      const SizedBox(height: 10),
      if (feito)
        const LfSelo(icone: Icons.check, texto: 'Concluído', cor: LfCores.okTexto, fundo: LfCores.secundaria50)
      else
        Text('Quando terminar, marque aqui para a etapa contar na sua trilha.', style: LfTexto.legenda),
    ]),
    aoConfirmar: () {
      final tinhaSelo = s.temSeloIntegracao;
      s.marcarConcluido(c.id);
      lfAviso(context, !tinhaSelo && s.temSeloIntegracao ? 'Integração concluída! O RH foi avisado' : (video ? 'Marcado como assistido' : 'Marcado como lido'));
    },
  );
}
