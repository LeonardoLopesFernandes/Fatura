import 'package:flutter/material.dart';

enum ModoVisualizacao {
  lista,
  gradeImagem,
  gradeDetalhes,
  gradeImagemDetalhes,
}

extension ModoVisualizacaoX on ModoVisualizacao {
  String get rotulo {
    switch (this) {
      case ModoVisualizacao.lista:
        return 'Lista';
      case ModoVisualizacao.gradeImagem:
        return 'Grade com imagem';
      case ModoVisualizacao.gradeDetalhes:
        return 'Grade com detalhes';
      case ModoVisualizacao.gradeImagemDetalhes:
        return 'Grade com imagem e detalhes';
    }
  }

  IconData get icone {
    switch (this) {
      case ModoVisualizacao.lista:
        return Icons.view_list;
      case ModoVisualizacao.gradeImagem:
        return Icons.image;
      case ModoVisualizacao.gradeDetalhes:
        return Icons.view_module;
      case ModoVisualizacao.gradeImagemDetalhes:
        return Icons.grid_view;
    }
  }

  bool get ehGrade => this != ModoVisualizacao.lista;

  bool get mostrarImagem =>
      this == ModoVisualizacao.gradeImagem ||
      this == ModoVisualizacao.gradeImagemDetalhes;

  bool get mostrarDetalhes =>
      this == ModoVisualizacao.gradeDetalhes ||
      this == ModoVisualizacao.gradeImagemDetalhes;
}

ModoVisualizacao modoVisualizacaoPorNome(String? nome) {
  return ModoVisualizacao.values.firstWhere(
    (m) => m.name == nome,
    orElse: () => ModoVisualizacao.lista,
  );
}
