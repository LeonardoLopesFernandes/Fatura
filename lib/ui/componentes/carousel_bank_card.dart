import 'package:flutter/material.dart';
import '../../models/banco.dart';
import '../../ui/tema.dart';
import '../../ui/componentes/banco_logo.dart';
import '../../util/formatadores.dart';

class CarouselBankCard extends StatelessWidget {
  final Banco banco;
  final double saldo;
  final double restante;
  final double faturaInformada;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? status;

  const CarouselBankCard({
    super.key,
    required this.banco,
    required this.saldo,
    this.restante = 0.0,
    this.faturaInformada = 0.0,
    this.onTap,
    this.onLongPress,
    this.status,
  });

  @override
  Widget build(BuildContext context) {
    final corTexto = contrastePara(banco.cor);
    final fundoEscuro = Color.lerp(Color(banco.cor), Colors.black, 0.35)!;
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        width: 172,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(banco.cor), fundoEscuro],
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                BancoLogo(banco: banco, tamanho: 30, raio: 8),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    banco.nome,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: corTexto,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (status != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: corTexto.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      status!,
                      style: TextStyle(
                        color: corTexto,
                        fontSize: 8.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              formatarMoeda(saldo),
              style: TextStyle(
                color: corTexto,
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              faturaInformada > 0
                  ? 'inf ${formatarMoeda(faturaInformada)} · resta ${formatarMoeda(restante)}'
                  : 'resta ${formatarMoeda(restante)}',
              style: TextStyle(
                color: corTexto.withValues(alpha: 0.85),
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
