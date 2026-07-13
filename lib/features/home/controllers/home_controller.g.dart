// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$homeCategoryHash() => r'09d57ea6bafd472c97192d10dcf61270a6ca7816';

/// See also [HomeCategory].
@ProviderFor(HomeCategory)
final homeCategoryProvider =
    AutoDisposeNotifierProvider<HomeCategory, String>.internal(
      HomeCategory.new,
      name: r'homeCategoryProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$homeCategoryHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$HomeCategory = AutoDisposeNotifier<String>;
String _$homeArticlesHash() => r'1ba97091b1602fbd9979bd65f75870b7b1b96262';

/// See also [HomeArticles].
@ProviderFor(HomeArticles)
final homeArticlesProvider =
    AutoDisposeAsyncNotifierProvider<HomeArticles, List<ArticleModel>>.internal(
      HomeArticles.new,
      name: r'homeArticlesProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$homeArticlesHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$HomeArticles = AutoDisposeAsyncNotifier<List<ArticleModel>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
