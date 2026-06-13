import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../features/auth/presentation/landing_screen.dart';
import '../../features/root/presentation/root_page.dart';
import '../../features/home/presentation/expiring_products_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/inventory/presentation/spaces_screen.dart';
import '../../features/inventory/presentation/space_detail_screen.dart';
import '../../features/inventory/presentation/storage_detail_screen.dart';
import '../../features/inventory/presentation/add_product_screen.dart';
import '../../features/inventory/presentation/product_detail_screen.dart';
import '../../features/recipes/presentation/recipes_screen.dart';
import '../../features/recipes/presentation/recipe_swipe_screen.dart';
import '../../features/recipes/presentation/recipe_detail_screen.dart';
import '../../features/recipes/presentation/saved_recipes_screen.dart';
import '../../features/recipes/presentation/ai_recipes_screen.dart';
import '../../features/recipes/presentation/add_recipe_screen.dart';
import '../../features/recipes/data/recipes_data.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/profile/presentation/settings_screen.dart';
import '../../features/shopping_list/presentation/shopping_list_detail_screen.dart';
import '../../features/barcode/presentation/barcode_product_detail_screen.dart';
import '../../features/barcode/data/barcode_product.dart';
import '../../features/barcode/presentation/nutriscore_info_screen.dart';
import '../../features/scan/domain/recognized_product.dart';
import '../../features/scan/presentation/scan_review_screen.dart';

part 'app_router.gr.dart';

@AutoRouterConfig()
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: LandingRoute.page, initial: true),
    AutoRoute(
      page: RootRoute.page,
      children: [
        AutoRoute(page: HomeRoute.page, initial: true),
        AutoRoute(page: SpacesRoute.page),
        AutoRoute(page: RecipesRoute.page),
        AutoRoute(page: ProfileRoute.page),
      ],
    ),
    AutoRoute(page: SpaceDetailRoute.page),
    AutoRoute(page: StorageDetailRoute.page),
    AutoRoute(page: AddProductRoute.page),
    AutoRoute(page: ProductDetailRoute.page),
    AutoRoute(page: RecipeDetailRoute.page),
    AutoRoute(page: RecipeSwipeRoute.page),
    AutoRoute(page: SavedRecipesRoute.page),
    AutoRoute(page: AiRecipesRoute.page),
    AutoRoute(page: AddRecipeRoute.page),
    AutoRoute(page: SettingsRoute.page),
    AutoRoute(page: ShoppingListDetailRoute.page),
    AutoRoute(page: ExpiringProductsRoute.page),
    AutoRoute(page: BarcodeProductDetailRoute.page),
    AutoRoute(page: NutriScoreInfoRoute.page),
    AutoRoute(page: ScanReviewRoute.page),
  ];
}
