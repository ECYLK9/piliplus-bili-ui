import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/badge.dart';
import 'package:PiliPlus/common/widgets/image/image_save.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/stat/stat.dart';
import 'package:PiliPlus/common/widgets/video_popup_menu.dart';
import 'package:PiliPlus/http/search.dart';
import 'package:PiliPlus/models/home/rcmd/result.dart';
import 'package:PiliPlus/models/model_rec_video_item.dart';
import 'package:PiliPlus/models_new/video/video_detail/dimension.dart';
import 'package:PiliPlus/utils/app_scheme.dart';
import 'package:PiliPlus/utils/date_utils.dart';
import 'package:PiliPlus/utils/duration_utils.dart';
import 'package:PiliPlus/utils/extension/dimension_ext.dart';
import 'package:PiliPlus/utils/id_utils.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

// 视频卡片 - 垂直布局
class VideoCardV extends StatelessWidget {
  final BaseRcmdVideoItemModel videoItem;
  final VoidCallback? onRemove;

  const VideoCardV({
    super.key,
    required this.videoItem,
    this.onRemove,
  });

  Future<void> onPushDetail() async {
    switch (videoItem.goto) {
      case 'bangumi':
        PageUtils.viewPgc(epId: videoItem.param!);
        break;
      case 'av':
        var bvid = videoItem.bvid ?? IdUtils.av2bv(videoItem.aid!);
        var cid = videoItem.cid;
        bool isVertical = false;
        Dimension? dimension;
        if (videoItem is RcmdVideoItemAppModel) {
          if (videoItem.uri case final uri?) {
            isVertical = uri.isVerticalFromUri;
          }
        }
        if (cid == null) {
          if (await SearchHttp.ab2cWithDimension(aid: videoItem.aid, bvid: bvid)
              case final res?) {
            cid = res.cid;
            dimension = res.dimension;
          }
        }
        if (cid != null) {
          PageUtils.toVideoPage(
            aid: videoItem.aid,
            bvid: bvid,
            cid: cid,
            cover: videoItem.cover,
            title: videoItem.title,
            isVertical: isVertical,
            dimension: dimension,
          );
        }
        break;
      // 动态
      case 'picture':
        try {
          PiliScheme.routePushFromUrl(videoItem.uri!);
        } catch (err) {
          SmartDialog.showToast(err.toString());
        }
        break;
      default:
        if (videoItem.uri?.isNotEmpty == true) {
          PiliScheme.routePushFromUrl(videoItem.uri!);
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = PlatformUtils.isDesktop;
    void onLongPress() => imageSaveDialog(
      title: videoItem.title,
      cover: videoItem.cover,
      bvid: videoItem.bvid,
    );
    final coverBorderRadius = isDesktop
        ? const BorderRadius.all(Radius.circular(8))
        : const BorderRadius.vertical(top: Style.imgRadius);

    final inner = InkWell(
      onTap: onPushDetail,
      onLongPress: onLongPress,
      onSecondaryTap: PlatformUtils.isMobile ? null : onLongPress,
      borderRadius: isDesktop
          ? const BorderRadius.all(Radius.circular(8))
          : Style.mdRadius,
      hoverColor: isDesktop ? Colors.transparent : null,
      child: Column(
        crossAxisAlignment: .start,
        children: [
          ClipRRect(
            borderRadius: coverBorderRadius,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                AspectRatio(
                  aspectRatio: Style.aspectRatio,
                  child: NetworkImgLayer.adaptive(
                    src: videoItem.cover,
                    borderRadius: coverBorderRadius,
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: _buildCoverOverlay(isDesktop: isDesktop),
                ),
              ],
            ),
          ),
          content(context, isDesktop: isDesktop),
        ],
      ),
    );

    if (isDesktop) {
      return _DesktopHoverVideoCard(
        menu: videoItem.goto == 'av'
            ? VideoPopupMenu(
                iconSize: 16,
                videoItem: videoItem,
                onRemove: onRemove,
              )
            : null,
        child: Material(
          type: MaterialType.transparency,
          child: inner,
        ),
      );
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Card(
          clipBehavior: Clip.antiAlias,
          child: inner,
        ),
        if (videoItem.goto == 'av')
          Positioned(
            right: -4,
            bottom: -1,
            width: 28,
            height: 28,
            child: VideoPopupMenu(
              iconSize: 16,
              videoItem: videoItem,
              onRemove: onRemove,
            ),
          ),
      ],
    );
  }

  Widget _buildCoverOverlay({bool isDesktop = false}) {
    return IgnorePointer(
      child: Container(
        height: isDesktop ? 38 : 36,
        padding: isDesktop
            ? const EdgeInsets.fromLTRB(8, 12, 8, 6)
            : const EdgeInsets.fromLTRB(6, 10, 6, 5),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              Color(0xBA000000),
            ],
          ),
        ),
        child: Row(
          children: [
            StatWidget(
              type: .play,
              value: videoItem.stat.view,
              color: Colors.white,
              iconSize: isDesktop ? 13.5 : 13,
            ),
            if (videoItem.goto != 'picture') ...[
              SizedBox(width: isDesktop ? 8 : 6),
              StatWidget(
                type: .danmaku,
                value: videoItem.stat.danmu,
                color: Colors.white,
                iconSize: isDesktop ? 13.5 : 13,
              ),
            ],
            const Spacer(),
            if (videoItem.duration > 0)
              Text(
                DurationUtils.formatDuration(videoItem.duration),
                style: TextStyle(
                  fontSize: isDesktop ? 11.5 : 11,
                  height: 1.1,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpTag(Color color) {
    return Container(
      margin: const .only(right: 3),
      padding: const .symmetric(horizontal: 2.5, vertical: 0.5),
      decoration: BoxDecoration(
        borderRadius: const .all(.circular(2.5)),
        border: Border.all(
          width: 0.8,
          color: color.withValues(alpha: 0.75),
        ),
      ),
      child: Text(
        'UP',
        style: TextStyle(
          fontSize: 8.5,
          height: 1.05,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget content(BuildContext context, {bool isDesktop = false}) {
    final theme = Theme.of(context);
    final hasSpecialBadge =
        videoItem.goto == 'bangumi' ||
        videoItem.rcmdReason != null ||
        videoItem.goto == 'picture' ||
        videoItem.isFollowed;
    final String pubStr = videoItem is RcmdVideoItemModel
        ? DateFormatUtils.dateFormat(
            videoItem.pubdate,
            short: shortFormat,
            long: longFormat,
          )
        : '';
    return Expanded(
      child: Padding(
        padding: isDesktop
            ? const EdgeInsets.only(top: 9, bottom: 2)
            : const EdgeInsets.fromLTRB(7, 6, 7, 6),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Expanded(
              child: Text(
                videoItem.title,
                maxLines: 2,
                overflow: .ellipsis,
                style: TextStyle(
                  fontSize: isDesktop ? 14.5 : 13.5,
                  height: isDesktop ? 1.4 : 1.36,
                  fontWeight: FontWeight.w500,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
            Row(
              spacing: 2,
              children: [
                if (videoItem.goto == 'bangumi')
                  PBadge(
                    text: videoItem.pgcBadge,
                    isStack: false,
                    size: .small,
                    type: .line_primary,
                    fontSize: 9,
                  ),
                if (videoItem.rcmdReason != null)
                  PBadge(
                    text: videoItem.rcmdReason,
                    isStack: false,
                    size: .small,
                    type: .secondary,
                  ),
                if (videoItem.goto == 'picture')
                  const PBadge(
                    text: '动态',
                    isStack: false,
                    size: .small,
                    type: .line_primary,
                    fontSize: 9,
                  ),
                if (videoItem.isFollowed && videoItem.rcmdReason == null)
                  const PBadge(
                    text: '已关注',
                    isStack: false,
                    size: .small,
                    type: .secondary,
                  ),
                if (!hasSpecialBadge) _buildUpTag(theme.colorScheme.outline),
                Expanded(
                  flex: 1,
                  child: Text(
                    pubStr.isNotEmpty
                        ? '${videoItem.owner.name} · $pubStr'
                        : videoItem.owner.name.toString(),
                    maxLines: 1,
                    overflow: .ellipsis,
                    semanticsLabel: 'UP：${videoItem.owner.name}',
                    style: TextStyle(
                      height: 1.3,
                      fontSize: isDesktop ? 12.5 : 11.5,
                      color: theme.colorScheme.outline,
                    ),
                  ),
                ),
                if (videoItem.goto == 'av')
                  SizedBox(width: isDesktop ? 18 : 14),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static final shortFormat = DateFormat('M-d');
  static final longFormat = DateFormat('yy-M-d');
}

class _DesktopHoverVideoCard extends StatefulWidget {
  const _DesktopHoverVideoCard({
    required this.child,
    this.menu,
  });

  final Widget child;
  final Widget? menu;

  @override
  State<_DesktopHoverVideoCard> createState() => _DesktopHoverVideoCardState();
}

class _DesktopHoverVideoCardState extends State<_DesktopHoverVideoCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          widget.child,
          if (widget.menu != null)
            Positioned(
              right: -4,
              bottom: -2,
              width: 28,
              height: 28,
              child: IgnorePointer(
                ignoring: !_hovered,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 120),
                  opacity: _hovered ? 1.0 : 0.0,
                  child: widget.menu!,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
