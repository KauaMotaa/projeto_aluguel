import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Desenha o app como um celular sobre uma mesa, quando ele roda no
/// navegador.
///
/// O app foi desenhado para tela de telefone. Aberto maximizado num
/// monitor, cada card atravessa a tela inteira e o resultado nao se
/// parece com o que foi projetado — o que atrapalha justamente ao
/// apresentar compartilhando a tela.
///
/// A primeira versao disto apenas estreitava a coluna, encostada nas
/// bordas de cima e de baixo da janela. Apresentando, aquilo parecia
/// conteudo cortado: sem enxergar onde a tela termina, ninguem supoe que
/// a lista rola. Dai a margem, o canto arredondado e a sombra — nao sao
/// enfeite, sao o que faz a borda inferior existir aos olhos de quem
/// assiste.
///
/// So vale na web. No Android nao ha o que limitar: a tela ja e a do
/// aparelho, e envolver tudo num container ali seria desperdicio.
class MolduraDeCelular extends StatelessWidget {
  const MolduraDeCelular({super.key, required this.child});

  final Widget child;

  /// Largura de um celular comum, em pixels logicos.
  static const double largura = 412;

  /// Folga acima e abaixo do aparelho. E o que revela a borda da tela.
  static const double folga = 24;

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) return child;

    return ColoredBox(
      color: AppColors.surfaceMuted,
      child: Center(
        child: Container(
          width: largura,
          margin: const EdgeInsets.symmetric(vertical: folga),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [
              BoxShadow(
                  color: AppColors.sombra,
                  blurRadius: 28,
                  offset: Offset(0, 8)),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}
