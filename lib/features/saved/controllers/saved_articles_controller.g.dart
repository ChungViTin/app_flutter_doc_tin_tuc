// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'saved_articles_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$isArticleSavedHash() => r'85365f77607be121f408add003c741724b33e3f0';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// See also [isArticleSaved].
@ProviderFor(isArticleSaved)
const isArticleSavedProvider = IsArticleSavedFamily();

/// See also [isArticleSaved].
class IsArticleSavedFamily extends Family<AsyncValue<bool>> {
  /// See also [isArticleSaved].
  const IsArticleSavedFamily();

  /// See also [isArticleSaved].
  IsArticleSavedProvider call(String articleId) {
    return IsArticleSavedProvider(articleId);
  }

  @override
  IsArticleSavedProvider getProviderOverride(
    covariant IsArticleSavedProvider provider,
  ) {
    return call(provider.articleId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'isArticleSavedProvider';
}

/// See also [isArticleSaved].
class IsArticleSavedProvider extends AutoDisposeFutureProvider<bool> {
  /// See also [isArticleSaved].
  IsArticleSavedProvider(String articleId)
    : this._internal(
        (ref) => isArticleSaved(ref as IsArticleSavedRef, articleId),
        from: isArticleSavedProvider,
        name: r'isArticleSavedProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$isArticleSavedHash,
        dependencies: IsArticleSavedFamily._dependencies,
        allTransitiveDependencies:
            IsArticleSavedFamily._allTransitiveDependencies,
        articleId: articleId,
      );

  IsArticleSavedProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.articleId,
  }) : super.internal();

  final String articleId;

  @override
  Override overrideWith(
    FutureOr<bool> Function(IsArticleSavedRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: IsArticleSavedProvider._internal(
        (ref) => create(ref as IsArticleSavedRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        articleId: articleId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<bool> createElement() {
    return _IsArticleSavedProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is IsArticleSavedProvider && other.articleId == articleId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, articleId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin IsArticleSavedRef on AutoDisposeFutureProviderRef<bool> {
  /// The parameter `articleId` of this provider.
  String get articleId;
}

class _IsArticleSavedProviderElement
    extends AutoDisposeFutureProviderElement<bool>
    with IsArticleSavedRef {
  _IsArticleSavedProviderElement(super.provider);

  @override
  String get articleId => (origin as IsArticleSavedProvider).articleId;
}

String _$savedArticlesHash() => r'a46d35e23af09e1a4cee6b658a99bc64c3a8204c';

/// See also [SavedArticles].
@ProviderFor(SavedArticles)
final savedArticlesProvider =
    AutoDisposeAsyncNotifierProvider<
      SavedArticles,
      List<Map<String, dynamic>>
    >.internal(
      SavedArticles.new,
      name: r'savedArticlesProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$savedArticlesHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$SavedArticles = AutoDisposeAsyncNotifier<List<Map<String, dynamic>>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
