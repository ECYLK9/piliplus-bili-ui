import 'dart:io';

import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/floating_navigation_bar.dart';
import 'package:PiliPlus/common/widgets/flutter/pop_scope.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/main_layout.dart';
import 'package:PiliPlus/common/widgets/route_aware_mixin.dart';
import 'package:PiliPlus/models/common/nav_bar_config.dart';
import 'package:PiliPlus/models/common/theme/theme_type.dart';
import 'package:PiliPlus/pages/home/view.dart';
import 'package:PiliPlus/pages/main/controller.dart';
import 'package:PiliPlus/pages/mine/controller.dart';
import 'package:PiliPlus/utils/android/bindings.g.dart';
import 'package:PiliPlus/utils/app_scheme.dart';
import 'package:PiliPlus/utils/bili_colors.dart';
import 'package:PiliPlus/utils/desktop/tray_controller.dart';
import 'package:PiliPlus/utils/desktop/window_controller.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/utils/mobile_observer.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/utils/theme_utils.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nativeapi/nativeapi.dart' as nativeapi;

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends PopScopeState<MainApp>
    with RouteAware, RouteAwareMixin, WidgetsBindingObserver {
  final _mainController = Get.put(MainController());
  late EdgeInsets _padding;
  late ColorScheme _colorScheme;
  Brightness? _brightness;

  @override
  bool get initCanPop => false;

  @override
  void initState() {
    super.initState();
    addObserverMobile(this);
    if (Platform.isMacOS) {
      HardwareKeyboard.instance.addHandler(_handleKeyEvent);
    }
    if (PlatformUtils.isDesktop) {
      WindowController.instance.init();
      TrayController.instance.init();
    }
    if (!Platform.isMacOS) {
      PiliScheme.init();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _padding = MediaQuery.viewPaddingOf(context);
    _colorScheme = ColorScheme.of(context);
    final brightness = _colorScheme.brightness;
    NetworkImgLayer.reduce =
        NetworkImgLayer.reduceLuxColor != null && brightness.isDark;
    if (PlatformUtils.isDesktop) {
      if (_brightness != brightness) {
        _brightness = brightness;
        nativeapi.Application.instance.setBrightness(
          brightness == .dark ? .dark : .light,
        );
      }
    }
    if (!_mainController.useSideBar) {
      _mainController.useBottomNav = MediaQuery.isPortraitOf(context);
    }
  }

  @override
  void didPopNext() {
    addObserverMobile(this);
    _mainController
      ..checkUnreadDynamic()
      ..checkDefaultSearch(true)
      ..checkUnread(_mainController.useBottomNav);
    super.didPopNext();
  }

  @override
  void didPushNext() {
    removeObserverMobile(this);
    super.didPushNext();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _mainController
        ..checkUnreadDynamic()
        ..checkDefaultSearch(true)
        ..checkUnread(_mainController.useBottomNav);
    }
  }

  @override
  void dispose() {
    if (Platform.isMacOS) {
      HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    }
    if (PlatformUtils.isDesktop) {
      WindowController.instance.dispose();
      TrayController.instance.dispose();
    }
    removeObserverMobile(this);
    PiliScheme.listener?.cancel();
    GStorage.close();
    super.dispose();
  }

  bool _handleKeyEvent(KeyEvent event) {
    return event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.keyR &&
        HardwareKeyboard.instance.isMetaPressed &&
        _mainController.refreshRecommendations();
  }

  @pragma('vm:prefer-inline')
  static void _onBack() {
    if (Platform.isAndroid) {
      AndroidHelper.back();
    }
  }

  @override
  void onPopInvokedWithResult(bool didPop, Object? result) {
    if (_mainController.directExitOnBack) {
      _onBack();
    } else {
      if (_mainController.selectedIndex.value != 0) {
        _mainController
          ..setIndex(0)
          ..barOffset?.value = 0.0
          ..showBottomBar?.value = true
          ..setSearchBar();
      } else {
        _onBack();
      }
    }
  }

  Widget? get _bottomNav {
    Widget? bottomNav;
    if (_mainController.navigationBars.length > 1) {
      if (_mainController.floatingNavBar) {
        bottomNav = Obx(
          () => FloatingNavigationBar(
            onDestinationSelected: _mainController.setIndex,
            selectedIndex: _mainController.selectedIndex.value,
            destinations: _mainController.navigationBars
                .map(
                  (e) => FloatingNavigationDestination(
                    label: e.label,
                    icon: _buildIcon(type: e),
                    selectedIcon: _buildIcon(type: e, selected: true),
                  ),
                )
                .toList(),
          ),
        );
      } else if (_mainController.enableMYBar) {
        bottomNav = Obx(
          () => NavigationBar(
            maintainBottomViewPadding: true,
            onDestinationSelected: _mainController.setIndex,
            selectedIndex: _mainController.selectedIndex.value,
            destinations: _mainController.navigationBars
                .map(
                  (e) => NavigationDestination(
                    label: e.label,
                    icon: _buildIcon(type: e),
                    selectedIcon: _buildIcon(type: e, selected: true),
                  ),
                )
                .toList(),
          ),
        );
      } else {
        bottomNav = DecoratedBox(
          decoration: BoxDecoration(
            color: _colorScheme.surface,
            border: Border(
              top: BorderSide(
                width: 0.5,
                color: _colorScheme.outlineVariant,
              ),
            ),
          ),
          child: Obx(
            () => BottomNavigationBar(
              currentIndex: _mainController.selectedIndex.value,
              onTap: _mainController.setIndex,
              elevation: 0,
              backgroundColor: Colors.transparent,
              selectedItemColor: _colorScheme.primary,
              unselectedItemColor: _colorScheme.onSurfaceVariant,
              iconSize: 22,
              selectedFontSize: 11,
              unselectedFontSize: 11,
              selectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
              unselectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.w400,
                height: 1.35,
              ),
              type: .fixed,
              items: _mainController.navigationBars
                  .map(
                    (e) => BottomNavigationBarItem(
                      label: e.label,
                      icon: Padding(
                        padding: const .only(top: 2),
                        child: _buildIcon(type: e),
                      ),
                      activeIcon: Padding(
                        padding: const .only(top: 2),
                        child: _buildIcon(type: e, selected: true),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        );
      }

      if (_mainController.hideBottomBar) {
        if (_mainController.barOffset case final barOffset?) {
          return Obx(
            () => FractionalTranslation(
              translation: Offset(
                0.0,
                barOffset.value / Style.topBarHeight,
              ),
              child: bottomNav,
            ),
          );
        }
        if (_mainController.showBottomBar case final showBottomBar?) {
          return Obx(
            () => AnimatedSlide(
              curve: Curves.easeInOutCubicEmphasized,
              duration: const Duration(milliseconds: 500),
              offset: Offset(0, showBottomBar.value ? 0 : 1),
              child: bottomNav,
            ),
          );
        }
      }
    }

    return bottomNav;
  }

  void _toggleDesktopTheme() {
    if (Get.isRegistered<MineController>()) {
      Get.find<MineController>().onChangeTheme();
      return;
    }
    final curr = Pref.themeType;
    final next = ThemeType.values[(curr.index + 1) % ThemeType.values.length];
    GStorage.setting.put(SettingBoxKey.themeMode, next.index);
    Get.changeThemeMode(ThemeUtils.themeMode = next.toThemeMode);
  }

  Widget _sideBar() {
    final hideLabel = _mainController.hideSideBarLabel;
    final railWidth = (hideLabel ? 60.0 : 68.0) + _padding.left;
    final sideBg = _colorScheme.isLight
        ? BiliColors.bgSubtleLight
        : const Color(0xFF141517);

    return ColoredBox(
      color: sideBg,
      child: SizedBox(
        width: railWidth,
        child: Padding(
          padding: .only(
            top: 16 + _padding.top,
            left: _padding.left,
            bottom: 14 + _padding.bottom,
          ),
          child: Column(
            children: [
              userAvatar(
                colorScheme: _colorScheme,
                mainController: _mainController,
              ),
              const SizedBox(height: 18),
              if (_mainController.navigationBars.length > 1)
                Expanded(
                  child: Obx(() {
                    final selectedIdx = _mainController.selectedIndex.value;
                    return ListView.separated(
                      padding: const .symmetric(horizontal: 8),
                      physics: const ClampingScrollPhysics(),
                      itemCount: _mainController.navigationBars.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 6),
                      itemBuilder: (context, index) {
                        final item = _mainController.navigationBars[index];
                        final selected = selectedIdx == index;
                        final fgColor = selected
                            ? _colorScheme.primary
                            : _colorScheme.onSurfaceVariant;
                        final bgColor = selected
                            ? (_colorScheme.isLight
                                  ? Colors.white
                                  : BiliColors.bgCardDark)
                            : Colors.transparent;
                        return Material(
                          color: bgColor,
                          borderRadius: const .all(.circular(8)),
                          child: InkWell(
                            borderRadius: const .all(.circular(8)),
                            onTap: () => _mainController.setIndex(index),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: hideLabel ? 11 : 8,
                                horizontal: 4,
                              ),
                              child: Column(
                                mainAxisSize: .min,
                                children: [
                                  IconTheme(
                                    data: IconThemeData(
                                      size: 22,
                                      color: fgColor,
                                    ),
                                    child: _buildIcon(
                                      type: item,
                                      selected: selected,
                                    ),
                                  ),
                                  if (!hideLabel) ...[
                                    const SizedBox(height: 3),
                                    Text(
                                      item.label,
                                      maxLines: 1,
                                      overflow: .ellipsis,
                                      style: TextStyle(
                                        fontSize: 11,
                                        height: 1.2,
                                        color: fgColor,
                                        fontWeight: selected
                                            ? FontWeight.w600
                                            : FontWeight.w400,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  }),
                )
              else
                const Spacer(),
              Column(
                mainAxisSize: .min,
                spacing: 4,
                children: [
                  msgBadge(_mainController),
                  IconButton(
                    tooltip: '搜索',
                    visualDensity: .compact,
                    icon: Icon(
                      Icons.search_rounded,
                      size: 20,
                      color: _colorScheme.onSurfaceVariant,
                      semanticLabel: '搜索',
                    ),
                    onPressed: () => Get.toNamed('/search'),
                  ),
                  IconButton(
                    tooltip: '切换深浅色主题',
                    visualDensity: .compact,
                    icon: Icon(
                      _colorScheme.isDark
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                      size: 20,
                      color: _colorScheme.onSurfaceVariant,
                    ),
                    onPressed: _toggleDesktopTheme,
                  ),
                  IconButton(
                    tooltip: '设置',
                    visualDensity: .compact,
                    icon: Icon(
                      Icons.settings_outlined,
                      size: 20,
                      color: _colorScheme.onSurfaceVariant,
                    ),
                    onPressed: () =>
                        Get.toNamed('/setting', preventDuplicates: false),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget child;
    if (_mainController.mainTabBarView) {
      child = TabBarView(
        controller: _mainController.controller,
        physics: const NeverScrollableScrollPhysics(),
        scrollDirection: _mainController.useBottomNav ? .horizontal : .vertical,
        children: _mainController.navigationBars.map((i) => i.page).toList(),
      );
    } else {
      child = PageView(
        controller: _mainController.controller,
        physics: const NeverScrollableScrollPhysics(),
        children: _mainController.navigationBars.map((i) => i.page).toList(),
      );
    }

    Widget? sideBar;
    Widget? bottomNav;
    final EdgeInsets padding;
    if (_mainController.useBottomNav) {
      bottomNav = _bottomNav;
      if (bottomNav != null) {
        bottomNav = MediaQuery.removePadding(
          context: context,
          removeTop: true,
          child: bottomNav,
        );
      }
      padding = _padding.copyWith(bottom: 0);
    } else {
      sideBar = DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            right: BorderSide(
              width: 0.5,
              color: _colorScheme.outlineVariant,
            ),
          ),
        ),
        child: _sideBar(),
      );
      padding = .only(top: _padding.top, right: _padding.right);
    }

    child = Material(
      child: MainLayout(
        sideBar: sideBar,
        bottomNav: bottomNav,
        body: Padding(padding: padding, child: child),
      ),
    );

    if (PlatformUtils.isMobile) {
      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarBrightness: _colorScheme.brightness,
          statusBarIconBrightness: _colorScheme.brightness.reverse,
          systemStatusBarContrastEnforced: false,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarIconBrightness: _colorScheme.brightness.reverse,
        ),
        child: child,
      );
    }

    return child;
  }

  Widget _buildIcon({required NavigationBarType type, bool selected = false}) {
    final icon = selected ? type.selectIcon : type.icon;
    return type == .dynamics
        ? Obx(
            () {
              final dynCount = _mainController.dynCount.value;
              return Badge(
                isLabelVisible: dynCount > 0,
                label: _mainController.dynamicBadgeMode == .number
                    ? Text(dynCount.toString())
                    : null,
                padding: const .symmetric(horizontal: 6),
                child: icon,
              );
            },
          )
        : icon;
  }
}
