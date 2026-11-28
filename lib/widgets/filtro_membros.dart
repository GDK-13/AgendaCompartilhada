import 'package:flutter/material.dart';

import '../models/modelos.dart';
import '../theme/agenda_theme.dart';
import 'agenda_widgets.dart';
import 'settings_widgets.dart';

/// Resumo compacto do filtro de pessoas: um botão que abre a seleção
/// completa. Com poucas pessoas filtradas, mostra chips que se removem com
/// um toque. Escala para grupos grandes porque a lista fica no seletor.
class FiltroMembrosBar extends StatelessWidget {
  const FiltroMembrosBar({
    super.key,
    required this.membros,
    required this.selecionados,
    required this.cores,
    required this.carregando,
    required this.erro,
    required this.semSelecao,
    required this.onAbrir,
    required this.onRemover,
    required this.onTodos,
    required this.onTentarDeNovo,
  });

  final List<Membro> membros;
  final Set<String> selecionados;
  final Map<String, int> cores;
  final bool carregando;
  final String? erro;
  final bool semSelecao;
  final VoidCallback onAbrir;
  final ValueChanged<String> onRemover;
  final VoidCallback onTodos;
  final VoidCallback onTentarDeNovo;

  String get _resumo {
    final n = membros.length;
    if (selecionados.length == n) return 'Todo o grupo ($n)';
    if (selecionados.isEmpty) return 'Nenhuma pessoa';
    return '${selecionados.length} de $n pessoas';
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;

    if (carregando) {
      return const SkeletonLine(altura: 48);
    }
    if (erro != null) {
      return StatusBanner(
        texto: erro!,
        tipo: BannerTipo.erro,
        acao: 'Tentar de novo',
        onAcao: onTentarDeNovo,
      );
    }
    if (membros.isEmpty) return const SizedBox.shrink();

    final filtrando = selecionados.isNotEmpty &&
        selecionados.length < membros.length;
    final escolhidos = [
      for (final m in membros)
        if (selecionados.contains(m.usuarioId)) m,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          label: 'Filtrar pessoas: $_resumo',
          excludeSemantics: true,
          child: Clicavel(
            onTap: onAbrir,
            raio: AgendaDims.raioCampo,
            child: Container(
              constraints:
                  const BoxConstraints(minHeight: AgendaDims.alvoMinimo + 4),
              padding: const EdgeInsets.symmetric(
                horizontal: AgendaDims.espaco16,
                vertical: AgendaDims.espaco8,
              ),
              decoration: BoxDecoration(
                color: t.vidroNormal,
                borderRadius: BorderRadius.circular(AgendaDims.raioCampo),
                border: Border.all(color: t.vidroBorda),
              ),
              child: Row(
                children: [
                  Icon(Icons.tune_rounded, size: 22, color: t.acentoBase),
                  const SizedBox(width: AgendaDims.espaco12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Quem participa', style: AgendaText.rotulo(t)),
                        Text(_resumo, style: AgendaText.corpo(t)),
                      ],
                    ),
                  ),
                  Icon(Icons.expand_more_rounded, color: t.textoSuave),
                ],
              ),
            ),
          ),
        ),
        if (filtrando && escolhidos.length <= 4) ...[
          const SizedBox(height: AgendaDims.espaco8),
          Wrap(
            spacing: AgendaDims.espaco8,
            runSpacing: AgendaDims.espaco8,
            children: [
              for (final m in escolhidos)
                MemberChip(
                  nome: m.voce ? '${m.nome} (você)' : m.nome,
                  cor: t.membro(cores[m.usuarioId] ?? 0),
                  selecionado: true,
                  onTap: () => onRemover(m.usuarioId),
                ),
            ],
          ),
        ],
        if (semSelecao) ...[
          const SizedBox(height: AgendaDims.espaco12),
          StatusBanner(
            texto: 'Selecione pelo menos uma pessoa para ver os horários.',
            tipo: BannerTipo.erro,
            acao: 'Selecionar todo o grupo',
            onAcao: onTodos,
          ),
        ],
      ],
    );
  }
}

/// Seletor completo: busca, atalhos (Todos, Limpar, Inverter, Só eu) e a
/// lista com marcação. Devolve a nova seleção ou null se cancelar.
Future<Set<String>?> mostrarFiltroMembros(
  BuildContext context, {
  required List<Membro> membros,
  required Set<String> selecionados,
  required Map<String, int> cores,
}) {
  return showModalBottomSheet<Set<String>>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: context.tokens.scrim,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (_) => _FiltroSheet(
      membros: membros,
      inicial: selecionados,
      cores: cores,
    ),
  );
}

class _FiltroSheet extends StatefulWidget {
  const _FiltroSheet({
    required this.membros,
    required this.inicial,
    required this.cores,
  });

  final List<Membro> membros;
  final Set<String> inicial;
  final Map<String, int> cores;

  @override
  State<_FiltroSheet> createState() => _FiltroSheetState();
}

class _FiltroSheetState extends State<_FiltroSheet> {
  late Set<String> _sel = {...widget.inicial};
  String _busca = '';

  Iterable<String> get _todos => widget.membros.map((m) => m.usuarioId);

  List<Membro> get _visiveis {
    final q = _busca.trim().toLowerCase();
    if (q.isEmpty) return widget.membros;
    return [
      for (final m in widget.membros)
        if (m.nome.toLowerCase().contains(q)) m,
    ];
  }

  void _alternar(String id) => setState(() {
        if (!_sel.remove(id)) _sel.add(id);
      });

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final altura = MediaQuery.sizeOf(context).height * 0.85;
    final teclado = MediaQuery.viewInsetsOf(context).bottom;
    final visiveis = _visiveis;
    final total = widget.membros.length;

    return Padding(
      padding: EdgeInsets.only(bottom: teclado),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AgendaDims.espaco12),
          child: GlassCard(
            forte: true,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: altura),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: t.textoFraco,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: AgendaDims.espaco16),
                  Text('Quem participa', style: AgendaText.titulo2(t)),
                  const SizedBox(height: 4),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      '${_sel.length} de $total pessoas selecionadas',
                      style: AgendaText.corpoSuave(t),
                    ),
                  ),
                  const SizedBox(height: AgendaDims.espaco16),
                  if (total > 6) ...[
                    InsetField(
                      label: 'Buscar pessoa',
                      hint: 'Digite um nome',
                      onChanged: (v) => setState(() => _busca = v),
                    ),
                    const SizedBox(height: AgendaDims.espaco12),
                  ],
                  Wrap(
                    spacing: AgendaDims.espaco8,
                    runSpacing: AgendaDims.espaco8,
                    children: [
                      _AcaoPill(
                        icone: Icons.select_all_rounded,
                        rotulo: 'Todos',
                        onTap: () => setState(() => _sel = {..._todos}),
                      ),
                      _AcaoPill(
                        icone: Icons.deselect_rounded,
                        rotulo: 'Limpar',
                        onTap: () => setState(() => _sel = {}),
                      ),
                      _AcaoPill(
                        icone: Icons.flip_rounded,
                        rotulo: 'Inverter',
                        onTap: () => setState(() {
                          _sel = {
                            for (final id in _todos)
                              if (!_sel.contains(id)) id,
                          };
                        }),
                      ),
                      _AcaoPill(
                        icone: Icons.person_outline_rounded,
                        rotulo: 'Só eu',
                        onTap: () => setState(() => _sel = {
                              for (final m in widget.membros)
                                if (m.voce) m.usuarioId,
                            }),
                      ),
                    ],
                  ),
                  const SizedBox(height: AgendaDims.espaco8),
                  Text(
                    'Para todo o grupo menos algumas pessoas: toque em Todos '
                    'e desmarque quem fica de fora.',
                    style: AgendaText.corpoSuave(t),
                  ),
                  const SizedBox(height: AgendaDims.espaco12),
                  Flexible(
                    child: visiveis.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.symmetric(vertical: 24),
                            child: Text(
                              'Nenhuma pessoa encontrada.',
                              textAlign: TextAlign.center,
                              style: AgendaText.corpoSuave(t),
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            itemCount: visiveis.length,
                            itemBuilder: (_, i) {
                              final m = visiveis[i];
                              return _LinhaMembro(
                                membro: m,
                                cor: t.membro(widget.cores[m.usuarioId] ?? 0),
                                marcado: _sel.contains(m.usuarioId),
                                onTap: () => _alternar(m.usuarioId),
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: AgendaDims.espaco16),
                  if (_sel.isEmpty) ...[
                    Text(
                      'Selecione pelo menos uma pessoa.',
                      textAlign: TextAlign.center,
                      style: AgendaText.corpoSuave(t),
                    ),
                    const SizedBox(height: AgendaDims.espaco8),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: GlassButton(
                          label: 'Cancelar',
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                      const SizedBox(width: AgendaDims.espaco12),
                      Expanded(
                        child: PrimaryButton(
                          label: 'Aplicar (${_sel.length})',
                          onPressed: _sel.isEmpty
                              ? null
                              : () => Navigator.pop(context, _sel),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AcaoPill extends StatelessWidget {
  const _AcaoPill({
    required this.icone,
    required this.rotulo,
    required this.onTap,
  });

  final IconData icone;
  final String rotulo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      label: rotulo,
      excludeSemantics: true,
      child: Clicavel(
        onTap: onTap,
        raio: AgendaDims.alvoMinimo / 2,
        child: Container(
          constraints: const BoxConstraints(minHeight: AgendaDims.alvoMinimo),
          padding: const EdgeInsets.symmetric(horizontal: AgendaDims.espaco16),
          decoration: BoxDecoration(
            color: t.vidroNormal,
            borderRadius: BorderRadius.circular(AgendaDims.alvoMinimo / 2),
            border: Border.all(color: t.vidroBorda),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icone, size: 20, color: t.acentoBase),
              const SizedBox(width: AgendaDims.espaco8),
              Text(rotulo, style: AgendaText.corpo(t)),
            ],
          ),
        ),
      ),
    );
  }
}

class _LinhaMembro extends StatelessWidget {
  const _LinhaMembro({
    required this.membro,
    required this.cor,
    required this.marcado,
    required this.onTap,
  });

  final Membro membro;
  final Color cor;
  final bool marcado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final detalhe = membro.pronome == Pronome.naoInformar
        ? null
        : membro.pronome.rotulo;
    return Semantics(
      checked: marcado,
      label: '${membro.nome}${membro.voce ? ', você' : ''}',
      excludeSemantics: true,
      child: Clicavel(
        onTap: onTap,
        raio: AgendaDims.raioCampo,
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(minHeight: AgendaDims.alvoMinimo + 8),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AgendaDims.espaco8,
              vertical: AgendaDims.espaco4,
            ),
            child: Row(
              children: [
                MemberAvatar(nome: membro.nome, cor: cor, tamanho: 40),
                const SizedBox(width: AgendaDims.espaco12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        membro.voce ? '${membro.nome} (você)' : membro.nome,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AgendaText.corpo(t),
                      ),
                      if (detalhe != null)
                        Text(detalhe, style: AgendaText.corpoSuave(t)),
                    ],
                  ),
                ),
                Icon(
                  marcado
                      ? Icons.check_box_rounded
                      : Icons.check_box_outline_blank_rounded,
                  size: 26,
                  color: marcado ? t.acentoBase : t.textoSuave,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
