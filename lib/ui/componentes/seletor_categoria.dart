import 'package:flutter/material.dart';
import '../../data/categorias.dart';
import '../../ui/temas.dart';

class SeletorCategoria extends StatelessWidget {
  final String? selecionada;
  final ValueChanged<String?> onChanged;

  const SeletorCategoria({
    super.key,
    required this.selecionada,
    required this.onChanged,
  });

  Widget _chip({
    required BuildContext context,
    required String nome,
    required IconData icone,
    required int cor,
    required String? chave,
  }) {
    final ativo = selecionada == chave;
    return GestureDetector(
      onTap: () => onChanged(chave),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
        decoration: BoxDecoration(
          color: ativo
              ? Color(cor).withValues(alpha: 0.22)
              : context.cores.superficieElevada,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: ativo
                ? Color(cor)
                : context.cores.texto.withValues(alpha: 0.1),
            width: ativo ? 1.4 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icone,
              size: 15,
              color: ativo ? Color(cor) : context.cores.textoSuave,
            ),
            const SizedBox(width: 5),
            Text(
              nome,
              style: TextStyle(
                color: ativo ? context.cores.texto : context.cores.textoMedio,
                fontSize: 12,
                fontWeight: ativo ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        _chip(
          context: context,
          nome: 'Sem categoria',
          icone: Icons.category_outlined,
          cor: 0xFF94A3B8,
          chave: null,
        ),
        ...Categorias.DISPONIVEIS.map(
          (categoria) => _chip(
            context: context,
            nome: categoria.nome,
            icone: categoria.icone,
            cor: categoria.cor,
            chave: categoria.chave,
          ),
        ),
      ],
    );
  }
}
