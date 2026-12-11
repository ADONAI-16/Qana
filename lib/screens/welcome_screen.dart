import 'package:flutter/material.dart';
import '../theme/app_themes.dart';
import 'login_screen.dart';
import 'create_account_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gold = AppColors.gold;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Scenic background from the Figma design.
          Image.asset(
            'assets/images/featured_bg.jpg',
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),

          // Dark overlay keeps the text readable.
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF101210).withValues(alpha: 0.30),
                  const Color(0xFF101210).withValues(alpha: 0.52),
                  const Color(0xFF101210).withValues(alpha: 0.94),
                  const Color(0xFF101210),
                ],
                stops: const [0.0, 0.34, 0.70, 1.0],
              ),
            ),
          ),

          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isShortScreen = constraints.maxHeight < 700;
                final horizontalPadding = constraints.maxWidth < 360
                    ? 22.0
                    : 28.0;
                final sectionGap = isShortScreen ? 24.0 : 34.0;

                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        isShortScreen ? 20 : 28,
                        horizontalPadding,
                        isShortScreen ? 18 : 26,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Brand icon.
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: const Color(0xFF151612).withValues(alpha: 0.65),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: gold.withValues(alpha: 0.60),
                                width: 1.1,
                              ),
                            ),
                            child: Icon(
                              Icons.menu_book_rounded,
                              size: 42,
                              color: gold,
                            ),
                          ),

                          const SizedBox(height: 12),

                          // QaNa brand name.
                          Text(
                            'ቃና',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: isShortScreen ? 44 : 50,
                              fontWeight: FontWeight.w700,
                              height: 1.35,
                              color: gold,
                            ),
                          ),

                          SizedBox(height: sectionGap + 6),

                          // Main Amharic welcome message.
                          Text(
                            'ቀጣዩን የሚወዱትን\nታሪክ ያግኙ',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: isShortScreen ? 27 : 29,
                              fontWeight: FontWeight.w700,
                              height: 1.55,
                              color: colors.onSurface,
                            ),
                          ),

                          const SizedBox(height: 14),

                          // Supporting Amharic text.
                          Text(
                            'የልብ-ወለድ ወዳጆች ዋነኛ መድረክ',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.7,
                              fontWeight: FontWeight.w400,
                              color: colors.onSurface.withValues(alpha: 0.55),
                            ),
                          ),

                          SizedBox(height: sectionGap + 8),

                          // Primary action.
                          SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const CreateAccountScreen(),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: gold,
                                foregroundColor: const Color(0xFF151515),
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: const [
                                  Text(
                                    'Get Started',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Icon(Icons.arrow_forward_rounded, size: 21),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 8),

                          // Existing account navigation.
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const LoginScreen(),
                                ),
                              );
                            },
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                              minimumSize: const Size(0, 44),
                              tapTargetSize: MaterialTapTargetSize.padded,
                            ),
                            child: Text(
                              'I already have an account  →',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: colors.onSurface.withValues(alpha: 0.88),
                              ),
                            ),
                          ),

                          const SizedBox(height: 18),

                          // Brand tagline.
                          Text(
                            'AMHARIC STORIES. BOUNDLESS IMAGINATION.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 9,
                              height: 1.6,
                              letterSpacing: 1.3,
                              fontWeight: FontWeight.w600,
                              color: gold.withValues(alpha: 0.90),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
