import 'package:app/demo/demo_screen.dart';
import 'package:app/di/app_container.dart';
import 'package:depend/depend.dart';
import 'package:material_ui/material_ui.dart';

class ReviewTile extends StatelessWidget {
  const ReviewTile({super.key});

  @override
  Widget build(BuildContext context) => DemoTile(
    title: 'kit_review',
    subtitle: 'Asks for a review (once per 7 days)',
    action: 'Ask',
    onPressed: (context) async {
      final c = DependencyProvider.of<AppContainer>(context, listen: false);
      final can = await c.review.canAsk();
      c.logger.info('Review: can ask = $can');
      await c.review.maybeAsk();
    },
  );
}
