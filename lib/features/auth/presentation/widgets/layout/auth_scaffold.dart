import 'package:flutter/material.dart';

import '../../../../../core/widgets/accent_glow_background.dart';

/// Gemeinsames Grundgerüst der Authentifizierungsseiten.
///
/// Der Inhalt ist zentriert, in der Breite begrenzt und bei geöffneter
/// Tastatur scrollbar. Ein Tippen neben die Eingabefelder schließt sie.
class AuthScaffold extends StatelessWidget {
  static const double _maxContentWidth = 440.0;

  final Widget child;

  /// Zeigt oben links einen Zurück-Button, wenn gesetzt.
  final VoidCallback? onBackPressed;

  const AuthScaffold({super.key, required this.child, this.onBackPressed});

  @override
  Widget build(BuildContext context) {
    final onBackPressed = this.onBackPressed;

    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Stack(
          children: [
            const AccentGlowBackground(),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          24.0,
                          onBackPressed == null ? 24.0 : 64.0,
                          24.0,
                          24.0,
                        ),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: _maxContentWidth,
                          ),
                          child: child,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (onBackPressed != null)
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: IconButton(
                    onPressed: onBackPressed,
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).backButtonTooltip,
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
