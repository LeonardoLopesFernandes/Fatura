import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../../models/grupo.dart';
import '../../models/mes.dart';
import '../../ui/temas.dart';
import '../../ui/componentes/banco_logo.dart';
import '../../ui/componentes/pix_sheet.dart';
import '../../util/formatadores.dart';

void mostrarCobrancaIndividual(
  BuildContext context, {
  required String nome,
  required List<Grupo> grupos,
  required double valorTotal,
  required Mes mes,
}) {
  if (valorTotal <= 0) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Nada a receber neste mês.')));
    return;
  }

  final mensagem = _montarMensagem(
    nome: nome,
    grupos: grupos,
    valorTotal: valorTotal,
    mes: mes,
  );

  showModalBottomSheet(
    context: context,
    backgroundColor: context.cores.superficie,
    isScrollControlled: true,
    builder: (sheetContext) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 4,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: context.cores.texto.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: context.cores.primaria.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.campaign_outlined,
                    color: context.cores.primaria,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Cobrança individual',
                        style: TextStyle(
                          color: context.cores.texto,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '$nome · ${rotuloMesLongo(mes)}',
                        style: TextStyle(
                          color: context.cores.textoSuave,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  formatarMoeda(valorTotal),
                  style: TextStyle(
                    color: context.cores.texto,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              leading: const Icon(Icons.pix, color: Color(0xFF4DB6AC)),
              title: Text(
                'Pix do total',
                style: TextStyle(color: context.cores.texto),
              ),
              subtitle: Text(
                'Gerar código com o valor total',
                style: TextStyle(color: context.cores.textoSuave, fontSize: 12),
              ),
              onTap: () {
                Navigator.of(sheetContext).pop();
                Future.microtask(() {
                  if (context.mounted) {
                    cobrarTotalDevedor(
                      context,
                      grupos: grupos,
                      valorTotal: valorTotal,
                    );
                  }
                });
              },
            ),
            if (grupos.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.only(top: 6, bottom: 4),
                child: Text(
                  'PIX POR BANCO',
                  style: TextStyle(
                    color: context.cores.tituloSecao,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),
              ...grupos.map((grupo) {
                final subtotal = grupo.compras.fold(
                  0.0,
                  (s, c) => s + c.valorIndividual,
                );
                final chave = grupo.banco.chavePix?.trim() ?? '';
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                  leading: BancoLogo(banco: grupo.banco, tamanho: 36, raio: 10),
                  title: Text(
                    grupo.banco.nome,
                    style: TextStyle(color: context.cores.texto),
                  ),
                  subtitle: Text(
                    chave.isEmpty ? 'Sem chave Pix' : chave,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: context.cores.textoSuave,
                      fontSize: 12,
                    ),
                  ),
                  trailing: Text(
                    formatarMoeda(subtotal),
                    style: TextStyle(
                      color: context.cores.texto,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    Future.microtask(() {
                      if (context.mounted) {
                        mostrarCobrancaPix(
                          context,
                          banco: grupo.banco,
                          valor: subtotal,
                        );
                      }
                    });
                  },
                );
              }),
            ],
            const Divider(height: 20),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              leading: Icon(Icons.share, color: context.cores.azulClaro),
              title: Text(
                'Enviar cobrança',
                style: TextStyle(color: context.cores.texto),
              ),
              subtitle: Text(
                'Compartilhar o resumo por WhatsApp e outros apps',
                style: TextStyle(color: context.cores.textoSuave, fontSize: 12),
              ),
              onTap: () {
                Navigator.of(sheetContext).pop();
                Share.share(mensagem, subject: 'Cobrança - $nome');
              },
            ),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              leading: Icon(Icons.copy, color: context.cores.textoSuave),
              title: Text(
                'Copiar mensagem',
                style: TextStyle(color: context.cores.texto),
              ),
              onTap: () {
                Clipboard.setData(ClipboardData(text: mensagem));
                Navigator.of(sheetContext).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Mensagem de cobrança copiada.'),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    ),
  );
}

String _montarMensagem({
  required String nome,
  required List<Grupo> grupos,
  required double valorTotal,
  required Mes mes,
}) {
  final buffer = StringBuffer();
  buffer.writeln('Olá, $nome!');
  buffer.writeln(
    'Sua fatura de ${rotuloMesLongo(mes)} está em ${formatarMoeda(valorTotal)}.',
  );
  if (grupos.isNotEmpty) {
    buffer.writeln('');
    for (final grupo in grupos) {
      final subtotal = grupo.compras.fold(0.0, (s, c) => s + c.valorIndividual);
      buffer.writeln('${grupo.banco.nome}: ${formatarMoeda(subtotal)}');
      for (final compra in grupo.compras) {
        buffer.writeln(
          '  - ${compra.descricao}: ${formatarMoeda(compra.valorIndividual)}',
        );
      }
      final chave = grupo.banco.chavePix?.trim() ?? '';
      if (chave.isNotEmpty) {
        buffer.writeln('  Pix: $chave');
      }
      buffer.writeln('');
    }
  }
  return buffer.toString();
}
