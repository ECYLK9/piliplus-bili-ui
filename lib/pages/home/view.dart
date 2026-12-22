import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/custom_height_widget.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/scroll_physics.dart' show tabBarView;
import 'package:PiliPlus/pages/common/common_page.dart';
import 'package:PiliPlus/pages/home/controller.dart';
import 'package:PiliPlus/pages/main/controller.dart';
import 'package:PiliPlus/pages/mine/controller.dart';
import 'package:PiliPlus/utils/bili_colors.dart';
import 'package:PiliPlus/utils/extension/get_ext.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/utils/feed_back.dart';
import 'package:get/get.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:material_ui/material_ui.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends CommonPageState<HomePage>
    with AutomaticKeepAliveClientMixin {
  late ColorScheme _colorScheme;
  final _homeController = Get.putOrFind(HomeController.new);
  final _mainController = Get.find<MainController>();

  @override
  bool get needsCorrection => _homeController.hideTopBar;

  @override
  bool get wantKeepAlive => true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _colorScheme = ColorScheme.of(context);
  }

  Widget _buildTabBar({
    required TabAlignment alignment,
    bool isDesktop = false,
  }) {
    return TabBar(
      controller: _homeController.tabController,
      tabs: _homeController.tabs.map((e) => Tab(text: e.label)).toList(),
      isScrollable: true,
      dividerColor: Colors.transparent,
      dividerHeight: 0,
      splashBorderRadius: Style.mdRadius,
      tabAlignment: alignment,
      labelPadding: EdgeInsets.symmetric(horizontal: isDesktop ? 16 : 14),
      labelStyle: isDesktop
          ? const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)
          : null,
      unselectedLabelStyle: isDesktop
          ? const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w400)
          : null,
      onTap: (_) {
        feedBack();
        if (!_homeController.tabController.indexIsChanging) {
          _homeController.animateToTop();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final isMobileHeader =
        !_mainController.useSideBar && MediaQuery.isPortraitOf(context);
    final hasTabs = _homeController.tabs.length > 1;

    Widget topSection;
    if (isMobileHeader) {
      Widget tabBar;
      if (hasTabs) {
        tabBar = DecoratedBox(
          decoration: BoxDecoration(
            color: _colorScheme.surface,
            border: Border(
              bottom: BorderSide(
                width: 0.5,
                color: _colorScheme.outlineVariant,
              ),
            ),
          ),
          child: SizedBox(
            height: 40,
            width: double.infinity,
            child: _buildTabBar(
              alignment: _homeController.tabs.length <= 5
                  ? TabAlignment.center
                  : TabAlignment.start,
            ),
          ),
        );
        if (_homeController.hideTopBar &&
            _mainController.barHideType == .instant) {
          tabBar = Material(
            color: _colorScheme.surface,
            child: tabBar,
          );
        }
      } else {
        tabBar = Divider(
          height: 0.5,
          thickness: 0.5,
          color: _colorScheme.outlineVariant,
        );
      }
      topSection = Column(
        mainAxisSize: .min,
        children: [
          customAppBar(),
          tabBar,
        ],
      );
    } else {
      topSection = ColoredBox(
        color: _colorScheme.surface,
        child: SizedBox(
          height: 56,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                if (hasTabs)
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: _buildTabBar(
                        alignment: TabAlignment.start,
                        isDesktop: true,
                      ),
                    ),
                  )
                else
                  const Spacer(),
                const SizedBox(width: 16),
                SizedBox(
                  width: 260,
                  child: searchBar(isDesktop: true),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        topSection,
        Expanded(
          child: onBuild(
            tabBarView(
              controller: _homeController.tabController,
              children: _homeController.tabs.map((e) => e.page).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget customAppBar() {
    const padding = EdgeInsets.fromLTRB(12, 6, 8, 4);
    final child = Row(
      children: [
        userAvatar(colorScheme: _colorScheme, mainController: _mainController),
        const SizedBox(width: 12),
        Expanded(child: searchBar()),
        const SizedBox(width: 4),
        msgBadge(_mainController),
      ],
    );
    if (_homeController.hideTopBar) {
      if (_mainController.barOffset case final barOffset?) {
        return Obx(
          () {
            final offset = barOffset.value;
            return CustomHeightWidget(
              offset: Offset(0, -offset),
              height: Style.topBarHeight - offset,
              child: ColoredBox(
                color: _colorScheme.surface,
                child: Padding(
                  padding: padding,
                  child: child,
                ),
              ),
            );
          },
        );
      }
      if (_homeController.showTopBar case final showTopBar?) {
        return Obx(() {
          final showSearchBar = showTopBar.value;
          return AnimatedOpacity(
            opacity: showSearchBar ? 1 : 0,
            duration: const Duration(milliseconds: 300),
            child: AnimatedContainer(
              curve: Curves.easeInOutCubicEmphasized,
              duration: const Duration(milliseconds: 500),
              height: showSearchBar ? Style.topBarHeight : 0,
              color: _colorScheme.surface,
              padding: padding,
              child: child,
            ),
          );
        });
      }
    }
    return Container(
      height: Style.topBarHeight,
      color: _colorScheme.surface,
      padding: padding,
      child: child,
    );
  }

  Widget searchBar({bool isDesktop = false}) {
    final borderRadius = BorderRadius.all(
      Radius.circular(isDesktop ? 8 : 18),
    );
    final fillColor = _colorScheme.isLight
        ? BiliColors.bgPageLight
        : BiliColors.bgSubtleDark;
    return SizedBox(
      height: isDesktop ? 36 : 34,
      child: Material(
        borderRadius: borderRadius,
        color: fillColor,
        child: InkWell(
          borderRadius: borderRadius,
          splashColor: _colorScheme.primaryContainer.withValues(
            alpha: 0.25,
          ),
          onTap: () => Get.toNamed(
            '/search',
            parameters: _homeController.enableSearchWord
                ? {'hintText': _homeController.defaultSearch.value}
                : null,
          ),
          child: isDesktop
              ? Row(
                  children: [
                    const SizedBox(width: 14),
                    Expanded(
                      child: Obx(
                        () {
                          final text = _homeController.defaultSearch.value;
                          return Text(
                            text.isEmpty ? '搜索你感兴趣的视频' : text,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              color: _colorScheme.outline,
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.search_rounded,
                      size: 18,
                      color: _colorScheme.onSurfaceVariant,
                      semanticLabel: '搜索',
                    ),
                    const SizedBox(width: 12),
                  ],
                )
              : Row(
                  children: [
                    const SizedBox(width: 12),
                    Icon(
                      Icons.search_rounded,
                      size: 17,
                      color: _colorScheme.outline,
                      semanticLabel: '搜索',
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Obx(
                        () {
                          final text = _homeController.defaultSearch.value;
                          return Text(
                            text.isEmpty ? '搜索视频、番剧或UP主' : text,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              color: _colorScheme.outline,
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
        ),
      ),
    );
  }
}

Widget userAvatar({
  required ColorScheme colorScheme,
  required MainController mainController,
}) {
  return Semantics(
    label: "我的",
    child: Obx(
      () {
        if (mainController.accountService.isLogin.value) {
          return Stack(
            clipBehavior: .none,
            children: [
              NetworkImgLayer(
                type: .avatar,
                width: 34,
                height: 34,
                src: mainController.accountService.face.value,
              ),
              Positioned.fill(
                child: Material(
                  type: .transparency,
                  child: InkWell(
                    onTap: mainController.toMinePage,
                    splashColor: colorScheme.primaryContainer.withValues(
                      alpha: 0.3,
                    ),
                    customBorder: const CircleBorder(),
                  ),
                ),
              ),
              Positioned(
                right: -4,
                bottom: -4,
                child: Obx(
                  () => MineController.anonymity.value
                      ? IgnorePointer(
                          child: Container(
                            padding: const .all(2),
                            decoration: BoxDecoration(
                              shape: .circle,
                              color: colorScheme.secondaryContainer,
                            ),
                            child: Icon(
                              size: 14,
                              MdiIcons.incognito,
                              color: colorScheme.onSecondaryContainer,
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          );
        }
        return SizedBox(
          width: 34,
          height: 34,
          child: Material(
            shape: const CircleBorder(),
            color: colorScheme.isLight
                ? BiliColors.bgPageLight
                : BiliColors.bgSubtleDark,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: mainController.toMinePage,
              child: Center(
                child: Text(
                  '登录',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.primary,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}

Widget msgBadge(MainController mainController) {
  return Obx(
    () {
      if (mainController.accountService.isLogin.value) {
        final count = mainController.msgUnReadCount.value;
        final isNumBadge = mainController.msgBadgeMode == .number;
        return IconButton(
          tooltip: '消息',
          visualDensity: .compact,
          onPressed: () {
            mainController
              ..clearUnreadMsg()
              ..lastCheckUnreadAt = DateTime.now().millisecondsSinceEpoch;
            Get.toNamed('/whisper');
          },
          icon: Badge(
            isLabelVisible:
                mainController.msgBadgeMode != .hidden && count != null,
            alignment: isNumBadge
                ? const Alignment(0.0, -0.85)
                : const Alignment(1.0, -0.85),
            label: isNumBadge && count != null ? Text(count) : null,
            child: const Icon(Icons.mail_outline_rounded, size: 21),
          ),
        );
      }
      return const SizedBox.shrink();
    },
  );
}
