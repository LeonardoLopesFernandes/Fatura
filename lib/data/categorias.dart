import 'package:flutter/material.dart';

class CategoriaCompra {
  final String chave;
  final String nome;
  final IconData icone;
  final int cor;

  const CategoriaCompra(this.chave, this.nome, this.icone, this.cor);
}

class Categorias {
  static const List<CategoriaCompra> DISPONIVEIS = [
    CategoriaCompra(
        'alimentacao', 'Alimentação', Icons.restaurant, 0xFFF97316),
    CategoriaCompra(
        'transporte', 'Transporte', Icons.directions_car, 0xFF3B82F6),
    CategoriaCompra('moradia', 'Moradia', Icons.home, 0xFF8B5CF6),
    CategoriaCompra('saude', 'Saúde', Icons.favorite, 0xFFEF4444),
    CategoriaCompra('educacao', 'Educação', Icons.school, 0xFF06B6D4),
    CategoriaCompra(
        'lazer', 'Lazer', Icons.sports_esports, 0xFFEC4899),
    CategoriaCompra(
        'compras', 'Compras', Icons.shopping_bag, 0xFFEAB308),
    CategoriaCompra('servicos', 'Serviços', Icons.build, 0xFF14B8A6),
    CategoriaCompra('outros', 'Outros', Icons.category, 0xFF94A3B8),
  ];

  static CategoriaCompra? porChave(String? chave) {
    if (chave == null) return null;
    for (final categoria in DISPONIVEIS) {
      if (categoria.chave == chave) return categoria;
    }
    return null;
  }

  static String nomeDe(String? chave) =>
      porChave(chave)?.nome ?? 'Sem categoria';
}
