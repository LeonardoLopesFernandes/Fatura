import 'package:flutter/material.dart';
import '../../models/banco.dart';
import '../../ui/temas.dart';
import '../../ui/componentes/banco_logo.dart';

Future<String?> mostrarSeletorBanco(
  BuildContext context, {
  required List<Banco> bancos,
  String? atual,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _SeletorBancoDialog(bancos: bancos, atual: atual),
  );
}

class _SeletorBancoDialog extends StatefulWidget {
  final List<Banco> bancos;
  final String? atual;

  const _SeletorBancoDialog({required this.bancos, required this.atual});

  @override
  State<_SeletorBancoDialog> createState() => _SeletorBancoDialogState();
}

class _SeletorBancoDialogState extends State<_SeletorBancoDialog> {
  String _busca = '';

  @override
  Widget build(BuildContext context) {
    final termo = _busca.trim().toLowerCase();
    final bancos = termo.isEmpty
        ? widget.bancos
        : widget.bancos
            .where((b) => b.nome.toLowerCase().contains(termo))
            .toList();

    return AlertDialog(
      backgroundColor: context.cores.superficie,
      title: Text('Escolher cartão',
          style: TextStyle(color: context.cores.texto)),
      content: SizedBox(
        width: double.maxFinite,
        height: MediaQuery.of(context).size.height * 0.55,
        child: Column(
          children: [
            TextField(
              onChanged: (v) => setState(() => _busca = v),
              style:
                  TextStyle(color: context.cores.texto, fontSize: 15),
              decoration: InputDecoration(
                hintText: 'Buscar banco...',
                hintStyle: TextStyle(
                    color: context.cores.textoSuave, fontSize: 14),
                prefixIcon:
                    Icon(Icons.search, color: context.cores.textoSuave),
                filled: true,
                fillColor: context.cores.superficieElevada,
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: bancos.isEmpty
                  ? Center(
                      child: Text('Nenhum banco encontrado.',
                          style: TextStyle(
                              color: context.cores.textoSuave)),
                    )
                  : GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        childAspectRatio: 0.82,
                      ),
                      itemCount: bancos.length,
                      itemBuilder: (_, i) {
                        final banco = bancos[i];
                        final selecionado = banco.id == widget.atual;
                        return GestureDetector(
                          onTap: () =>
                              Navigator.of(context).pop(banco.id),
                          child: Container(
                            decoration: BoxDecoration(
                              color: selecionado
                                  ? Color(banco.cor).withOpacity(0.18)
                                  : context.cores.superficieElevada,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: selecionado
                                    ? Color(banco.cor)
                                    : context.cores.texto
                                        .withOpacity(0.1),
                                width: selecionado ? 1.5 : 1,
                              ),
                            ),
                            padding: const EdgeInsets.all(6),
                            child: Column(
                              mainAxisAlignment:
                                  MainAxisAlignment.center,
                              children: [
                                BancoLogo(
                                  banco: banco,
                                  tamanho: 44,
                                  raio: 12,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  banco.nome,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: context.cores.texto,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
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
