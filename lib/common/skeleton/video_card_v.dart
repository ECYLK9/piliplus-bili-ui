import 'package:PiliPlus/common/skeleton/skeleton.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:material_ui/material_ui.dart';

class VideoCardVSkeleton extends StatelessWidget {
  const VideoCardVSkeleton({super.key, this.skeleton = true});

  final bool skeleton;

  @override
  Widget build(BuildContext context) {
    final color = ColorScheme.of(context).onInverseSurface;
    final child = Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: .start,
        children: [
          AspectRatio(
            aspectRatio: Style.aspectRatio,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: const .vertical(top: Style.imgRadius),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const .fromLTRB(7, 6, 7, 6),
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  Container(width: 200, height: 12, color: color),
                  Container(
                    height: 12,
                    width: 135,
                    color: color,
                    margin: const .only(top: 5),
                  ),
                  const Spacer(),
                  Container(
                    height: 10,
                    width: 85,
                    color: color,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
    if (skeleton) return Skeleton(child: child);
    return child;
  }
}
