import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/modelos.dart';
import '../services/erros.dart';
import '../services/grupo_service.dart';
import '../theme/agenda_theme.dart';
import 'agenda_widgets.dart';

// Peças da tela Agenda no desktop (>= 900 px): cabeçalho único, grade semanal
// com horas, grade mensal grande e painel de detalhes do dia.

const _mesesCap = [
  'Janeiro',
  'Fevereiro',
  'Março',
  'Abril',
  'Maio',
  'Junho',
  'Julho',
  'Agosto',
  'Setembro',
  'Outubro',
  'Novembro',
  'Dezembro',
];
const _diasLongos = [
  'Domingo',
  'Segunda',
  'Terça',
  'Quarta',
  'Quinta',
  'Sexta',
  'Sábado',
];
const _diasCurtos = ['Dom', 'Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb'];

String _dois(int n) => n.toString().padLeft(2, '0');
String _hm(DateTime d) => '${_dois(d.hour)}:${_dois(d.minute)}';
String _dm(DateTime d) => '${_dois(d.day)}/${_dois(d.month)}';

DateTime _domingoDa(DateTime d) =>
    DateTime(d.year, d.month, d.day - (d.weekday % 7));

/// Compromissos que cruzam o dia [d].
List<Compromisso> compromissosDoDia(List<Compromisso> todos, DateTime d) {
  final ini = DateTime(d.year, d.month, d.day);
  final fim = DateTime(d.year, d.month, d.day + 1);
  return todos.where((c) => c.inicio.isBefore(fim) && c.fim.isAfter(ini)).toList()
    ..sort((a, b) => a.inicio.compareTo(b.inicio));
}

/// Cor forte e cor suave de um compromisso: a cor escolhida no perfil.
(Color, Color) _coresEvento(AgendaTokens t, Compromisso c) =>
    (t.minhaCor, t.minhaCorSuave);

String _faixa(Compromisso c, DateTime dia) {
  final iniMesmo = DateUtils.isSameDay(c.inicio, dia);
  final fimMesmo = DateUtils.isSameDay(c.fim, dia);
  if (iniMesmo && fimMesmo) return '${_hm(c.inicio)} – ${_hm(c.fim)}';
  return '${iniMesmo ? _hm(c.inicio) : 'desde ${_dm(c.inicio)}'}'
      ' – ${fimMesmo ? _hm(c.fim) : 'até ${_dm(c.fim)}'}';
}

String _tituloPeriodo(DateTime dia, bool mensal) {
  if (mensal) return '${_mesesCap[dia.month - 1]} ${dia.year}';
  final ini = _domingoDa(dia);
  final fim = DateTime(ini.year, ini.month, ini.day + 6);
  String curto(int m) => _mesesCap[m - 1].substring(0, 3);
  if (ini.year == fim.year && ini.month == fim.month) {
    return '${_mesesCap[ini.month - 1]} ${ini.year}';
  }
  if (ini.year == fim.year) {
    return '${curto(ini.month)} – ${curto(fim.month)} ${ini.year}';
  }
  return '${curto(ini.month)} ${ini.year} – ${curto(fim.month)} ${fim.year}';
}

// ---------------------------------------------------------------------------
// Alternador Semana / Mês
// ---------------------------------------------------------------------------

class VisaoToggle extends StatelessWidget {
  const VisaoToggle({super.key, required this.mensal, required this.onChanged});

  final bool mensal;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;

    Widget opcao(String label, bool ativo, bool valor) => Semantics(
          button: true,
          selected: ativo,
          label: label,
          excludeSemantics: true,
          child: Clicavel(
            onTap: () => onChanged(valor),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              decoration: BoxDecoration(
                color: ativo ? t.acentoBase : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                label,
                style: TextStyle(
                  color: ativo ? t.acentoSobre : t.textoSuave,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        );

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: t.vidroNormal,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: t.vidroBorda),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          opcao('Semana', !mensal, false),
          opcao('Mês', mensal, true),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Cabeçalho único
// ---------------------------------------------------------------------------

/// Data, navegação, alternador Semana/Mês e "Novo compromisso" numa linha só.
class BarraAgendaDesktop extends StatelessWidget {
  const BarraAgendaDesktop({
    super.key,
    required this.dia,
    required this.mensal,
    required this.onVisao,
    required this.onNavegar,
    required this.onHoje,
    required this.onNovo,
  });

  final DateTime dia;
  final bool mensal;
  final ValueChanged<bool> onVisao;
  final ValueChanged<int> onNavegar;
  final VoidCallback onHoje;
  final VoidCallback onNovo;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final dataTexto =
        '${_diasLongos[dia.weekday % 7]}, ${dia.day} de ${_mesesCap[dia.month - 1].toLowerCase()}';
    final unidade = mensal ? 'mês' : 'semana';

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 16,
      runSpacing: 12,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(dataTexto, style: AgendaText.corpoSuave(t)),
                const SizedBox(height: 2),
                Text(_tituloPeriodo(dia, mensal), style: AgendaText.titulo(t)),
              ],
            ),
            const SizedBox(width: 20),
            _SetaNav(
              icone: Icons.chevron_left_rounded,
              rotulo: '${mensal ? 'Mês' : 'Semana'} anterior (←)',
              onTap: () => onNavegar(-1),
            ),
            const SizedBox(width: 8),
            _SetaNav(
              icone: Icons.chevron_right_rounded,
              rotulo: 'Próximo $unidade (→)',
              onTap: () => onNavegar(1),
            ),
            const SizedBox(width: 12),
            Tooltip(
              message: 'Ir para hoje (T)',
              child: SizedBox(
                width: 88,
                child: GlassButton(label: 'Hoje', altura: 44, onPressed: onHoje),
              ),
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            VisaoToggle(mensal: mensal, onChanged: onVisao),
            const SizedBox(width: 12),
            Tooltip(
              message: 'Novo compromisso (N)',
              child: SizedBox(
                width: 220,
                child: PrimaryButton(
                  label: 'Novo compromisso',
                  icone: Icons.add_rounded,
                  altura: 44,
                  onPressed: onNovo,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SetaNav extends StatelessWidget {
  const _SetaNav({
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
      child: Tooltip(
        message: rotulo,
        child: FocusRing(
          raio: 20,
          child: Material(
            color: t.vidroNormal,
            shape: CircleBorder(side: BorderSide(color: t.vidroBorda)),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onTap,
              hoverColor: t.textoPrincipal.withValues(alpha: 0.10),
              focusColor: t.textoPrincipal.withValues(alpha: 0.14),
              child: SizedBox(
                width: 40,
                height: 40,
                child: Icon(icone, size: 22, color: t.textoPrincipal),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Grade semanal com horas
// ---------------------------------------------------------------------------

class _Pos {
  _Pos(this.c, this.ini, this.fim);
  final Compromisso c;
  final double ini;
  final double fim;
  int col = 0;
  int cols = 1;
}

class SemanaGrade extends StatefulWidget {
  const SemanaGrade({
    super.key,
    required this.dia,
    required this.compromissos,
    required this.onDia,
    required this.onDetalhe,
  });

  final DateTime dia;

  /// Compromissos que cobrem a semana exibida (pode vir mais coisa).
  final List<Compromisso> compromissos;
  final ValueChanged<DateTime> onDia;
  final ValueChanged<Compromisso> onDetalhe;

  @override
  State<SemanaGrade> createState() => _SemanaGradeState();
}

class _SemanaGradeState extends State<SemanaGrade> {
  static const double _hora = 56;
  static const double _gutter = 56;

  late final ScrollController _ctrl;

  @override
  void initState() {
    super.initState();
    final h = DateTime.now().hour;
    _ctrl = ScrollController(
      initialScrollOffset: math.max(6, math.min(16, h - 2)) * _hora,
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  // Coloca os compromissos do dia lado a lado quando se sobrepõem.
  static List<_Pos> _distribuir(List<Compromisso> doDia, DateTime dia) {
    final itens = <_Pos>[
      for (final c in doDia)
        _Pos(
          c,
          DateUtils.isSameDay(c.inicio, dia)
              ? c.inicio.hour + c.inicio.minute / 60
              : 0.0,
          DateUtils.isSameDay(c.fim, dia) ? c.fim.hour + c.fim.minute / 60 : 24.0,
        ),
    ]..sort((a, b) {
        final r = a.ini.compareTo(b.ini);
        return r != 0 ? r : b.fim.compareTo(a.fim);
      });

    final saida = <_Pos>[];
    var grupo = <_Pos>[];
    var colunasFim = <double>[];
    var fimGrupo = -1.0;

    void fecha() {
      for (final p in grupo) {
        p.cols = colunasFim.length;
      }
      saida.addAll(grupo);
      grupo = <_Pos>[];
      colunasFim = <double>[];
      fimGrupo = -1.0;
    }

    for (final p in itens) {
      final fimEf = math.max(p.fim, p.ini + 0.5);
      if (grupo.isNotEmpty && p.ini >= fimGrupo) fecha();
      var col = colunasFim.indexWhere((f) => f <= p.ini);
      if (col == -1) {
        col = colunasFim.length;
        colunasFim.add(fimEf);
      } else {
        colunasFim[col] = fimEf;
      }
      p.col = col;
      grupo.add(p);
      fimGrupo = math.max(fimGrupo, fimEf);
    }
    if (grupo.isNotEmpty) fecha();
    return saida;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final domingo = _domingoDa(widget.dia);
    final dias = [
      for (var i = 0; i < 7; i++)
        DateTime(domingo.year, domingo.month, domingo.day + i),
    ];
    final hoje = DateTime.now();
    final linhaFina = t.textoPrincipal.withValues(alpha: 0.12);
    final linhaDia = t.textoPrincipal.withValues(alpha: 0.20);

    return GlassCard(
      padding: EdgeInsets.zero,
      radius: 22,
      child: Column(
        children: [
          // Cabeçalho com os 7 dias
          SizedBox(
            height: 72,
            child: Row(
              children: [
                const SizedBox(width: _gutter),
                for (final d in dias)
                  Expanded(child: _CabecalhoDia(
                    dia: d,
                    selecionado: DateUtils.isSameDay(d, widget.dia),
                    hoje: DateUtils.isSameDay(d, hoje),
                    onTap: () => widget.onDia(d),
                  )),
              ],
            ),
          ),
          Divider(height: 1, thickness: 1, color: t.vidroBorda),
          Expanded(
            child: LayoutBuilder(
              builder: (context, c) {
                final colW = (c.maxWidth - _gutter) / 7;
                final idxHoje = dias.indexWhere((d) => DateUtils.isSameDay(d, hoje));
                return SingleChildScrollView(
                    controller: _ctrl,
                    child: SizedBox(
                      height: 24 * _hora,
                      child: Stack(
                        children: [
                          // coluna do dia selecionado
                          for (var i = 0; i < 7; i++)
                            if (DateUtils.isSameDay(dias[i], widget.dia))
                              Positioned(
                                left: _gutter + i * colW,
                                width: colW,
                                top: 0,
                                bottom: 0,
                                child: ColoredBox(
                                  color: t.acentoBase.withValues(alpha: 0.07),
                                ),
                              ),
                          // linhas das horas e rótulos
                          for (var h = 0; h < 24; h++) ...[
                            if (h > 0)
                              Positioned(
                                left: _gutter - 6,
                                right: 0,
                                top: h * _hora,
                                height: 1,
                                child: ColoredBox(color: linhaFina),
                              ),
                            if (h > 0)
                              Positioned(
                                left: 0,
                                width: _gutter - 12,
                                top: h * _hora - 8,
                                child: Text(
                                  '${_dois(h)}:00',
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                    color: t.textoSuave,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                          ],
                          // separadores verticais
                          for (var i = 0; i <= 7; i++)
                            Positioned(
                              left: _gutter + i * colW,
                              width: 1,
                              top: 0,
                              bottom: 0,
                              child: ColoredBox(color: linhaDia),
                            ),
                          // compromissos
                          for (var i = 0; i < 7; i++)
                            for (final p in _distribuir(
                                compromissosDoDia(widget.compromissos, dias[i]),
                                dias[i]))
                              _bloco(context, p, dias[i], i, colW),
                          // linha do "agora"
                          if (idxHoje >= 0)
                            Positioned(
                              left: _gutter + idxHoje * colW - 4,
                              width: colW + 4,
                              top: (hoje.hour + hoje.minute / 60) * _hora - 4,
                              height: 8,
                              child: IgnorePointer(
                                child: Row(
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: t.estadoErro,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    Expanded(
                                      child: Container(
                                        height: 2,
                                        color: t.estadoErro,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _bloco(
      BuildContext context, _Pos p, DateTime dia, int coluna, double colW) {
    final t = context.tokens;
    final (cor, suave) = _coresEvento(t, p.c);
    final largura = colW / p.cols;
    final altura = math.max((p.fim - p.ini) * _hora - 2, 24.0);
    final mostraHora = altura >= 40 && largura >= 72;
    final faixa = _faixa(p.c, dia);

    return Positioned(
      left: _gutter + coluna * colW + p.col * largura + 2,
      width: largura - 4,
      top: p.ini * _hora + 1,
      height: altura,
      child: Tooltip(
        message: '${p.c.titulo}\n$faixa',
        child: Clicavel(
          raio: 8,
          onTap: () => widget.onDetalhe(p.c),
          child: Container(
            clipBehavior: Clip.hardEdge,
            decoration: BoxDecoration(
              color: Color.alphaBlend(suave, t.fundoBase),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: cor.withValues(alpha: 0.8)),
            ),
            child: Row(
              children: [
                Container(width: 4, color: cor),
                const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.c.titulo,
                        maxLines: mostraHora ? 1 : 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: t.textoPrincipal,
                          fontSize: 12,
                          height: 1.2,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (mostraHora)
                        Text(
                          faixa,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: t.textoSuave,
                            fontSize: 11,
                            height: 1.2,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CabecalhoDia extends StatelessWidget {
  const _CabecalhoDia({
    required this.dia,
    required this.selecionado,
    required this.hoje,
    required this.onTap,
  });

  final DateTime dia;
  final bool selecionado;
  final bool hoje;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final Color fundo = selecionado
        ? t.acentoBase
        : hoje
            ? t.acentoSuave
            : Colors.transparent;
    final Color texto = selecionado
        ? t.acentoSobre
        : hoje
            ? t.acentoBase
            : t.textoPrincipal;
    return Semantics(
      button: true,
      selected: selecionado,
      label: '${_diasLongos[dia.weekday % 7]}, ${dia.day}',
      excludeSemantics: true,
      child: Clicavel(
        raio: 12,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _diasCurtos[dia.weekday % 7].toUpperCase(),
              style: TextStyle(
                color: hoje ? t.acentoBase : t.textoSuave,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: fundo, shape: BoxShape.circle),
              child: Text(
                '${dia.day}',
                style: TextStyle(
                  color: texto,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Grade mensal grande
// ---------------------------------------------------------------------------

class MesGrade extends StatelessWidget {
  const MesGrade({
    super.key,
    required this.foco,
    required this.dia,
    required this.compromissos,
    required this.onDia,
    required this.onDetalhe,
  });

  /// Mês exibido.
  final DateTime foco;

  /// Dia selecionado.
  final DateTime dia;
  final List<Compromisso> compromissos;
  final ValueChanged<DateTime> onDia;
  final ValueChanged<Compromisso> onDetalhe;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final primeiro = DateTime(foco.year, foco.month, 1);
    final deslocamento = primeiro.weekday % 7;
    final inicio = DateTime(primeiro.year, primeiro.month, 1 - deslocamento);
    final linhas =
        ((deslocamento + DateUtils.getDaysInMonth(foco.year, foco.month)) / 7)
            .ceil();
    final hoje = DateTime.now();

    return GlassCard(
      padding: EdgeInsets.zero,
      radius: 22,
      child: Column(
        children: [
          SizedBox(
            height: 40,
            child: Row(
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: Center(
                      child: Text(
                        _diasCurtos[i].toUpperCase(),
                        style: TextStyle(
                          color: t.textoSuave,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Divider(height: 1, thickness: 1, color: t.vidroBorda),
          Expanded(
            child: LayoutBuilder(
              builder: (context, c) {
                final altLinha = c.maxHeight / linhas;
                final cabem = ((altLinha - 40) / 22).floor();
                return Column(
                  children: [
                    for (var r = 0; r < linhas; r++)
                      Expanded(
                        child: Row(
                          children: [
                            for (var col = 0; col < 7; col++)
                              Expanded(
                                child: _celula(
                                  context,
                                  DateTime(inicio.year, inicio.month,
                                      inicio.day + r * 7 + col),
                                  hoje,
                                  cabem,
                                  ultimaColuna: col == 6,
                                  ultimaLinha: r == linhas - 1,
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _celula(
    BuildContext context,
    DateTime d,
    DateTime hoje,
    int cabem, {
    required bool ultimaColuna,
    required bool ultimaLinha,
  }) {
    final t = context.tokens;
    final selecionado = DateUtils.isSameDay(d, dia);
    final ehHoje = DateUtils.isSameDay(d, hoje);
    final foraDoMes = d.month != foco.month;
    final eventos = compromissosDoDia(compromissos, d);
    final borda = BorderSide(color: t.textoPrincipal.withValues(alpha: 0.16));

    // Quantos chips cabem; se não couberem todos, o último vira "+N mais".
    final List<Compromisso> visiveis;
    int extra = 0;
    if (cabem <= 0) {
      visiveis = const [];
    } else if (eventos.length <= cabem) {
      visiveis = eventos;
    } else {
      visiveis = eventos.take(math.max(cabem - 1, 0)).toList();
      extra = eventos.length - visiveis.length;
    }

    final Color fundoNumero = ehHoje ? t.acentoBase : Colors.transparent;
    final Color corNumero = ehHoje
        ? t.acentoSobre
        : foraDoMes
            ? t.textoSuave.withValues(alpha: 0.75)
            : t.textoPrincipal;

    return Semantics(
      button: true,
      selected: selecionado,
      label:
          '${_diasLongos[d.weekday % 7]}, ${d.day} de ${_mesesCap[d.month - 1].toLowerCase()}'
          '${eventos.isEmpty ? '' : ', ${eventos.length} compromisso(s)'}',
      excludeSemantics: true,
      child: Clicavel(
        raio: 0,
        onTap: () => onDia(d),
        child: Container(
          padding: const EdgeInsets.fromLTRB(6, 6, 6, 2),
          decoration: BoxDecoration(
            color: selecionado
                ? t.acentoBase.withValues(alpha: 0.12)
                : foraDoMes
                    ? t.textoPrincipal.withValues(alpha: 0.04)
                    : null,
            border: Border(
              right: ultimaColuna ? BorderSide.none : borda,
              bottom: ultimaLinha ? BorderSide.none : borda,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: fundoNumero,
                      shape: BoxShape.circle,
                      border: selecionado && !ehHoje
                          ? Border.all(color: t.acentoBase, width: 2)
                          : null,
                    ),
                    child: Text(
                      '${d.day}',
                      style: TextStyle(
                        color: corNumero,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (cabem <= 0 && eventos.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    Text(
                      '${eventos.length}',
                      style: TextStyle(
                        color: t.acentoBase,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Expanded(
                child: ClipRect(
                  child: SingleChildScrollView(
                    physics: const NeverScrollableScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final e in visiveis) _chip(context, e, d),
                        if (extra > 0)
                          Padding(
                            padding: const EdgeInsets.only(left: 4, top: 1),
                            child: Text(
                              '+$extra mais',
                              maxLines: 1,
                              style: TextStyle(
                                color: t.textoSuave,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(BuildContext context, Compromisso c, DateTime d) {
    final t = context.tokens;
    final (cor, suave) = _coresEvento(t, c);
    final comeca = DateUtils.isSameDay(c.inicio, d);
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Tooltip(
        message: '${c.titulo}\n${_faixa(c, d)}',
        child: Clicavel(
          raio: 6,
          onTap: () => onDetalhe(c),
          child: Container(
            height: 20,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            alignment: Alignment.centerLeft,
            decoration: BoxDecoration(
              color: Color.alphaBlend(suave, t.fundoBase),
              borderRadius: BorderRadius.circular(6),
              border: Border(left: BorderSide(color: cor, width: 3)),
            ),
            child: Text(
              comeca ? '${_hm(c.inicio)} ${c.titulo}' : c.titulo,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: t.textoPrincipal,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Painel de detalhes do dia
// ---------------------------------------------------------------------------

class PainelDia extends StatelessWidget {
  const PainelDia({
    super.key,
    required this.dia,
    required this.compromissos,
    required this.carregando,
    required this.grupos,
    required this.proximos,
    required this.onNovo,
    required this.onDetalhe,
    required this.onAbrirLivres,
  });

  final DateTime dia;
  final List<Compromisso> compromissos;
  final bool carregando;
  final List<Grupo> grupos;
  final List<Compromisso> proximos;
  final VoidCallback onNovo;
  final ValueChanged<Compromisso> onDetalhe;

  /// Leva para a aba "Livres".
  final VoidCallback onAbrirLivres;

  static String _rotuloDia(DateTime d, DateTime hoje) {
    final dif = DateTime.utc(d.year, d.month, d.day)
        .difference(DateTime.utc(hoje.year, hoje.month, hoje.day))
        .inDays;
    if (dif <= 0) return 'Hoje';
    if (dif == 1) return 'Amanhã';
    return '${_diasCurtos[d.weekday % 7]}, ${_dm(d)}';
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final hoje = DateTime.now();
    final ehHoje = DateUtils.isSameDay(dia, hoje);

    return GlassCard(
      padding: const EdgeInsets.fromLTRB(20, 20, 8, 12),
      radius: 22,
      child: _Rolavel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Dia selecionado
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _diasLongos[dia.weekday % 7].toUpperCase(),
                          style: TextStyle(
                            color: t.textoSuave,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${dia.day} de ${_mesesCap[dia.month - 1].toLowerCase()}',
                          style: AgendaText.titulo2(t),
                        ),
                      ],
                    ),
                  ),
                  if (ehHoje)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: t.acentoSuave,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Hoje',
                        style: TextStyle(
                          color: t.textoPrincipal,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              if (carregando)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (compromissos.isEmpty)
                _DiaLivre(onNovo: onNovo)
              else ...[
                for (final c in compromissos) ...[
                  _ItemCompromisso(
                    c: c,
                    faixa: _faixa(c, dia),
                    onTap: () => onDetalhe(c),
                  ),
                  const SizedBox(height: 8),
                ],
                const SizedBox(height: 4),
                GlassButton(
                  label: 'Adicionar compromisso',
                  altura: 44,
                  onPressed: onNovo,
                ),
              ],
              const SizedBox(height: 24),
              const _SecaoTitulo('Próximos compromissos'),
              const SizedBox(height: 10),
              if (proximos.isEmpty)
                Text(
                  'Nada marcado para os próximos dias.',
                  style: AgendaText.corpoSuave(t).copyWith(fontSize: 14),
                )
              else
                for (final c in proximos) ...[
                  _ItemProximo(
                    rotulo:
                        '${_rotuloDia(c.inicio, hoje)} · ${_hm(c.inicio)}',
                    c: c,
                    onTap: () => onDetalhe(c),
                  ),
                  const SizedBox(height: 6),
                ],
              const SizedBox(height: 18),
              const _SecaoTitulo('Horários livres em comum'),
              const SizedBox(height: 10),
              LivresEmComum(
                grupos: grupos,
                dia: dia,
                onVerTudo: onAbrirLivres,
              ),
              const SizedBox(height: 20),
              Text(
                'Atalhos: N novo · ← → navegar · T hoje',
                style: AgendaText.rotulo(t).copyWith(fontWeight: FontWeight.w500),
              ),
            ],
          ),
      ),
    );
  }
}

/// Área rolável com controlador próprio (evita brigar com o
/// PrimaryScrollController compartilhado pelas abas).
class _Rolavel extends StatefulWidget {
  const _Rolavel({required this.child});

  final Widget child;

  @override
  State<_Rolavel> createState() => _RolavelState();
}

class _RolavelState extends State<_Rolavel> {
  final _ctrl = ScrollController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: _ctrl,
      padding: const EdgeInsets.only(right: 12),
      child: widget.child,
    );
  }
}

class _SecaoTitulo extends StatelessWidget {
  const _SecaoTitulo(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      header: true,
      child: Text(
        texto.toUpperCase(),
        style: TextStyle(
          color: t.textoSuave,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _DiaLivre extends StatelessWidget {
  const _DiaLivre({required this.onNovo});

  final VoidCallback onNovo;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      decoration: BoxDecoration(
        color: t.acentoBase.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: t.vidroBorda),
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration:
                BoxDecoration(color: t.acentoSuave, shape: BoxShape.circle),
            child: Icon(Icons.event_available_outlined,
                size: 28, color: t.acentoBase),
          ),
          const SizedBox(height: 12),
          Text('Dia livre', style: AgendaText.titulo3(t)),
          const SizedBox(height: 4),
          Text(
            'Você não tem compromissos neste dia.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: t.textoSuave,
              fontSize: 14,
              height: 1.35,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Criar compromisso',
            icone: Icons.add_rounded,
            altura: 46,
            onPressed: onNovo,
          ),
        ],
      ),
    );
  }
}

class _ItemCompromisso extends StatelessWidget {
  const _ItemCompromisso({
    required this.c,
    required this.faixa,
    required this.onTap,
  });

  final Compromisso c;
  final String faixa;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final (cor, suave) = _coresEvento(t, c);
    return Semantics(
      button: true,
      label: '${c.titulo}, $faixa',
      excludeSemantics: true,
      child: Clicavel(
        raio: 14,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(0, 10, 8, 10),
          decoration: BoxDecoration(
            color: Color.alphaBlend(suave, t.fundoBase),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: cor.withValues(alpha: 0.7)),
          ),
          child: Row(
            children: [
              Container(
                width: 5,
                height: 36,
                margin: const EdgeInsets.only(left: 8, right: 12),
                decoration: BoxDecoration(
                  color: cor,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.titulo,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AgendaText.corpo(t)
                          .copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(faixa, style: AgendaText.corpoSuave(t)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: t.textoSuave),
            ],
          ),
        ),
      ),
    );
  }
}

class _ItemProximo extends StatelessWidget {
  const _ItemProximo({
    required this.rotulo,
    required this.c,
    required this.onTap,
  });

  final String rotulo;
  final Compromisso c;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final (cor, _) = _coresEvento(t, c);
    return Semantics(
      button: true,
      label: '${c.titulo}, $rotulo',
      excludeSemantics: true,
      child: Clicavel(
        raio: 12,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: cor, shape: BoxShape.circle),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.titulo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AgendaText.corpo(t),
                    ),
                    Text(rotulo, style: AgendaText.corpoSuave(t)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Horários livres em comum (resumo do dia selecionado)
// ---------------------------------------------------------------------------

class LivresEmComum extends StatefulWidget {
  const LivresEmComum({
    super.key,
    required this.grupos,
    required this.dia,
    required this.onVerTudo,
  });

  final List<Grupo> grupos;
  final DateTime dia;
  final VoidCallback onVerTudo;

  @override
  State<LivresEmComum> createState() => _LivresEmComumState();
}

class _LivresEmComumState extends State<LivresEmComum> {
  String? _grupoId;
  List<Intervalo>? _livres;
  bool _carregando = false;
  String? _erro;
  int _req = 0;

  // Procura o grupo pelo id na lista atual (a lista é recarregada com objetos
  // novos). Sem escolha, usa o primeiro.
  Grupo? get _grupo {
    for (final g in widget.grupos) {
      if (g.id == _grupoId) return g;
    }
    return widget.grupos.isNotEmpty ? widget.grupos.first : null;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _carregar();
    });
  }

  @override
  void didUpdateWidget(LivresEmComum old) {
    super.didUpdateWidget(old);
    final mudouDia = !DateUtils.isSameDay(old.dia, widget.dia);
    final mudouGrupos = old.grupos.map((g) => g.id).join(',') !=
        widget.grupos.map((g) => g.id).join(',');
    if (mudouDia || mudouGrupos) _carregar();
  }

  Future<void> _carregar() async {
    final g = _grupo;
    final id = ++_req;
    if (g == null) {
      setState(() {
        _livres = null;
        _carregando = false;
        _erro = null;
      });
      return;
    }
    final d = widget.dia;
    final agora = DateTime.now();
    var ini = DateTime(d.year, d.month, d.day, 8);
    final fim = DateTime(d.year, d.month, d.day, 22);
    if (DateUtils.isSameDay(d, agora) && agora.isAfter(ini)) ini = agora;
    if (!ini.isBefore(fim)) {
      // Hoje já passou das 22h, ou o dia já acabou.
      setState(() {
        _livres = const [];
        _carregando = false;
        _erro = null;
      });
      return;
    }
    setState(() {
      _carregando = true;
      _erro = null;
    });
    try {
      final r = await GrupoService.horariosLivres(g.id, ini, fim);
      if (!mounted || id != _req) return;
      setState(() => _livres = r);
    } catch (e) {
      debugPrint('Erro ao buscar horários livres do dia: $e');
      if (mounted && id == _req) setState(() => _erro = traduzirErro(e));
    } finally {
      if (mounted && id == _req) setState(() => _carregando = false);
    }
  }

  String _dur(Duration d) {
    final h = d.inHours, m = d.inMinutes % 60;
    if (h == 0) return '$m min';
    return m == 0 ? '$h h' : '$h h $m min';
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final g = _grupo;
    final estiloSuave = AgendaText.corpoSuave(t).copyWith(fontSize: 14);

    if (widget.grupos.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Entre em um grupo para ver quando todo mundo está livre.',
            style: estiloSuave,
          ),
          const SizedBox(height: 10),
          GlassButton(
            label: 'Ver grupos',
            altura: 44,
            onPressed: widget.onVerTudo,
          ),
        ],
      );
    }

    final livres = _livres;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.grupos.length > 1) ...[
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final x in widget.grupos)
                _PilulaGrupo(
                  nome: x.nome,
                  ativo: x.id == g?.id,
                  onTap: () {
                    if (x.id == g?.id) return;
                    setState(() => _grupoId = x.id);
                    _carregar();
                  },
                ),
            ],
          ),
          const SizedBox(height: 10),
        ] else if (g != null) ...[
          Text(g.nome,
              style: AgendaText.corpo(t).copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
        ],
        if (_carregando)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            ),
          )
        else if (_erro != null) ...[
          Text(_erro!, style: estiloSuave),
          const SizedBox(height: 6),
          Clicavel(
            onTap: _carregar,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              child: Text('Tentar de novo', style: AgendaText.link(t)),
            ),
          ),
        ] else if (livres == null)
          const SizedBox.shrink()
        else if (livres.isEmpty)
          Text('Nenhum horário em comum neste dia.', style: estiloSuave)
        else ...[
          for (final i in livres.take(4)) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: t.estadoLivre.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: t.estadoLivre.withValues(alpha: 0.6)),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_rounded, size: 18, color: t.textoPrincipal),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${_hm(i.inicio)} – ${_hm(i.fim)}',
                      style: AgendaText.corpo(t)
                          .copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Text(_dur(i.duracao), style: AgendaText.corpoSuave(t)),
                ],
              ),
            ),
            const SizedBox(height: 6),
          ],
          if (livres.length > 4)
            Text('+${livres.length - 4} horários neste dia',
                style: estiloSuave),
        ],
        if (g != null && g.membros == 1 && livres != null && !_carregando) ...[
          const SizedBox(height: 6),
          Text(
            'Você é o único membro: o resultado mostra só a sua agenda.',
            style: AgendaText.corpoSuave(t),
          ),
        ],
        const SizedBox(height: 6),
        Clicavel(
          onTap: widget.onVerTudo,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            child: Text('Buscar em outro dia ou horário', style: AgendaText.link(t)),
          ),
        ),
      ],
    );
  }
}

class _PilulaGrupo extends StatelessWidget {
  const _PilulaGrupo({
    required this.nome,
    required this.ativo,
    required this.onTap,
  });

  final String nome;
  final bool ativo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      selected: ativo,
      label: nome,
      excludeSemantics: true,
      child: Clicavel(
        raio: 16,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: ativo ? t.acentoSuave : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: ativo ? t.acentoBase : t.vidroBorda,
              width: ativo ? 2 : 1,
            ),
          ),
          child: Text(
            nome,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: t.textoPrincipal,
              fontSize: 13,
              fontWeight: ativo ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
