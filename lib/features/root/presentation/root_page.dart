import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../core/router/app_router.dart';
import '../../../generated/locale_keys.g.dart';

@RoutePage()
class RootPage extends StatelessWidget {
  const RootPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AutoTabsRouter(
      routes: const [
        HomeRoute(),
        SpacesRoute(),
        RecipesRoute(),
        ProfileRoute(),
      ],
      builder: (context, child) {
        final tabsRouter = AutoTabsRouter.of(context, watch: true);
        return Scaffold(
          body: child,
          bottomNavigationBar: NavigationBar(
            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            selectedIndex: tabsRouter.activeIndex,
            onDestinationSelected: tabsRouter.setActiveIndex,
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home),
                label: LocaleKeys.nav_home.tr(),
              ),
              NavigationDestination(
                icon: const Icon(Icons.kitchen_outlined),
                selectedIcon: const Icon(Icons.kitchen),
                label: LocaleKeys.nav_storage.tr(),
              ),
              NavigationDestination(
                icon: const Icon(Icons.restaurant_menu),
                label: LocaleKeys.nav_recipes.tr(),
              ),
              NavigationDestination(
                icon: const Icon(Icons.person_outline),
                selectedIcon: const Icon(Icons.person),
                label: LocaleKeys.nav_profile.tr(),
              ),
            ],
          ),
        );
      },
    );
  }
}
