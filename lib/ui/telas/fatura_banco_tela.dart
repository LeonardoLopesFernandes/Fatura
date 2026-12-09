import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../data/fatura_view_model.dart';
import '../../models/mes.dart';
import '../../ui/temas.dart';
import '../../ui/componentes/campo.dart';
import '../../util/formatadores.dart';
import '../../util/currency_input_formatter.dart';

class FaturaBancoScreen extends StatefulWidget {
  final String bancoId;
  final Mes mes;
  final VoidCallback onVoltar;

  const FaturaBancoScreen({
    super.key,
    required this.bancoId,
    required this.mes,
    required this.onVoltar,
  });

  @override
  State<FaturaBancoScreen> createState() => _FaturaBancoScreenState();
}

class _FaturaBancoScreenState extends State<FaturaBancoScreen> {
  final _valor = TextEditingController();
  final _focoValor = FocusNode();

  @override
  void initState() {
    super.initState();
    final vm = Provider.of<FaturaViewModel>(context, listen: false);
    final faturaAtual = vm.faturaInformadaDoBancoNoMes(
      widget.bancoId,
      widget.mes,
    );
    _valor.text = faturaAtual > 0 ? formatarMoeda(faturaAtual) : '';
  }

  @override
  void dispose() {
    _valor.dispose();
    _focoValor.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<FaturaViewModel>(context);
    final banco = vm.bancoPorId(widget.bancoId);

    if (banco == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => widget.onVoltar());
      return Scaffold(backgroundColor: context.cores.gradienteA);
    }

    final faturaAtual = vm.faturaInformadaDoBancoNoMes(
      widget.bancoId,
      widget.mes,
    );
    final devedores = vm.faturaDoBancoBrutoNoMes(widget.bancoId, widget.mes);
    final devedoresPendentes = vm.faturaDoBancoNoMes(
      widget.bancoId,
      widget.mes,
    );
    final diferenca = faturaAtual - devedores;
    final restante = faturaAtual > 0
        ? (diferenca > 0 ? diferenca : 0.0)
        : devedoresPendentes;
    final excedente = faturaAtual > 0 && diferenca < 0 ? -diferenca : 0.0;
    final status = vm.statusFatura(widget.bancoId, widget.mes);
    final paga = vm.faturaPagaNoMes(widget.bancoId, widget.mes);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: context.cores.gradienteA,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: widget.onVoltar,
          icon: Icon(Icons.close, color: context.cores.textoSuave),
        ),
        title: Text(
          'Fatura do ${banco.nome}',
          style: TextStyle(
            color: context.cores.texto,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: context.cores.superficie.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: context.cores.texto.withValues(alpha: 0.08),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _pill(context, status),
                      const Spacer(),
                      if (banco.diaFechamento != null)
                        _infoData(context, 'Fecha', banco.diaFechamento!),
                      if (banco.diaFechamento != null &&
                          banco.diaVencimento != null)
                        const SizedBox(width: 12),
                      if (banco.diaVencimento != null)
                        _infoData(context, 'Vence', banco.diaVencimento!),
                    ],
                  ),
                  if (!paga) ...[
                    const SizedBox(height: 6),
                    Text(
                      status == 'Fechada'
                          ? 'Fatura fechada. Marque como paga quando o valor for quitado.'
                          : 'Fatura aberta. O fechamento acontece no dia ${banco.diaFechamento ?? '—'}.',
                      style: TextStyle(
                        color: context.cores.textoSuave,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(
                'Fatura paga',
                style: TextStyle(color: context.cores.texto, fontSize: 14),
              ),
              subtitle: Text(
                paga
                    ? 'Pagamento registrado em ${rotuloMesLongo(widget.mes)}'
                    : 'Marcar quando o valor for quitado',
                style: TextStyle(
                  color: context.cores.textoSuave,
                  fontSize: 11.5,
                ),
              ),
              value: paga,
              activeTrackColor: context.cores.sucesso,
              activeThumbColor: Colors.white,
              onChanged: (v) =>
                  vm.definirFaturaPagaNoMes(widget.bancoId, widget.mes, v),
            ),
            const SizedBox(height: 4),
            Campo(
              'Valor total da fatura (R\$)',
              TextField(
                controller: _valor,
                focusNode: _focoValor,
                style: TextStyle(color: context.cores.texto, fontSize: 16),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  BrazilianCurrencyInputFormatter(),
                ],
                decoration: campoCores(''),
              ),
              hint: 'R\$ 0,00',
              focusNode: _focoValor,
            ),
            const SizedBox(height: 8),
            Text(
              'Compras dos devedores no mês: ${formatarMoeda(devedores)}',
              style: TextStyle(color: context.cores.textoSuave, fontSize: 12),
            ),
            if (faturaAtual > 0)
              Text(
                'Restante para completar a fatura: ${formatarMoeda(restante)}',
                style: TextStyle(
                  color: context.cores.sucesso,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              )
            else
              Text(
                'Restante a receber dos devedores: ${formatarMoeda(restante)}',
                style: TextStyle(color: context.cores.textoSuave, fontSize: 12),
              ),
            if (excedente > 0)
              Text(
                'Compras excedem a fatura em ${formatarMoeda(excedente)}',
                style: TextStyle(
                  color: context.cores.perigo,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            if (faturaAtual > 0)
              Text(
                'Fatura informada: ${formatarMoeda(faturaAtual)}',
                style: TextStyle(
                  color: context.cores.texto.withValues(alpha: 0.38),
                  fontSize: 12,
                ),
              ),
            const SizedBox(height: 4),
            if (faturaAtual > 0)
              TextButton(
                onPressed: () {
                  vm.definirFaturaDoBancoNoMes(widget.bancoId, widget.mes, 0.0);
                  widget.onVoltar();
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.delete, color: context.cores.texto, size: 18),
                    SizedBox(width: 6),
                    Text(
                      'Limpar fatura',
                      style: TextStyle(color: context.cores.texto),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () {
                  final v = valorDeEntradaBr(_valor.text);
                  if (v <= 0) return;
                  vm.definirFaturaDoBancoNoMes(widget.bancoId, widget.mes, v);
                  widget.onVoltar();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.cores.primaria,
                  foregroundColor: context.cores.texto,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  'Salvar Fatura',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'HISTÓRICO',
              style: TextStyle(
                color: context.cores.tituloSecao,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.1,
              ),
            ),
            const SizedBox(height: 6),
            ...List.generate(6, (i) {
              final mesHistorico = widget.mes.maisMeses(-i);
              final statusMes = vm.statusFatura(widget.bancoId, mesHistorico);
              final valorMes = vm.faturaInformadaDoBancoNoMes(
                widget.bancoId,
                mesHistorico,
              );
              return Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: context.cores.superficie.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        rotuloMesLongo(mesHistorico),
                        style: TextStyle(
                          color: context.cores.texto,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      valorMes > 0 ? formatarMoeda(valorMes) : '—',
                      style: TextStyle(
                        color: context.cores.textoMedio,
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _pill(context, statusMes),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _pill(BuildContext context, String status) {
    final cor = switch (status) {
      'Paga' => context.cores.sucesso,
      'Fechada' => context.cores.primaria,
      _ => context.cores.azulClaro,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: cor.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: cor,
          fontSize: 9.5,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.4,
        ),
      ),
    );
  }

  Widget _infoData(BuildContext context, String rotulo, int dia) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          rotulo,
          style: TextStyle(color: context.cores.textoSuave, fontSize: 10),
        ),
        const SizedBox(width: 3),
        Text(
          'dia $dia',
          style: TextStyle(
            color: context.cores.texto,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
