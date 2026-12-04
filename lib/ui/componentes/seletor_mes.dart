import 'package:flutter/material.dart';
import '../../models/mes.dart';
import '../../util/formatadores.dart';
import '../../ui/tema.dart';
import '../../ui/temas.dart';
import '../../ui/componentes/campo.dart';

Future<Mes?> escolherMesDialog(BuildContext context, Mes inicial) {
  return showDialog<Mes>(
    context: context,
    builder: (_) => _SeletorMesDialog(inicial: inicial),
  );
}

class CampoMes extends StatelessWidget {
  final Mes valor;
  final ValueChanged<Mes> onChanged;
  final String label;

  const CampoMes({
    super.key,
    required this.valor,
    required this.onChanged,
    this.label = 'Mês de referência',
  });

  @override
  Widget build(BuildContext context) {
    return Campo(
      label,
      InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () async {
          final escolhido = await escolherMesDialog(context, valor);
          if (escolhido != null) onChanged(escolhido);
        },
        child: Container(
          width: double.infinity,
          padding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          decoration: BoxDecoration(
            color: context.cores.superficieElevada,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Icon(Icons.calendar_month,
                  color: context.cores.textoSuave, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  rotuloMesLongo(valor),
                  style: TextStyle(
                      color: context.cores.texto, fontSize: 16),
                ),
              ),
              Icon(Icons.arrow_drop_down,
                  color: context.cores.textoSuave),
            ],
          ),
        ),
      ),
    );
  }
}

class _SeletorMesDialog extends StatefulWidget {
  final Mes inicial;

  const _SeletorMesDialog({required this.inicial});

  @override
  State<_SeletorMesDialog> createState() => _SeletorMesDialogState();
}

class _SeletorMesDialogState extends State<_SeletorMesDialog> {
  static const List<String> _diasSemana = ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'];

  late Mes _visivel;

  @override
  void initState() {
    super.initState();
    _visivel = widget.inicial;
  }

  void _mudar(int meses) {
    setState(() => _visivel = _visivel.maisMeses(meses));
  }

  Future<void> _abrirSeletorMes() async {
    final escolhido = await showDialog<Mes>(
      context: context,
      builder: (_) => _SeletorMesDoAnoDialog(
        anoInicial: _visivel.ano,
        mesInicial: _visivel.mes,
      ),
    );
    if (escolhido != null && mounted) {
      setState(() => _visivel = escolhido);
    }
  }

  Widget _botaoNavegacao(IconData icone, int meses) {
    return IconButton(
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
      onPressed: () => _mudar(meses),
      icon: Icon(icone, color: context.cores.textoSuave, size: 20),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primeiroDia = DateTime(_visivel.ano, _visivel.mes, 1);
    final diasNoMes =
        DateTime(_visivel.ano, _visivel.mes + 1, 0).day;
    final deslocamento = primeiroDia.weekday % 7;
    final totalCelulas = ((deslocamento + diasNoMes + 6) ~/ 7) * 7;
    final hoje = DateTime.now();

    return AlertDialog(
      backgroundColor: context.cores.superficie,
      title: Text('Escolher mês',
          style: TextStyle(color: context.cores.texto)),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                _botaoNavegacao(Icons.keyboard_double_arrow_left, -12),
                _botaoNavegacao(Icons.chevron_left, -1),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: _abrirSeletorMes,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Column(
                        children: [
                          Text(
                            nomeMes(_visivel.mes).toUpperCase(),
                            style: TextStyle(
                              color: context.cores.texto,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '${_visivel.ano}',
                                style: TextStyle(
                                  color: context.cores.textoSuave,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 3),
                              Icon(
                                Icons.arrow_drop_down,
                                color: context.cores.textoSuave,
                                size: 16,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                _botaoNavegacao(Icons.chevron_right, 1),
                _botaoNavegacao(Icons.keyboard_double_arrow_right, 12),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: _diasSemana
                  .map((dia) => Expanded(
                        child: Center(
                          child: Text(
                            dia,
                            style: TextStyle(
                              color: context.cores.textoSuave,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 4),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 2,
                crossAxisSpacing: 2,
                childAspectRatio: 1.15,
              ),
              itemCount: totalCelulas,
              itemBuilder: (_, i) {
                if (i < deslocamento ||
                    i >= deslocamento + diasNoMes) {
                  return const SizedBox.shrink();
                }
                final dia = i - deslocamento + 1;
                final eHoje = hoje.year == _visivel.ano &&
                    hoje.month == _visivel.mes &&
                    hoje.day == dia;
                return InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => Navigator.of(context)
                      .pop(Mes(_visivel.ano, _visivel.mes)),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: eHoje
                        ? BoxDecoration(
                            color: context.cores.primaria,
                            shape: BoxShape.circle,
                          )
                        : null,
                    child: Text(
                      '$dia',
                      style: TextStyle(
                        color: eHoje
                            ? contrastePara(
                                context.cores.primaria.toARGB32())
                            : context.cores.texto,
                        fontSize: 13,
                        fontWeight: eHoje
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            setState(() => _visivel = hojeMes());
          },
          child: Text('Mês atual',
              style: TextStyle(color: context.cores.textoSuave)),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_visivel),
          child: Text('Selecionar',
              style: TextStyle(color: context.cores.azulClaro)),
        ),
      ],
    );
  }
}

class _SeletorMesDoAnoDialog extends StatefulWidget {
  final int anoInicial;
  final int mesInicial;

  const _SeletorMesDoAnoDialog({
    required this.anoInicial,
    required this.mesInicial,
  });

  @override
  State<_SeletorMesDoAnoDialog> createState() =>
      _SeletorMesDoAnoDialogState();
}

class _SeletorMesDoAnoDialogState extends State<_SeletorMesDoAnoDialog> {
  late int _ano;

  @override
  void initState() {
    super.initState();
    _ano = widget.anoInicial;
  }

  void _mudarAno(int delta) {
    setState(() => _ano += delta);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: context.cores.superficie,
      title: Text('Selecione o mês',
          style: TextStyle(color: context.cores.texto)),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _mudarAno(-1),
                  icon: Icon(Icons.chevron_left,
                      color: context.cores.textoSuave),
                ),
                Expanded(
                  child: Center(
                    child: Text(
                      '$_ano',
                      style: TextStyle(
                        color: context.cores.texto,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _mudarAno(1),
                  icon: Icon(Icons.chevron_right,
                      color: context.cores.textoSuave),
                ),
              ],
            ),
            const SizedBox(height: 6),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
                childAspectRatio: 2.1,
              ),
              itemCount: 12,
              itemBuilder: (_, i) {
                final mes = i + 1;
                final selecionado =
                    mes == widget.mesInicial && _ano == widget.anoInicial;
                return GestureDetector(
                  onTap: () =>
                      Navigator.of(context).pop(Mes(_ano, mes)),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selecionado
                          ? context.cores.primaria
                          : context.cores.superficieElevada,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: selecionado
                            ? context.cores.texto
                            : context.cores.texto.withOpacity(0.1),
                        width: selecionado ? 1.5 : 1,
                      ),
                    ),
                    child: Text(
                      nomeMes(mes),
                      style: TextStyle(
                        color: selecionado
                            ? contrastePara(
                                context.cores.primaria.toARGB32())
                            : context.cores.texto,
                        fontSize: 12,
                        fontWeight: selecionado
                            ? FontWeight.bold
                            : FontWeight.w600,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Cancelar',
              style: TextStyle(color: context.cores.textoSuave)),
        ),
      ],
    );
  }
}
