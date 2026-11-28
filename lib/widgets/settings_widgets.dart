import 'package:flutter/material.dart';

import '../models/modelos.dart';
import '../theme/agenda_theme.dart';
import 'agenda_widgets.dart';

/// Cabeçalho de seção ("PERFIL", "APARÊNCIA"...). Lido como título pelo leitor
/// de tela.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AgendaDims.espaco8,
        AgendaDims.espaco24,
        AgendaDims.espaco8,
        AgendaDims.espaco8,
      ),
      child: Semantics(
        header: true,
        child: Text(texto, style: AgendaText.rotulo(t)),
      ),
    );
  }
}

/// Linha de configuração: ícone, título, subtítulo e, à direita, um toggle,
/// uma seta (padrão quando há [onTap]) ou um [trailing] qualquer.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.icone,
    required this.titulo,
    this.subtitulo,
    this.trailing,
    this.onTap,
    this.perigo = false,
  });

  final IconData icone;
  final String titulo;
  final String? subtitulo;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool perigo;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final corIcone = perigo ? t.estadoErro : t.acentoBase;
    final fim = trailing ??
        (onTap != null
            ? Icon(Icons.chevron_right_rounded, color: t.textoSuave)
            : null);
    return Semantics(
      button: onTap != null,
      label: titulo,
      hint: subtitulo,
      excludeSemantics: trailing == null,
      child: FocusRing(
        raio: AgendaDims.raioCampo,
        child: InkWell(
          borderRadius: BorderRadius.circular(AgendaDims.raioCampo),
          onTap: onTap,
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(minHeight: AgendaDims.alvoMinimo + 8),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AgendaDims.espaco8,
                vertical: AgendaDims.espaco8,
              ),
              child: Row(
                children: [
                  Icon(icone, size: 22, color: corIcone),
                  const SizedBox(width: AgendaDims.espaco16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          titulo,
                          style: AgendaText.corpo(t).copyWith(
                            color: perigo ? t.textoPrincipal : null,
                          ),
                        ),
                        if (subtitulo != null) ...[
                          const SizedBox(height: 2),
                          Text(subtitulo!, style: AgendaText.corpoSuave(t)),
                        ],
                      ],
                    ),
                  ),
                  if (fim != null) fim,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pílula de escolha única (usada no seletor de pronome). O selecionado
/// mostra ✓ e borda grossa, então não depende só da cor.
class OptionPill extends StatelessWidget {
  const OptionPill({
    super.key,
    required this.rotulo,
    required this.selecionado,
    required this.onTap,
  });

  final String rotulo;
  final bool selecionado;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      selected: selecionado,
      inMutuallyExclusiveGroup: true,
      label: rotulo,
      excludeSemantics: true,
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
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (selecionado) ...[
                      Icon(Icons.check_rounded,
                          size: 18, color: t.textoPrincipal),
                      const SizedBox(width: AgendaDims.espaco8),
                    ],
                    Text(rotulo, style: AgendaText.corpo(t)),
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

/// Seletor de pronome (escolha única entre as opções do perfil).
class PronomeSelector extends StatelessWidget {
  const PronomeSelector({
    super.key,
    required this.valor,
    required this.onChanged,
  });

  final Pronome valor;
  final ValueChanged<Pronome>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AgendaDims.espaco8,
      runSpacing: AgendaDims.espaco8,
      children: [
        for (final p in Pronome.values)
          OptionPill(
            rotulo: p.rotulo,
            selecionado: p == valor,
            onTap: onChanged == null ? null : () => onChanged!(p),
          ),
      ],
    );
  }
}

/// Escolha da cor do avatar entre as cores de membro do tema.
class CorAvatarSelector extends StatelessWidget {
  const CorAvatarSelector({
    super.key,
    required this.indice,
    required this.onChanged,
  });

  final int indice;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Row(
      children: [
        for (var i = 0; i < 3; i++)
          Padding(
            padding: const EdgeInsets.only(right: AgendaDims.espaco8),
            child: Semantics(
              button: true,
              selected: i == indice,
              inMutuallyExclusiveGroup: true,
              label: 'Cor ${i + 1}',
              excludeSemantics: true,
              child: FocusRing(
                raio: AgendaDims.alvoMinimo / 2,
                child: InkResponse(
                  onTap: onChanged == null ? null : () => onChanged!(i),
                  radius: AgendaDims.alvoMinimo / 2,
                  child: SizedBox(
                    width: AgendaDims.alvoMinimo,
                    height: AgendaDims.alvoMinimo,
                    child: Center(
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: t.membro(i),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: i == indice
                                ? t.textoPrincipal
                                : t.vidroBorda,
                            width: i == indice ? 3 : 1,
                          ),
                        ),
                        child: i == indice
                            ? Icon(Icons.check_rounded,
                                size: 20,
                                color: AgendaContraste.sobre(t.membro(i)))
                            : null,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Linha "esqueleto" para carregar conteúdo dentro de um card.
class SkeletonLine extends StatefulWidget {
  const SkeletonLine({super.key, this.largura, this.altura = 16});

  final double? largura;
  final double altura;

  @override
  State<SkeletonLine> createState() => _SkeletonLineState();
}

class _SkeletonLineState extends State<SkeletonLine>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final parado = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: 'Carregando',
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) => Container(
          width: widget.largura,
          height: widget.altura,
          decoration: BoxDecoration(
            color: t.campoBorda
                .withValues(alpha: parado ? 0.6 : 0.35 + 0.4 * _c.value),
            borderRadius: BorderRadius.circular(widget.altura / 2),
          ),
        ),
      ),
    );
  }
}

/// Diálogo de confirmação (sair, excluir). Devolve true se a pessoa confirmou.
Future<bool> confirmarAcao(
  BuildContext context, {
  required String titulo,
  required String texto,
  required String confirmar,
  bool perigo = false,
}) async {
  final t = context.tokens;
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28),
      child: GlassCard(
        forte: true,
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(titulo,
                textAlign: TextAlign.center, style: AgendaText.titulo2(t)),
            const SizedBox(height: AgendaDims.espaco8),
            Text(texto,
                textAlign: TextAlign.center, style: AgendaText.corpoSuave(t)),
            const SizedBox(height: AgendaDims.espaco24),
            Row(
              children: [
                Expanded(
                  child: GlassButton(
                    label: 'Cancelar',
                    onPressed: () => Navigator.pop(ctx, false),
                  ),
                ),
                const SizedBox(width: AgendaDims.espaco12),
                Expanded(
                  child: PrimaryButton(
                    label: confirmar,
                    perigo: perigo,
                    onPressed: () => Navigator.pop(ctx, true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  return r == true;
}
