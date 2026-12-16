import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'lf_tokens.dart';

ThemeData lfTema() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: LfCores.primaria,
      primary: LfCores.primaria,
      secondary: LfCores.secundaria,
      surface: LfCores.superficie,
      error: LfCores.erro,
    ),
    scaffoldBackgroundColor: LfCores.fundo,
    dividerColor: LfCores.regra,
    splashFactory: NoSplash.splashFactory,
  );
  return base.copyWith(
    textTheme: GoogleFonts.dmSansTextTheme(base.textTheme).apply(
      bodyColor: LfCores.texto,
      displayColor: LfCores.texto,
    ),
    tooltipTheme: const TooltipThemeData(
      waitDuration: Duration(milliseconds: 400),
      decoration: BoxDecoration(
        color: LfCores.moldura,
        borderRadius: BorderRadius.all(Radius.circular(LfMedidas.cantoEtiqueta)),
      ),
      textStyle: TextStyle(color: Colors.white, fontSize: 12),
    ),
    inputDecorationTheme: InputDecorationTheme(
      isDense: true,
      filled: true,
      fillColor: LfCores.superficie,
      // C8: o mouse muda só a borda (na moldura do campo), não o fundo.
      hoverColor: Colors.transparent,
      hintStyle: LfTexto.corpo2.copyWith(color: LfCores.textoFraco),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      border: _borda(LfCores.borda),
      enabledBorder: _borda(LfCores.borda),
      focusedBorder: _borda(LfCores.primaria2),
      errorBorder: _borda(LfCores.erro),
      focusedErrorBorder: _borda(LfCores.erro),
      errorStyle: const TextStyle(fontSize: 12, color: LfCores.erroTexto),
      helperStyle: const TextStyle(fontSize: 12, color: LfCores.texto2),
    ),
    scrollbarTheme: const ScrollbarThemeData(thickness: WidgetStatePropertyAll(6)),
    switchTheme: SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(Colors.white),
      trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? LfCores.primaria : LfCores.bordaForte),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      thumbIcon: const WidgetStatePropertyAll(null),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: LfCores.superficie,
      surfaceTintColor: Colors.transparent,
      elevation: 12,
      shadowColor: Colors.black.withValues(alpha: 0.2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
        side: const BorderSide(color: LfCores.borda),
      ),
      headerBackgroundColor: LfCores.primaria,
      headerForegroundColor: Colors.white,
      headerHeadlineStyle: LfTexto.tituloCartao.copyWith(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white),
      headerHelpStyle: LfTexto.rotulo.copyWith(color: Colors.white70, fontWeight: FontWeight.w600, letterSpacing: 0.4),
      weekdayStyle: LfTexto.rotulo.copyWith(fontWeight: FontWeight.w700, color: LfCores.texto2),
      dayStyle: LfTexto.corpo.copyWith(fontWeight: FontWeight.w500),
      yearStyle: LfTexto.corpo,
      dayForegroundColor: WidgetStateProperty.resolveWith((e) => _diaCalendario(e, normal: LfCores.texto)),
      dayBackgroundColor: WidgetStateProperty.resolveWith((e) => e.contains(WidgetState.selected) ? LfCores.primaria : null),
      dayOverlayColor: WidgetStatePropertyAll(LfCores.primaria.withValues(alpha: 0.08)),
      todayForegroundColor: WidgetStateProperty.resolveWith(
          (e) => e.contains(WidgetState.selected) ? Colors.white : LfCores.primaria),
      todayBackgroundColor: WidgetStateProperty.resolveWith((e) => e.contains(WidgetState.selected) ? LfCores.primaria : null),
      todayBorder: const BorderSide(color: LfCores.primaria, width: 1.5),
      yearForegroundColor: WidgetStateProperty.resolveWith((e) => _diaCalendario(e, normal: LfCores.texto)),
      yearBackgroundColor: WidgetStateProperty.resolveWith((e) => e.contains(WidgetState.selected) ? LfCores.primaria : null),
      dividerColor: LfCores.regra,
      cancelButtonStyle: _botaoCalendario(LfCores.texto2),
      confirmButtonStyle: _botaoCalendario(LfCores.primaria, cheio: true),
    ),
  );
}

Color _diaCalendario(Set<WidgetState> e, {required Color normal}) => e.contains(WidgetState.selected)
    ? Colors.white
    : e.contains(WidgetState.disabled)
        ? LfCores.textoFraco
        : normal;

ButtonStyle _botaoCalendario(Color cor, {bool cheio = false}) => ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(0, LfMedidas.botaoPequeno + 4)),
      padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 16)),
      foregroundColor: WidgetStatePropertyAll(cheio ? Colors.white : cor),
      backgroundColor: WidgetStatePropertyAll(cheio ? cor : Colors.transparent),
      textStyle: WidgetStatePropertyAll(LfTexto.forte.copyWith(fontSize: 13)),
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa))),
    );

OutlineInputBorder _borda(Color cor, [double largura = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
      borderSide: BorderSide(color: cor, width: largura),
    );
