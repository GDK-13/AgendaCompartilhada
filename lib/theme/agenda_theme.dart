import 'package:flutter/material.dart';

import 'app_theme.dart' as figma;

/// Medidas estruturais reutilizadas pelas telas do aplicativo.
class AgendaDims {
  AgendaDims._();

  static const double telaLargura = 390;
  static const double telaAltura = 844;

  static const double raioCampo = 16;
  static const double raioBotao = 20;
  static const double raioCartao = 28;
  static const double raioPill = 32;

  static const double espaco4 = 4;
  static const double espaco8 = 8;
  static const double espaco12 = 12;
  static const double espaco16 = 16;
  static const double espaco24 = 24;

  /// Área mínima de toque (WCAG 2.5.8 / Material: 48 px).
  static const double alvoMinimo = 48;

  static const double desfoqueVidro = 24;
  static const double desfoqueMancha = 35;
  static const String fonte = 'Inter';
}

/// Cálculo de contraste (WCAG 2.1): escolhe texto claro ou escuro sobre uma cor.
class AgendaContraste {
  AgendaContraste._();

  static const Color _claro = Color(0xFFFFFFFF);
  static const Color _escuro = Color(0xFF1B1B1B);

  static double razao(Color a, Color b) {
    final la = a.computeLuminance();
    final lb = b.computeLuminance();
    final maior = la > lb ? la : lb;
    final menor = la > lb ? lb : la;
    return (maior + 0.05) / (menor + 0.05);
  }

  /// Cor de texto/ícone com melhor contraste sobre [fundo].
  static Color sobre(Color fundo) =>
      razao(_claro, fundo) >= razao(_escuro, fundo) ? _claro : _escuro;
}

/// Adaptador dos tokens exportados do Figma para a API já usada pelo projeto.
///
/// A fonte de verdade das cinco paletas continua sendo [figma.AppPalette], em
/// `app_theme.dart`. Assim, as telas antigas e novas usam exatamente as mesmas
/// cores sem precisar reescrever o restante do aplicativo.
@immutable
class AgendaTokens extends ThemeExtension<AgendaTokens> {
  AgendaTokens.fromPalette({required this.id, required figma.AppPalette palette})
      : nome = palette.nome,
        brightness = palette.escuro ? Brightness.dark : Brightness.light,
        fundoBase = palette['fundo/base'],
        fundoMancha1 = palette['fundo/mancha1'],
        fundoMancha2 = palette['fundo/mancha2'],
        fundoMancha3 = palette['fundo/mancha3'],
        fundoMancha4 = palette['fundo/mancha4'],
        vidroSuave = palette['vidro/suave'],
        vidroNormal = palette['vidro/normal'],
        vidroForte = palette['vidro/forte'],
        // Borda: nos temas claros o token original é branco sobre fundo claro
        // (some). Aqui vira o próprio texto principal com transparência, o que
        // dá uma linha visível em qualquer tema.
        vidroBorda = palette['texto/principal']
            .withValues(alpha: palette.escuro ? 0.28 : 0.24),
        campoFundo = palette['campo/fundo'],
        campoBorda = palette['campo/borda'],
        campoLip = palette['campo/lip'],
        campoSombra = palette['campo/sombra'],
        textoPrincipal = palette['texto/principal'],
        // Texto secundário um passo mais perto do texto principal (mais
        // contraste que o token original, que já passava em AA).
        textoSuave = Color.lerp(
          palette['texto/suave'],
          palette['texto/principal'],
          0.32,
        )!,
        textoFraco = palette['texto/fraco'],
        acentoBase = palette['acento/base'],
        acentoSuave = palette['acento/suave'],
        acentoSobre = palette['acento/sobre'],
        acentoSombra = palette['acento/sombra'],
        acentoBrilho = palette['acento/brilho'],
        acentoBaseEscura = palette['acento/base-escura'],
        estadoErro = palette['estado/erro'],
        estadoErroSuave = palette['estado/erro-suave'],
        estadoLivre = palette['estado/livre'],
        estadoLivreSuave = palette['estado/livre-suave'],
        membroA = palette['membro/a'],
        membroB = palette['membro/b'],
        membroC = palette['membro/c'],
        membroCSuave = palette['membro/c-suave'],
        eventoASuave = palette['evento/a-suave'],
        eventoBSuave = palette['evento/b-suave'],
        eventoCSuave = palette['evento/c-suave'],
        eventoC = palette['evento/c'],
        relevoBrilho = palette['relevo/brilho'],
        relevoBrilhoSuave = palette['relevo/brilho-suave'],
        relevoSombraBaixa = palette['relevo/sombra-baixa'],
        relevoSombra = palette['relevo/sombra'],
        relevoSombraCurta = palette['relevo/sombra-curta'],
        relevoSombraForte = palette['relevo/sombra-forte'],
        linha = palette['linha'],
        scrim = palette['scrim'],
        superficieKnob = palette['superficie/knob'],
        superficiePapel = palette['superficie/papel'],
        corPerfil = 0,
        altoContraste = false;

  const AgendaTokens({
    required this.id,
    required this.nome,
    required this.brightness,
    required this.fundoBase,
    required this.fundoMancha1,
    required this.fundoMancha2,
    required this.fundoMancha3,
    required this.fundoMancha4,
    required this.vidroSuave,
    required this.vidroNormal,
    required this.vidroForte,
    required this.vidroBorda,
    required this.campoFundo,
    required this.campoBorda,
    required this.campoLip,
    required this.campoSombra,
    required this.textoPrincipal,
    required this.textoSuave,
    required this.textoFraco,
    required this.acentoBase,
    required this.acentoSuave,
    required this.acentoSobre,
    required this.acentoSombra,
    required this.acentoBrilho,
    required this.acentoBaseEscura,
    required this.estadoErro,
    required this.estadoErroSuave,
    required this.estadoLivre,
    required this.estadoLivreSuave,
    required this.membroA,
    required this.membroB,
    required this.membroC,
    required this.membroCSuave,
    required this.eventoASuave,
    required this.eventoBSuave,
    required this.eventoCSuave,
    required this.eventoC,
    required this.relevoBrilho,
    required this.relevoBrilhoSuave,
    required this.relevoSombraBaixa,
    required this.relevoSombra,
    required this.relevoSombraCurta,
    required this.relevoSombraForte,
    required this.linha,
    required this.scrim,
    required this.superficieKnob,
    required this.superficiePapel,
    this.corPerfil = 0,
    this.altoContraste = false,
  });

  final String id;
  final String nome;
  final Brightness brightness;

  final Color fundoBase;
  final Color fundoMancha1;
  final Color fundoMancha2;
  final Color fundoMancha3;
  final Color fundoMancha4;

  final Color vidroSuave;
  final Color vidroNormal;
  final Color vidroForte;
  final Color vidroBorda;

  final Color campoFundo;
  final Color campoBorda;
  final Color campoLip;
  final Color campoSombra;

  final Color textoPrincipal;
  final Color textoSuave;
  final Color textoFraco;

  final Color acentoBase;
  final Color acentoSuave;
  final Color acentoSobre;
  final Color acentoSombra;
  final Color acentoBrilho;
  final Color acentoBaseEscura;

  final Color estadoErro;
  final Color estadoErroSuave;
  final Color estadoLivre;
  final Color estadoLivreSuave;

  final Color membroA;
  final Color membroB;
  final Color membroC;
  final Color membroCSuave;

  final Color eventoASuave;
  final Color eventoBSuave;
  final Color eventoCSuave;
  final Color eventoC;

  final Color relevoBrilho;
  final Color relevoBrilhoSuave;
  final Color relevoSombraBaixa;
  final Color relevoSombra;
  final Color relevoSombraCurta;
  final Color relevoSombraForte;

  final Color linha;
  final Color scrim;
  final Color superficieKnob;
  final Color superficiePapel;

  /// Índice (0–2) da cor de avatar que a pessoa escolheu nas configurações.
  /// Vem do perfil e é aplicado ao tema no app.dart, então toda tela que lê
  /// [minhaCor] acompanha a escolha.
  final int corPerfil;

  /// Modo de alto contraste: cores sólidas, bordas fortes, sem vidro/manchas.
  final bool altoContraste;

  bool get escuro => brightness == Brightness.dark;

  // Compatibilidade com os widgets já existentes.
  Color get sombraCor => relevoSombraForte;
  Color get sombraAcento => acentoSombra;

  List<BoxShadow> get sombraCartao => [
        BoxShadow(
          color: relevoSombra,
          blurRadius: 28,
          offset: const Offset(0, 10),
        ),
        BoxShadow(
          color: relevoSombraCurta,
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ];

  List<BoxShadow> get sombraBotao => [
        BoxShadow(
          color: acentoSombra,
          blurRadius: 16,
          offset: const Offset(0, 8),
        ),
        BoxShadow(
          color: acentoSombra,
          blurRadius: 3,
          offset: const Offset(0, 2),
        ),
      ];

  Color membro(int i) => [membroA, membroB, membroC][i % 3];

  /// Cor escolhida pela própria pessoa (avatar, seus compromissos).
  Color get minhaCor => membro(corPerfil);
  Color get minhaCorSuave => minhaCor.withValues(alpha: 0.5);

  /// Versão de alto contraste deste tema (texto preto/branco, fundos sólidos,
  /// bordas de 85% de opacidade, acento mais escuro/claro).
  AgendaTokens comAltoContraste() {
    final fg = escuro ? Colors.white : Colors.black;
    final solido = escuro ? Color.lerp(fundoBase, Colors.white, 0.10)! : Colors.white;
    final solidoForte =
        escuro ? Color.lerp(fundoBase, Colors.white, 0.16)! : Colors.white;
    final acento = Color.lerp(acentoBase, fg, escuro ? 0.35 : 0.40)!;
    return copyWith(
      fundoMancha1: fundoBase,
      fundoMancha2: fundoBase,
      fundoMancha3: fundoBase,
      fundoMancha4: fundoBase,
      vidroNormal: solido,
      vidroForte: solidoForte,
      vidroBorda: fg.withValues(alpha: 0.85),
      campoFundo: solido,
      campoBorda: fg.withValues(alpha: 0.80),
      textoPrincipal: fg,
      textoSuave: Color.lerp(textoSuave, fg, 0.8)!,
      textoFraco: fg.withValues(alpha: 0.9),
      acentoBase: acento,
      acentoSuave: acento.withValues(alpha: 0.22),
      acentoSobre: AgendaContraste.sobre(acento),
      linha: fg.withValues(alpha: 0.45),
      altoContraste: true,
    );
  }

  @override
  AgendaTokens copyWith({
    Color? fundoBase,
    Color? fundoMancha1,
    Color? fundoMancha2,
    Color? fundoMancha3,
    Color? fundoMancha4,
    Color? vidroNormal,
    Color? vidroForte,
    Color? vidroBorda,
    Color? campoFundo,
    Color? campoBorda,
    Color? textoPrincipal,
    Color? textoSuave,
    Color? textoFraco,
    Color? acentoBase,
    Color? acentoSuave,
    Color? acentoSobre,
    Color? linha,
    int? corPerfil,
    bool? altoContraste,
  }) {
    return AgendaTokens(
      id: id,
      nome: nome,
      brightness: brightness,
      fundoBase: fundoBase ?? this.fundoBase,
      fundoMancha1: fundoMancha1 ?? this.fundoMancha1,
      fundoMancha2: fundoMancha2 ?? this.fundoMancha2,
      fundoMancha3: fundoMancha3 ?? this.fundoMancha3,
      fundoMancha4: fundoMancha4 ?? this.fundoMancha4,
      vidroSuave: vidroSuave,
      vidroNormal: vidroNormal ?? this.vidroNormal,
      vidroForte: vidroForte ?? this.vidroForte,
      vidroBorda: vidroBorda ?? this.vidroBorda,
      campoFundo: campoFundo ?? this.campoFundo,
      campoBorda: campoBorda ?? this.campoBorda,
      campoLip: campoLip,
      campoSombra: campoSombra,
      textoPrincipal: textoPrincipal ?? this.textoPrincipal,
      textoSuave: textoSuave ?? this.textoSuave,
      textoFraco: textoFraco ?? this.textoFraco,
      acentoBase: acentoBase ?? this.acentoBase,
      acentoSuave: acentoSuave ?? this.acentoSuave,
      acentoSobre: acentoSobre ?? this.acentoSobre,
      acentoSombra: acentoSombra,
      acentoBrilho: acentoBrilho,
      acentoBaseEscura: acentoBaseEscura,
      estadoErro: estadoErro,
      estadoErroSuave: estadoErroSuave,
      estadoLivre: estadoLivre,
      estadoLivreSuave: estadoLivreSuave,
      membroA: membroA,
      membroB: membroB,
      membroC: membroC,
      membroCSuave: membroCSuave,
      eventoASuave: eventoASuave,
      eventoBSuave: eventoBSuave,
      eventoCSuave: eventoCSuave,
      eventoC: eventoC,
      relevoBrilho: relevoBrilho,
      relevoBrilhoSuave: relevoBrilhoSuave,
      relevoSombraBaixa: relevoSombraBaixa,
      relevoSombra: relevoSombra,
      relevoSombraCurta: relevoSombraCurta,
      relevoSombraForte: relevoSombraForte,
      linha: linha ?? this.linha,
      scrim: scrim,
      superficieKnob: superficieKnob,
      superficiePapel: superficiePapel,
      corPerfil: corPerfil ?? this.corPerfil,
      altoContraste: altoContraste ?? this.altoContraste,
    );
  }

  @override
  AgendaTokens lerp(ThemeExtension<AgendaTokens>? other, double t) {
    if (other is! AgendaTokens) return this;
    return t < 0.5 ? this : other;
  }
}

enum AppThemeId {
  aconchegante,
  azulClaro,
  azulEscuro,
  multicolorClaro,
  roxoRosaEscuro,
}

class AppThemes {
  AppThemes._();

  static final aconchegante = AgendaTokens.fromPalette(
    id: 'aconchegante',
    palette: figma.AppPalette.aconchegante,
  );

  static final azulClaro = AgendaTokens.fromPalette(
    id: 'azul_claro',
    palette: figma.AppPalette.azulClaro,
  );

  static final azulEscuro = AgendaTokens.fromPalette(
    id: 'azul_escuro',
    palette: figma.AppPalette.azulEscuro,
  );

  static final multicolorClaro = AgendaTokens.fromPalette(
    id: 'multicolor_claro',
    palette: figma.AppPalette.multicoloClaro,
  );

  static final roxoRosaEscuro = AgendaTokens.fromPalette(
    id: 'roxo_rosa_escuro',
    palette: figma.AppPalette.roxoRosaEscuro,
  );

  static final todos = <AgendaTokens>[
    aconchegante,
    azulClaro,
    azulEscuro,
    multicolorClaro,
    roxoRosaEscuro,
  ];

  static AgendaTokens byId(AppThemeId id) => todos[id.index];

  static ThemeData build(AgendaTokens t) {
    return ThemeData(
      useMaterial3: true,
      brightness: t.brightness,
      fontFamily: AgendaDims.fonte,
      scaffoldBackgroundColor: t.fundoBase,
      colorScheme: ColorScheme.fromSeed(
        seedColor: t.acentoBase,
        brightness: t.brightness,
      ).copyWith(
        primary: t.acentoBase,
        onPrimary: t.acentoSobre,
        surface: t.fundoBase,
        onSurface: t.textoPrincipal,
        error: t.estadoErro,
      ),
      dividerColor: t.linha,
      splashColor: t.acentoSuave,
      highlightColor: Colors.transparent,
      extensions: <ThemeExtension<dynamic>>[t],
    );
  }
}

extension AgendaThemeContext on BuildContext {
  AgendaTokens get tokens => Theme.of(this).extension<AgendaTokens>()!;
}
