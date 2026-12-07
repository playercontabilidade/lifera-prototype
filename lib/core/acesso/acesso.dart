import 'modulo.dart';

enum EstadoAcesso { liberado, bloqueado, oculto }

/// Empresa cliente do Lifera e os módulos que ela contratou.
class Empresa {
  const Empresa({
    required this.id,
    required this.nome,
    required this.contratados,
    required this.unidades,
    this.humorIdentificado = true,
  });

  final String id;
  final String nome;
  final Set<Modulo> contratados;
  final List<String> unidades;

  /// Humor com nome (true) ou anônimo (false). Cada empresa escolhe.
  final bool humorIdentificado;
}

/// Regra única de acesso (spec §8.2). Menu, rotas e cartões do Início usam só esta função.
abstract final class Acesso {
  static EstadoAcesso estado(Modulo modulo, Perfil perfil, Empresa empresa) {
    if (!modulo.perfis.contains(perfil)) return EstadoAcesso.oculto;
    if (modulo.produto == Produto.nucleo) return EstadoAcesso.liberado;
    if (empresa.contratados.contains(modulo)) return EstadoAcesso.liberado;
    return perfil == Perfil.admin ? EstadoAcesso.bloqueado : EstadoAcesso.oculto;
  }

  static bool liberado(Modulo modulo, Perfil perfil, Empresa empresa) =>
      estado(modulo, perfil, empresa) == EstadoAcesso.liberado;

  static bool contratado(Modulo modulo, Empresa empresa) =>
      modulo.produto == Produto.nucleo || empresa.contratados.contains(modulo);
}