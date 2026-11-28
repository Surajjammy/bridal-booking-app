import 'package:material_ui/material_ui.dart';

import '../../domain/portfolio_entity.dart';

/// Title, category and "2 of 5" over a fade, at the foot of the viewer.
class PortfolioCaption extends StatelessWidget {
  final PortfolioEntity item;
  final int position;
  final int total;

  const PortfolioCaption({
    super.key,
    required this.item,
    required this.position,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final subtitle = [
      if (item.category.isNotEmpty) item.category,
      if (total > 1) '$position of $total',
    ].join(' · ');

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.85)],
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 32, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (item.title.isNotEmpty)
                Text(
                  item.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              if (subtitle.isNotEmpty)
                Text(subtitle, style: const TextStyle(color: Colors.white70)),
            ],
          ),
        ),
      ),
    );
  }
}
