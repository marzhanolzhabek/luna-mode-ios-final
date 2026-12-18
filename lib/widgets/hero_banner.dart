import 'package:flutter/material.dart';


class HeroBanner extends StatelessWidget {
  const HeroBanner({super.key, required this.onExplore, this.onSecondary});

  final VoidCallback onExplore;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final wide = constraints.maxWidth >= 720;
      return ClipRRect(
        borderRadius: BorderRadius.circular(wide ? 32 : 24),
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset('assets/hero.jpg', fit: BoxFit.cover,
                alignment: Alignment.centerRight),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: wide
                      ? const [Color(0xF52A1520), Color(0xBB2A1520), Color(0x002A1520)]
                      : const [Color(0xF52A1520), Color(0xBF2A1520), Color(0x552A1520)],
                    stops: const [0, .55, 1],
                  ),
                ),
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(minWidth: constraints.maxWidth, minHeight: wide ? 440 : 350),
              child: Padding(
                padding: EdgeInsets.all(wide ? 54 : 24),
                child: Align(
                  alignment: Alignment.centerLeft,
                  widthFactor: 1,
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: wide ? 540 : double.infinity),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('LUNA MODE', style: const TextStyle(color: Color(0xFFF5D9BA),
                          fontWeight: FontWeight.w700, letterSpacing: 3, fontSize: 13)),
                        const SizedBox(height: 18),
                        Text('Wear your\nstory.',
                          style: TextStyle(color: Colors.white, fontSize: wide ? 60 : 39,
                            fontFamily: 'Georgia', fontWeight: FontWeight.w500,
                            height: 1.03, letterSpacing: -1.4)),
                        const SizedBox(height: 16),
                        const Text('Discover your favorite pieces, build your wardrobe and make every day your own.',
                          style: TextStyle(color: Color(0xFFF5EDE8), fontSize: 16, height: 1.45)),
                        const SizedBox(height: 26),
                        Wrap(spacing: 12, runSpacing: 12, children: [
                          FilledButton.icon(
                            onPressed: onExplore,
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFFF5D9BA),
                              foregroundColor: const Color(0xFF351B26),
                              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16)),
                            icon: const Icon(Icons.arrow_forward_rounded),
                            label: const Text('Explore collection'),
                          ),
                          if (onSecondary != null)
                            OutlinedButton(
                              onPressed: onSecondary,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(color: Colors.white60),
                                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16)),
                              child: const Text('Find my style'),
                            ),
                        ]),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}
