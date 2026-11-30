import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../identidade.dart';
import '../services/auth_service.dart';
import '../theme/agenda_theme.dart';
import '../theme/app_theme.dart' as figma;

/// Altura de controle que cresce junto com o tamanho de texto (celular e
/// desktop), para o rótulo nunca ser cortado por quem usa texto grande.
double alturaAcessivel(BuildContext context, double base) {
  final e = MediaQuery.textScalerOf(context).scale(1.0);
  return base * (e < 1 ? 1.0 : (e > 2.2 ? 2.2 : e));
}

/// Estilos de texto baseados nos tokens do tema ativo.
class AgendaText {
  AgendaText._();

  static TextStyle titulo(AgendaTokens t) => TextStyle(
        color: t.textoPrincipal,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.15,
      );

  static TextStyle titulo2(AgendaTokens t) => TextStyle(
        color: t.textoPrincipal,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 1.2,
      );

  static TextStyle titulo3(AgendaTokens t) => TextStyle(
        color: t.textoPrincipal,
        fontSize: 17,
        fontWeight: FontWeight.w700,
        height: 1.25,
      );

  /// Código de convite (destaque, espaçado para leitura).
  static TextStyle codigo(AgendaTokens t) => TextStyle(
        color: t.textoPrincipal,
        fontSize: 26,
        fontWeight: FontWeight.w700,
        letterSpacing: 2,
      );

  static TextStyle subtitulo(AgendaTokens t) =>
      TextStyle(color: t.textoSuave, fontSize: 14, height: 1.35);

  static TextStyle corpo(AgendaTokens t) => TextStyle(
        color: t.textoPrincipal,
        fontSize: 15,
        fontWeight: FontWeight.w500,
      );

  static TextStyle corpoSuave(AgendaTokens t) =>
      TextStyle(color: t.textoSuave, fontSize: 14, height: 1.4);

  static TextStyle rotulo(AgendaTokens t) => TextStyle(
        color: t.textoSuave,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      );

  static TextStyle link(AgendaTokens t) => TextStyle(
        color: t.acentoBase,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      );
}

/// Fundo creme/colorido com as 4 manchas desfocadas.
class AgendaBackground extends StatelessWidget {
  const AgendaBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return ClipRect(
      child: Stack(
        children: [
          Positioned.fill(child: ColoredBox(color: t.fundoBase)),
          // Alto contraste: fundo liso, sem manchas coloridas atrás do texto.
          if (!t.altoContraste) ...[
            _Mancha(left: -70, top: -50, size: 280, color: t.fundoMancha1),
            _Mancha(left: 220, top: 260, size: 260, color: t.fundoMancha2),
            _Mancha(left: -80, top: 540, size: 280, color: t.fundoMancha3),
            _Mancha(left: 230, top: 640, size: 220, color: t.fundoMancha4),
          ],
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

class _Mancha extends StatelessWidget {
  const _Mancha({
    required this.left,
    required this.top,
    required this.size,
    required this.color,
  });

  final double left;
  final double top;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left,
      top: top,
      child: ImageFiltered(
        imageFilter: ImageFilter.blur(
          sigmaX: AgendaDims.desfoqueMancha,
          sigmaY: AgendaDims.desfoqueMancha,
          tileMode: TileMode.decal,
        ),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
      ),
    );
  }
}

/// Anel de foco visível (teclado, desktop e web). Envolve qualquer controle.
class FocusRing extends StatefulWidget {
  const FocusRing({super.key, required this.child, required this.raio});

  final Widget child;
  final double raio;

  @override
  State<FocusRing> createState() => _FocusRingState();
}

class _FocusRingState extends State<FocusRing> {
  bool _foco = false;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (v) => setState(() => _foco = v),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.raio),
          border: _foco ? Border.all(color: t.textoPrincipal, width: 2.5) : null,
        ),
        child: widget.child,
      ),
    );
  }
}

/// Painel de acrílico: vidro translúcido com desfoque de fundo, borda e sombra.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.radius = AgendaDims.raioCartao,
    this.forte = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool forte;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final borda = BorderRadius.circular(radius);
    if (t.altoContraste) {
      // Sem desfoque nem transparência: cartão sólido com borda de 2 px.
      return Container(
        padding: padding,
        decoration: BoxDecoration(
          color: forte ? t.vidroForte : t.vidroNormal,
          borderRadius: borda,
          border: Border.all(color: t.vidroBorda, width: 2),
        ),
        child: child,
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: borda, boxShadow: t.sombraCartao),
      child: ClipRRect(
        borderRadius: borda,
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: AgendaDims.desfoqueVidro,
            sigmaY: AgendaDims.desfoqueVidro,
          ),
          child: CustomPaint(
            foregroundPainter: figma.InnerShadowPainter(
              borda,
              [
                BoxShadow(
                  color: t.relevoBrilho,
                  offset: const Offset(0, 1.5),
                  blurRadius: 0,
                ),
                BoxShadow(
                  color: t.relevoSombraBaixa,
                  offset: const Offset(0, -2),
                  blurRadius: 3,
                ),
              ],
            ),
            child: Container(
              padding: padding,
              decoration: BoxDecoration(
                color: forte ? t.vidroForte : t.vidroNormal,
                borderRadius: borda,
                border: Border.all(color: t.vidroBorda, width: 1),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Campo "afundado" com rótulo e mensagem de erro opcional.
class InsetField extends StatefulWidget {
  const InsetField({
    super.key,
    required this.label,
    this.valor = '',
    this.hint,
    this.obscure = false,
    this.trailing,
    this.erro,
    this.keyboardType,
    this.onChanged,
    this.controller,
    this.readOnly = false,
    this.onTap,
    this.enabled = true,
  });

  final bool enabled;
  final String label;
  final String valor;
  final String? hint;
  final bool obscure;
  final Widget? trailing;
  final String? erro;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final TextEditingController? controller;
  final bool readOnly;
  final VoidCallback? onTap;

  @override
  State<InsetField> createState() => _InsetFieldState();
}

class _InsetFieldState extends State<InsetField> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.valor);

  late final FocusNode _foco = FocusNode()..addListener(_aoMudarFoco);

  bool _visivel = false;

  void _aoMudarFoco() => setState(() {});

  @override
  void dispose() {
    _foco.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final temErro = widget.erro != null;
    final comFoco = _foco.hasFocus && !temErro;
    return Opacity(
      opacity: widget.enabled ? 1 : 0.5,
      child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 6),
          child: Text(widget.label, style: AgendaText.rotulo(t)),
        ),
        CustomPaint(
          foregroundPainter: figma.InnerShadowPainter(
            BorderRadius.circular(AgendaDims.raioCampo),
            [
              BoxShadow(
                color: t.campoSombra,
                offset: const Offset(0, 3),
                blurRadius: 5,
              ),
              BoxShadow(
                color: t.campoLip,
                offset: const Offset(0, -1),
                blurRadius: 0,
              ),
            ],
          ),
          child: Container(
            height: alturaAcessivel(context, 48),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: t.campoFundo,
              borderRadius: BorderRadius.circular(AgendaDims.raioCampo),
              border: Border.all(
                color: temErro
                    ? t.estadoErro
                    : comFoco
                        ? t.acentoBase
                        : t.campoBorda,
                width: temErro || comFoco ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    label: widget.label,
                    hint: widget.erro,
                    child: TextField(
                    focusNode: _foco,
                    enabled: widget.enabled,
                    controller: widget.controller ?? _controller,
                    obscureText: widget.obscure && !_visivel,
                    keyboardType: widget.keyboardType,
                    onChanged: widget.onChanged,
                    cursorColor: t.acentoBase,
                    readOnly: widget.readOnly,
                    onTap: widget.onTap,
                    style: AgendaText.corpo(t),
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      hintText: widget.hint,
                      hintStyle: TextStyle(color: t.textoFraco, fontSize: 15),
                    ),
                  ),
                  ),
                ),
                if (widget.obscure)
                  Semantics(
                    button: true,
                    label: _visivel ? 'Ocultar senha' : 'Mostrar senha',
                    excludeSemantics: true,
                    child: InkResponse(
                      radius: 24,
                      onTap: widget.enabled
                          ? () => setState(() => _visivel = !_visivel)
                          : null,
                      child: SizedBox(
                        width: AgendaDims.alvoMinimo,
                        height: AgendaDims.alvoMinimo,
                        child: Icon(
                          _visivel
                              ? Icons.visibility_off_rounded
                              : Icons.visibility_rounded,
                          size: 20,
                          color: t.textoSuave,
                        ),
                      ),
                    ),
                  )
                else if (widget.trailing != null)
                  widget.trailing!,
              ],
            ),
          ),
        ),
        if (temErro)
          Padding(
            padding: const EdgeInsets.only(left: 4, top: 6),
            child: Row(
              children: [
                Icon(Icons.error_outline, size: 16, color: t.estadoErro),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    widget.erro!,
                    style: TextStyle(
                      color: t.textoPrincipal,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
      ),
    );
  }
}

/// Botão primário com relevo. `perigo` usa a cor de erro (excluir, sair).
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.perigo = false,
    this.icone,
    this.altura = 54,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool perigo;
  final IconData? icone;
  final double altura;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final ativo = onPressed != null;
    final cor = perigo ? t.estadoErro : t.acentoBase;
    final sobre = perigo ? AgendaContraste.sobre(t.estadoErro) : t.acentoSobre;
    final borda = BorderRadius.circular(AgendaDims.raioBotao);
    return Semantics(
      button: true,
      enabled: ativo,
      label: label,
      excludeSemantics: true,
      child: Opacity(
        opacity: ativo ? 1 : 0.45,
        child: FocusRing(
          raio: AgendaDims.raioBotao,
          child: Container(
            height: alturaAcessivel(context, altura),
            decoration: BoxDecoration(
              color: cor,
              borderRadius: borda,
              boxShadow: ativo ? t.sombraBotao : null,
              border: Border.all(color: sobre.withValues(alpha: 0.22)),
            ),
            child: CustomPaint(
              foregroundPainter: figma.InnerShadowPainter(
                borda,
                [
                  BoxShadow(
                    color: t.acentoBrilho,
                    offset: const Offset(0, 2),
                    blurRadius: 0,
                  ),
                  BoxShadow(
                    color: t.acentoBaseEscura,
                    offset: const Offset(0, -3),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: borda,
                  onTap: onPressed,
                  // pressed: realce visível ao tocar
                  highlightColor: sobre.withValues(alpha: 0.20),
                  splashColor: sobre.withValues(alpha: 0.28),
                  hoverColor: sobre.withValues(alpha: 0.14),
                  focusColor: sobre.withValues(alpha: 0.20),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (icone != null) ...[
                              Icon(icone, size: 18, color: sobre),
                              const SizedBox(width: 8),
                            ],
                            Text(
                              label,
                              style: TextStyle(
                                color: sobre,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Botão secundário de vidro. `cor` muda a cor do texto (ex.: estadoErro).
class GlassButton extends StatelessWidget {
  const GlassButton({
    super.key,
    required this.label,
    this.onPressed,
    this.cor,
    this.altura = 50,
    this.rotuloSemantico,
  });

  final String label;

  /// Texto lido pelo leitor de tela, ex.: "Data: 29/11" (padrão: [label]).
  final String? rotuloSemantico;
  final VoidCallback? onPressed;
  final Color? cor;
  final double altura;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final ativo = onPressed != null;
    final borda = BorderRadius.circular(AgendaDims.raioBotao);
    return Semantics(
      button: true,
      enabled: ativo,
      label: rotuloSemantico ?? label,
      excludeSemantics: true,
      child: Opacity(
        opacity: ativo ? 1 : 0.45,
        child: FocusRing(
          raio: AgendaDims.raioBotao,
          child: Container(
            height: alturaAcessivel(context, altura),
            decoration: BoxDecoration(
              color: t.vidroNormal,
              borderRadius: borda,
              border: Border.all(color: t.vidroBorda),
              boxShadow: [
                BoxShadow(
                  color: t.sombraCor.withValues(alpha: t.escuro ? 0.30 : 0.10),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: borda,
                onTap: onPressed,
                highlightColor: t.textoPrincipal.withValues(alpha: 0.10),
                splashColor: t.textoPrincipal.withValues(alpha: 0.14),
                hoverColor: t.textoPrincipal.withValues(alpha: 0.08),
                focusColor: t.textoPrincipal.withValues(alpha: 0.12),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        label,
                        style: TextStyle(
                          // Texto de botão secundário: cor principal (mais
                          // contraste) quando não é de perigo.
                          color: cor ?? t.textoPrincipal,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Toggle com botão físico (knob) em relevo.
class PhysicalToggle extends StatelessWidget {
  const PhysicalToggle({
    super.key,
    required this.valor,
    this.onChanged,
    this.rotulo,
  });

  final bool valor;
  final ValueChanged<bool>? onChanged;

  /// Nome lido pelo leitor de tela (ex.: "Notificações").
  final String? rotulo;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final ativo = onChanged != null;
    return Semantics(
      toggled: valor,
      enabled: ativo,
      label: rotulo,
      excludeSemantics: true,
      onTap: ativo ? () => onChanged!(!valor) : null,
      child: Opacity(
        opacity: ativo ? 1 : 0.5,
        child: SizedBox(
          height: AgendaDims.alvoMinimo,
          child: Center(
            child: FocusRing(
              raio: 17,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: ativo ? () => onChanged!(!valor) : null,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 60,
                    height: 34,
                    padding: const EdgeInsets.all(3),
                    alignment:
                        valor ? Alignment.centerRight : Alignment.centerLeft,
                    decoration: BoxDecoration(
                      color: valor ? t.estadoLivre : t.campoFundo,
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(color: t.campoBorda),
                    ),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: t.superficieKnob,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: t.sombraCor
                                .withValues(alpha: t.escuro ? 0.5 : 0.28),
                            blurRadius: 5,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Avatar circular com a cor fixa do membro.
class MemberAvatar extends StatelessWidget {
  const MemberAvatar({
    super.key,
    required this.nome,
    required this.cor,
    this.tamanho = 40,
  });

  final String nome;
  final Color cor;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final inicial = nome.isEmpty ? '?' : nome.characters.first.toUpperCase();
    // Cor da inicial calculada pelo contraste (branco falhava nas cores claras).
    final sobre = AgendaContraste.sobre(cor);
    return Semantics(
      label: nome.isEmpty ? 'Membro' : nome,
      image: true,
      excludeSemantics: true,
      child: Container(
        width: tamanho,
        height: tamanho,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: cor,
          shape: BoxShape.circle,
          border: Border.all(color: t.superficieKnob.withValues(alpha: 0.6)),
        ),
        child: Text(
          inicial,
          style: TextStyle(
            color: sobre,
            fontSize: tamanho * 0.42,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// Chip de membro (avatar + nome) com estados selecionado/não selecionado.
/// O estado não depende só da cor: o selecionado mostra um ✓ e borda grossa.
class MemberChip extends StatelessWidget {
  const MemberChip({
    super.key,
    required this.nome,
    required this.cor,
    required this.selecionado,
    this.onTap,
  });

  final String nome;
  final Color cor;
  final bool selecionado;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final ativo = onTap != null;
    return Semantics(
      button: true,
      selected: selecionado,
      enabled: ativo,
      label: nome,
      excludeSemantics: true,
      child: Opacity(
        opacity: ativo ? 1 : 0.45,
        child: FocusRing(
          raio: AgendaDims.alvoMinimo / 2,
          child: Material(
            color: selecionado ? t.acentoSuave : t.vidroNormal,
            shape: StadiumBorder(
              side: BorderSide(
                color: selecionado ? t.acentoBase : t.vidroBorda,
                width: selecionado ? 2 : 1,
              ),
            ),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: onTap,
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(minHeight: AgendaDims.alvoMinimo),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 6, 14, 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      MemberAvatar(nome: nome, cor: cor, tamanho: 32),
                      const SizedBox(width: AgendaDims.espaco8),
                      Flexible(
                        child: Text(
                          nome,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AgendaText.corpo(t),
                        ),
                      ),
                      if (selecionado) ...[
                        const SizedBox(width: AgendaDims.espaco8),
                        Icon(Icons.check_rounded,
                            size: 20, color: t.textoPrincipal),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Botão redondo de vidro (voltar, fechar).
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icone,
    this.onTap,
    this.rotulo,
    this.mostrarNome = false,
  });

  final IconData icone;
  final VoidCallback? onTap;

  /// Nome lido pelo leitor de tela e exibido como tooltip.
  final String? rotulo;

  /// Mostra o nome escrito embaixo do ícone (o ícone sozinho não basta).
  final bool mostrarNome;

  String get _rotulo {
    if (rotulo != null) return rotulo!;
    if (icone == Icons.chevron_left_rounded ||
        icone == Icons.arrow_back_rounded) {
      return 'Voltar';
    }
    if (icone == Icons.close_rounded) return 'Fechar';
    if (icone == Icons.ios_share_rounded) return 'Compartilhar';
    if (icone == Icons.logout_rounded) return 'Sair';
    if (icone == Icons.group_outlined) return 'Membros';
    return 'Botão';
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final botao = Semantics(
      button: true,
      enabled: onTap != null,
      label: _rotulo,
      excludeSemantics: true,
      child: Tooltip(
        message: _rotulo,
        child: FocusRing(
          raio: AgendaDims.alvoMinimo / 2,
          // O desenho continua com 40 px; a área de toque tem 48 px.
          child: InkResponse(
            onTap: onTap,
            radius: AgendaDims.alvoMinimo / 2,
            highlightColor: t.textoPrincipal.withValues(alpha: 0.10),
            child: SizedBox(
              width: AgendaDims.alvoMinimo,
              height: AgendaDims.alvoMinimo,
              child: Center(
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: t.vidroForte,
                    shape: BoxShape.circle,
                    border: Border.all(color: t.vidroBorda),
                  ),
                  child: Icon(icone, size: 22, color: t.textoPrincipal),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    // Em tela estreita o nome escrito não cabe: fica só o nome para o leitor
    // de tela e o tooltip (o Semantics acima continua).
    final larga = MediaQuery.sizeOf(context).width >= 400;
    if (!mostrarNome || !larga) return botao;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        botao,
        ExcludeSemantics(
          child: Text(
            _rotulo,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: t.textoPrincipal,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

/// Logo do app: círculo de vidro com o ícone de calendário e check
/// ("horário livre confirmado"). Nome: [Identidade.nome].
class AppMark extends StatelessWidget {
  const AppMark({super.key, this.tamanho = 96});

  final double tamanho;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      label: Identidade.nome,
      image: true,
      excludeSemantics: true,
      child: Container(
        width: tamanho,
        height: tamanho,
        decoration: BoxDecoration(
          color: t.vidroForte,
          shape: BoxShape.circle,
          border: Border.all(color: t.vidroBorda),
          boxShadow: t.sombraCartao,
        ),
        child: Icon(Icons.event_available_rounded,
            size: tamanho * 0.46, color: t.acentoBase),
      ),
    );
  }
}

/// Cabeçalho de tela: botão à esquerda opcional, título, subtítulo e ação à direita.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.titulo,
    this.subtitulo,
    this.leading,
    this.trailing,
  });

  final String titulo;
  final String? subtitulo;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (leading != null) ...[
          leading!,
          const SizedBox(height: 16),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text(titulo, style: AgendaText.titulo(t))),
            if (trailing != null) trailing!,
          ],
        ),
        if (subtitulo != null) ...[
          const SizedBox(height: 8),
          Text(subtitulo!, style: AgendaText.subtitulo(t)),
        ],
      ],
    );
  }
}

/// Estrutura padrão de tela: fundo, área segura, rolagem e tab bar opcional.
class ScreenScaffold extends StatelessWidget {
  const ScreenScaffold({
    super.key,
    required this.children,
    this.header,
    this.tabIndex,
    this.onTab,
    this.floatingAction,
    this.larguraMax,
    this.corpoFixo = false,
  });

  final List<Widget> children;
  final Widget? header;
  final int? tabIndex;
  final ValueChanged<int>? onTab;
  final Widget? floatingAction;

  /// Largura máxima do conteúdo. Padrão: 1280 no desktop, 640 nas demais.
  final double? larguraMax;

  /// No desktop, o corpo não rola: quem usa decide a rolagem (ex.: painéis
  /// que rolam separados, com [GridPaineis]). No celular rola normalmente.
  final bool corpoFixo;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    // Desktop: menu lateral no lugar da tab bar (só nas telas principais).
    final desktop = tabIndex != null && AgendaBreakpoints.desktop(context);
    final comTabBar = tabIndex != null && !desktop;
    // A tab bar cresce com o tamanho do texto: sobe a rolagem e o botão "+".
    final extraBarra = alturaAcessivel(context, 52) - 52;
    final margem =
        desktop ? AgendaBreakpoints.margemDesktop : AgendaDims.espaco24;
    final largura = larguraMax ??
        (desktop
            ? AgendaBreakpoints.larguraMaxima
            : AgendaBreakpoints.larguraColuna);

    final conteudo = Stack(
      children: [
        Positioned.fill(
          child: () {
            final corpo = Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: largura),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (header != null) header!,
                    ...children,
                  ],
                ),
              ),
            );
            if (corpoFixo && desktop) {
              return Padding(
                padding: EdgeInsets.fromLTRB(margem, 16, margem, 24),
                child: corpo,
              );
            }
            return SingleChildScrollView(
              padding:
                  EdgeInsets.fromLTRB(margem, 16, margem, comTabBar ? 108 + extraBarra : 24),
              child: corpo,
            );
          }(),
        ),
        if (floatingAction != null)
          Positioned(
            right: desktop ? AgendaBreakpoints.margemDesktop : 34,
            bottom: comTabBar ? 92 + extraBarra : 24,
            child: floatingAction!,
          ),
        if (comTabBar)
          Positioned(
            left: 0,
            right: 0,
            bottom: 12,
            child: Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: AgendaBreakpoints.larguraColuna),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: GlassTabBar(selected: tabIndex!, onTap: onTab),
                ),
              ),
            ),
          ),
      ],
    );

    return Scaffold(
      backgroundColor: t.fundoBase,
      body: AgendaBackground(
        child: SafeArea(
          child: desktop
              ? Row(
                  // Sidebar colada à esquerda, de cima a baixo.
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SideMenu(
                      selected: tabIndex!,
                      onTap: onTab,
                      compacto: !AgendaBreakpoints.menuCompleto(context),
                    ),
                    Expanded(child: conteudo),
                  ],
                )
              : conteudo,
        ),
      ),
    );
  }
}

/// Barra de abas flutuante: Agenda, Grupos, Livres, Perfil.
class GlassTabBar extends StatelessWidget {
  const GlassTabBar({super.key, required this.selected, this.onTap});

  final int selected;
  final ValueChanged<int>? onTap;

  static const itens = <NavItem>[
    NavItem(Icons.calendar_today_outlined, 'Agenda'),
    NavItem(Icons.group_outlined, 'Grupos'),
    NavItem(Icons.schedule, 'Livres'),
    NavItem(Icons.person_outline, 'Perfil'),
  ];

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return GlassCard(
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          for (var i = 0; i < itens.length; i++)
            Expanded(
              child: Semantics(
                button: true,
                selected: i == selected,
                label: itens[i].nome,
                excludeSemantics: true,
                child: FocusRing(
                  raio: 22,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: onTap == null ? null : () => onTap!(i),
                    child: Container(
                  height: alturaAcessivel(context, 52),
                  decoration: BoxDecoration(
                    color: i == selected ? t.acentoSuave : Colors.transparent,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        itens[i].icone,
                        size: 20,
                        color: i == selected ? t.acentoBase : t.textoSuave,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        itens[i].nome,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color:
                              i == selected ? t.textoPrincipal : t.textoSuave,
                        ),
                      ),
                    ],
                  ),
                ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Destino de navegação principal (usado na tab bar e no menu lateral).
class NavItem {
  const NavItem(this.icone, this.nome);
  final IconData icone;
  final String nome;
}

enum BannerTipo { erro, info, ok }

/// Faixa de aviso (erro de rede, código inválido, informações).
class StatusBanner extends StatelessWidget {
  const StatusBanner({
    super.key,
    required this.texto,
    this.tipo = BannerTipo.info,
    this.icone,
    this.acao,
    this.onAcao,
  });

  final String texto;
  final BannerTipo tipo;
  final IconData? icone;
  final String? acao;
  final VoidCallback? onAcao;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final Color cor;
    final IconData iconePadrao;
    switch (tipo) {
      case BannerTipo.erro:
        cor = t.estadoErro;
        iconePadrao = Icons.error_outline;
      case BannerTipo.ok:
        cor = t.estadoLivre;
        iconePadrao = Icons.check_circle_outline;
      case BannerTipo.info:
        cor = t.acentoBase;
        iconePadrao = Icons.info_outline;
    }
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cor.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(AgendaDims.raioCampo + 2),
        border: Border.all(color: cor.withValues(alpha: 0.55)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone ?? iconePadrao, size: 20, color: cor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(texto,
                    style: TextStyle(
                        color: t.textoPrincipal, fontSize: 13, height: 1.35)),
                if (acao != null) ...[
                  const SizedBox(height: 4),
                  Semantics(
                    button: true,
                    label: acao,
                    excludeSemantics: true,
                    child: InkWell(
                      onTap: onAcao,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 44),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            acao!,
                            style: TextStyle(
                              color: t.textoPrincipal,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Cartão de informação com ícone "i" (avisos de privacidade, RN07, RN12).
class InfoNote extends StatelessWidget {
  const InfoNote({super.key, required this.texto, this.icone = Icons.info_outline});

  final String texto;
  final IconData icone;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return GlassCard(
      padding: const EdgeInsets.all(16),
      radius: 22,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration:
                BoxDecoration(color: t.acentoSuave, shape: BoxShape.circle),
            child: Icon(icone, size: 16, color: t.acentoBase),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(texto, style: AgendaText.corpoSuave(t))),
        ],
      ),
    );
  }
}

/// Estado vazio: ícone em vidro, título, texto e ações.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icone,
    required this.titulo,
    required this.texto,
    this.acoes = const [],
  });

  final IconData icone;
  final String titulo;
  final String texto;
  final List<Widget> acoes;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration:
                BoxDecoration(color: t.acentoSuave, shape: BoxShape.circle),
            child: Icon(icone, size: 34, color: t.acentoBase),
          ),
          const SizedBox(height: 18),
          Text(
            titulo,
            textAlign: TextAlign.center,
            style: AgendaText.titulo2(t),
          ),
          const SizedBox(height: 8),
          Text(texto,
              textAlign: TextAlign.center, style: AgendaText.corpoSuave(t)),
          if (acoes.isNotEmpty) ...[
            const SizedBox(height: 24),
            for (var i = 0; i < acoes.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              acoes[i],
            ],
          ],
        ],
      ),
    );
  }
}

/// Sugestão de horário livre em comum.
class FreeSlotCard extends StatelessWidget {
  const FreeSlotCard({
    super.key,
    required this.intervalo,
    required this.duracao,
  });

  final String intervalo;
  final String duracao;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return GlassCard(
      padding: const EdgeInsets.all(16),
      radius: 24,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: t.estadoLivre.withValues(alpha: 0.28),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check_rounded, color: t.estadoLivre),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  intervalo,
                  style: AgendaText.titulo3(t),
                ),
                Text(duracao, style: AgendaText.corpoSuave(t)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Pontos de quebra e medidas do layout responsivo.
/// Celular: 4 colunas, margem 24, espaço entre colunas 16.
/// Desktop (>= 900 px): 12 colunas, margem 32, espaço entre colunas 24,
/// conteúdo com largura máxima de 1280 e menu lateral de 248.
class AgendaBreakpoints {
  AgendaBreakpoints._();

  static const double desktopMinimo = 900;
  static const double larguraColuna = 640;
  static const double larguraMaxima = 1280;
  static const double larguraMenu = 240;
  static const double larguraMenuCompacto = 76;
  static const double larguraMenuCompletoMin = 1280;
  static const double larguraPainelDia = 340;
  static const double margemDesktop = 32;

  static bool desktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= desktopMinimo;

  /// Sidebar com rótulos (>= 1280). Entre 900 e 1279 ela vira uma coluna só
  /// de ícones, para o calendário não ficar espremido.
  static bool menuCompleto(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= larguraMenuCompletoMin;

  /// Largura do painel de detalhes do dia.
  static double painelDia(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    if (w >= larguraMenuCompletoMin) return larguraPainelDia;
    return w >= 1100 ? 320 : 300;
  }
}

/// Item da grade: ocupa [desktop] de 12 colunas no desktop e [mobile] de 4
/// no celular (padrão: largura total).
class GridItem {
  const GridItem({required this.child, this.desktop = 12, this.mobile = 4});

  final Widget child;
  final int desktop;
  final int mobile;
}

/// Grade de colunas (12 no desktop, 4 no celular).
class AgendaGrid extends StatelessWidget {
  const AgendaGrid({super.key, required this.itens});

  final List<GridItem> itens;

  @override
  Widget build(BuildContext context) {
    final desktop = AgendaBreakpoints.desktop(context);
    final colunas = desktop ? 12 : 4;
    final calha = desktop ? AgendaDims.espaco24 : AgendaDims.espaco16;
    return LayoutBuilder(
      builder: (context, c) {
        // -0,01 evita quebra de linha por erro de arredondamento.
        final coluna = (c.maxWidth - calha * (colunas - 1)) / colunas - 0.01;
        return Wrap(
          spacing: calha,
          runSpacing: calha,
          children: [
            for (final i in itens)
              SizedBox(
                width: () {
                  final span = (desktop ? i.desktop : i.mobile).clamp(1, colunas);
                  return coluna * span + calha * (span - 1);
                }(),
                child: i.child,
              ),
          ],
        );
      },
    );
  }
}

/// Menu lateral do desktop (substitui a tab bar): barra colada à esquerda,
/// em altura total, com a navegação no topo e o usuário no rodapé.
/// [compacto] mostra só ícones (larguras entre 900 e 1279).
class SideMenu extends StatelessWidget {
  const SideMenu({
    super.key,
    required this.selected,
    this.onTap,
    this.compacto = false,
  });

  final int selected;
  final ValueChanged<int>? onTap;
  final bool compacto;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final largura = compacto
        ? AgendaBreakpoints.larguraMenuCompacto
        : AgendaBreakpoints.larguraMenu;
    // Fundo praticamente sólido: a sidebar é uma estrutura, não um card.
    final fundo = Color.alphaBlend(t.vidroForte, t.fundoBase);
    // As 3 primeiras abas ficam no topo; "Perfil" é o bloco do usuário no rodapé.
    const navegacao = 3;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Navegação principal',
      child: Container(
        width: largura,
        decoration: BoxDecoration(
          color: fundo,
          border: Border(right: BorderSide(color: t.vidroBorda)),
        ),
        padding: EdgeInsets.fromLTRB(compacto ? 12 : 16, 24, compacto ? 12 : 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (compacto)
              const Center(child: AppMark(tamanho: 44))
            else
              Row(
                children: [
                  const AppMark(tamanho: 44),
                  const SizedBox(width: AgendaDims.espaco12),
                  Expanded(
                    child: Text(
                      Identidade.nome,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AgendaText.titulo3(t),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: AgendaDims.espaco24 + 8),
            for (var i = 0; i < navegacao; i++) ...[
              if (i > 0) const SizedBox(height: AgendaDims.espaco4),
              _SideMenuItem(
                item: GlassTabBar.itens[i],
                selecionado: i == selected,
                compacto: compacto,
                onTap: onTap == null ? null : () => onTap!(i),
              ),
            ],
            const Spacer(),
            Divider(height: 1, thickness: 1, color: t.vidroBorda),
            const SizedBox(height: AgendaDims.espaco12),
            _SideMenuUsuario(
              selecionado: selected == navegacao,
              compacto: compacto,
              onTap: onTap == null ? null : () => onTap!(navegacao),
            ),
          ],
        ),
      ),
    );
  }
}

class _SideMenuItem extends StatelessWidget {
  const _SideMenuItem({
    required this.item,
    required this.selecionado,
    required this.compacto,
    this.onTap,
  });

  final NavItem item;
  final bool selecionado;
  final bool compacto;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final raio = BorderRadius.circular(AgendaDims.raioCampo);
    final icone = Icon(
      item.icone,
      size: 22,
      color: selecionado ? t.acentoBase : t.textoSuave,
    );
    return Semantics(
      button: true,
      selected: selecionado,
      label: item.nome,
      excludeSemantics: true,
      child: Tooltip(
        message: compacto ? item.nome : '',
        child: FocusRing(
          raio: AgendaDims.raioCampo,
          child: Material(
            color: selecionado ? t.acentoSuave : Colors.transparent,
            borderRadius: raio,
            child: InkWell(
              borderRadius: raio,
              onTap: onTap,
              hoverColor: t.textoPrincipal.withValues(alpha: 0.08),
              focusColor: t.textoPrincipal.withValues(alpha: 0.10),
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(minHeight: AgendaDims.alvoMinimo + 4),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AgendaDims.espaco12),
                  child: compacto
                      ? Center(child: icone)
                      : Row(
                          children: [
                            icone,
                            const SizedBox(width: AgendaDims.espaco12),
                            Text(
                              item.nome,
                              style: AgendaText.corpo(t).copyWith(
                                fontWeight: selecionado
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: selecionado
                                    ? t.textoPrincipal
                                    : t.textoSuave,
                              ),
                            ),
                            if (selecionado) ...[
                              const Spacer(),
                              Container(
                                width: 4,
                                height: 20,
                                decoration: BoxDecoration(
                                  color: t.acentoBase,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ],
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Avatar + nome do usuário no rodapé da sidebar. Abre a aba Perfil.
class _SideMenuUsuario extends StatelessWidget {
  const _SideMenuUsuario({
    required this.selecionado,
    required this.compacto,
    this.onTap,
  });

  final bool selecionado;
  final bool compacto;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final nome = AuthService.nome;
    final email = AuthService.email;
    final raio = BorderRadius.circular(AgendaDims.raioCampo);
    final avatar = MemberAvatar(nome: nome, cor: t.minhaCor, tamanho: 40);
    return Semantics(
      button: true,
      selected: selecionado,
      label: 'Perfil de $nome',
      excludeSemantics: true,
      child: Tooltip(
        message: compacto ? nome : '',
        child: FocusRing(
          raio: AgendaDims.raioCampo,
          child: Material(
            color: selecionado ? t.acentoSuave : Colors.transparent,
            borderRadius: raio,
            child: InkWell(
              borderRadius: raio,
              onTap: onTap,
              hoverColor: t.textoPrincipal.withValues(alpha: 0.08),
              focusColor: t.textoPrincipal.withValues(alpha: 0.10),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: compacto ? 0 : 8,
                  vertical: 8,
                ),
                child: compacto
                    ? Center(child: avatar)
                    : Row(
                        children: [
                          avatar,
                          const SizedBox(width: AgendaDims.espaco12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  nome,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AgendaText.corpo(t).copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (email.isNotEmpty)
                                  Text(
                                    email,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AgendaText.corpoSuave(t)
                                        .copyWith(fontSize: 12),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Área clicável com comportamento de desktop: cursor de mão, realce ao
/// passar o mouse, foco visível e ativação por Enter/Espaço. Use no lugar de
/// `GestureDetector` para tudo que o mouse pode clicar.
class Clicavel extends StatefulWidget {
  const Clicavel({
    super.key,
    required this.child,
    this.onTap,
    this.raio = 14,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double raio;

  @override
  State<Clicavel> createState() => _ClicavelState();
}

class _ClicavelState extends State<Clicavel> {
  bool _hover = false;
  bool _foco = false;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final ativo = widget.onTap != null;
    return Semantics(
      button: ativo,
      enabled: ativo,
      child: FocusableActionDetector(
        enabled: ativo,
        mouseCursor:
            ativo ? SystemMouseCursors.click : MouseCursor.defer,
        onShowHoverHighlight: (v) => setState(() => _hover = v),
        onShowFocusHighlight: (v) => setState(() => _foco = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              color: _hover && ativo
                  ? t.textoPrincipal.withValues(alpha: 0.07)
                  : null,
              borderRadius: BorderRadius.circular(widget.raio),
              border: _foco
                  ? Border.all(color: t.textoPrincipal, width: 2.5)
                  : null,
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Painéis lado a lado na grade de 12 colunas (cada [GridItem.desktop] é o
/// número de colunas). Cada painel rola sozinho, então o calendário fica
/// sempre à vista enquanto a lista do dia rola. Deve ficar dentro de um
/// [Expanded] (use com `ScreenScaffold.corpoFixo`).
class GridPaineis extends StatelessWidget {
  const GridPaineis({super.key, required this.paineis});

  final List<GridItem> paineis;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < paineis.length; i++) ...[
          if (i > 0) const SizedBox(width: AgendaDims.espaco24),
          Expanded(
            flex: paineis[i].desktop,
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(right: AgendaDims.espaco8),
              child: paineis[i].child,
            ),
          ),
        ],
      ],
    );
  }
}


/// Campo com o nome escrito em cima (ex.: "Data", "Horário de início").
class CampoRotulado extends StatelessWidget {
  const CampoRotulado({super.key, required this.rotulo, required this.child});

  final String rotulo;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 6),
          child: ExcludeSemantics(
            child: Text(rotulo, style: AgendaText.rotulo(t)),
          ),
        ),
        child,
      ],
    );
  }
}
