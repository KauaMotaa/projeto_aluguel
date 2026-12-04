import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Segura o app na largura de um celular quando ele roda no navegador.
///
/// O app foi desenhado para tela de telefone. Aberto maximizado num
/// monitor, cada card atravessa a tela inteira e o resultado nao se
/// parece com o que foi projetado — o que atrapalha justamente numa
/// apresentacao, onde a janela do navegador e o que as pessoas veem.
///
/// So vale na web. No Android nao ha o que limitar: a tela ja e a do
/// aparelho, e envolver tudo num container ali seria desperdicio.
///
/// A altura fica livre de proposito. Fixar uma faria o conteudo ser
/// cortado em janela baixa, e cortar a tela e pior do que ela ficar
/// mais alta que um celular de verdade.
class MolduraDeCelular extends StatelessWidget {
  const MolduraDeCelular({super.key, required this.child});

  final Widget child;

  /// Largura de um celular comum, em pixels logicos.
  static const double largura = 412;

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) return child;

    return ColoredBox(
      color: AppColors.surfaceMuted,
      child: Center(
        child: Container(
          width: largura,
          clipBehavior: Clip.antiAlias,
          decoration: const BoxDecoration(
            color: AppColors.background,
            border: Border.symmetric(
              vertical: BorderSide(color: AppColors.border),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
