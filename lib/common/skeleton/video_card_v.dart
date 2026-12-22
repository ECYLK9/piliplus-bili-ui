import 'package:PiliPlus/common/skeleton/skeleton.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';

class VideoCardVSkeleton extends StatelessWidget {
  const VideoCardVSkeleton({super.key, this.skeleton = true});

  final bool skeleton;

  @override
  Widget build(BuildContext context) {
    final isDesktop = PlatformUtils.isDesktop;
    final color = ColorScheme.of(context).onInverseSurface;
    final content = Column(
      crossAxisAlignment: .start,
      children: [
        AspectRatio(
          aspectRatio: Style.aspectRatio,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              borderRadius: isDesktop
                  ? const .all(.circular(8))
                  : const .vertical(top: Style.imgRadius),
            ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: isDesktop
                ? const EdgeInsets.only(top: 9, bottom: 2)
                : const EdgeInsets.fromLTRB(7, 6, 7, 6),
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
    );
    final child = isDesktop
        ? content
        : Card(
            clipBehavior: Clip.antiAlias,
            child: content,
          );
    if (skeleton) return Skeleton(child: child);
    return child;
  }
}
