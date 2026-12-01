import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:lakra_launcher/features/settings/providers/launcher_settings_provider.dart';
import 'package:lakra_launcher/features/store/catalog_choice.dart';
import 'package:lakra_launcher/features/store/data/catalog_source.dart';
import 'package:lakra_launcher/features/store/data/catalog_source_ids.dart';
import 'package:lakra_launcher/features/store/data/json_feed_catalog_source.dart';
import 'package:lakra_launcher/features/store/data/local_catalog_source.dart';
import 'package:lakra_launcher/features/store/data/steam_store_catalog_source.dart';
import 'package:lakra_launcher/features/store/widgets/catalog_card.dart';
import 'package:lakra_launcher/features/store/widgets/feed_url_dialog.dart';
import 'package:lakra_launcher/features/store/widgets/store_awning.dart';
import 'package:lakra_launcher/features/store/widgets/store_header.dart';
import 'package:lakra_launcher/features/store/widgets/store_notices.dart';
import 'package:lakra_launcher/features/store/widgets/store_search_field.dart';
import 'package:lakra_launcher/shared/animations/paste_in.dart';
import 'package:lakra_launcher/shared/input/gamepad_input.dart';
import 'package:lakra_launcher/shared/widgets/gamepad_keyboard.dart';
import 'package:lakra_launcher/theme/motion.dart';

/// "La tienda de la esquina": catálogo público con metadatos de juegos.
///
/// El origen es intercambiable ([CatalogSource]); solo se muestran título,
/// portada y un enlace a la ficha oficial.
class CornerStoreScreen extends ConsumerStatefulWidget {
  const CornerStoreScreen({
    super.key,
    this.onBack,
    this.steamSource,
    this.gogSource,
    this.steamRipSource,
    this.steamUnlockedSource,
  });

  final VoidCallback? onBack;

  /// Permite inyectar el origen de Steam (pruebas).
  final CatalogSource? steamSource;

  /// Permite inyectar el catálogo local de GOG (pruebas).
  final CatalogSource? gogSource;
  final CatalogSource? steamRipSource;
  final CatalogSource? steamUnlockedSource;

  @override
  ConsumerState<CornerStoreScreen> createState() => _CornerStoreScreenState();
}

class _CornerStoreScreenState extends ConsumerState<CornerStoreScreen> {
  late final CatalogSource _steam =
      widget.steamSource ?? SteamStoreCatalogSource();
  late final CatalogSource _gog =
      widget.gogSource ??
      LocalCatalogSource(sourceId: gogCatalogSourceId, label: 'GOG');
  late final CatalogSource _steamRip =
      widget.steamRipSource ??
      LocalCatalogSource(sourceId: steamRipCatalogSourceId, label: 'SteamRip');
  late final CatalogSource _steamUnlocked =
      widget.steamUnlockedSource ??
      LocalCatalogSource(
        sourceId: steamUnlockedCatalogSourceId,
        label: 'SteamUnlocked',
      );
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  final _cardKeys = <String, GlobalKey>{};
  Timer? _debounce;
  CatalogSource? _feed;
  String _feedUrl = '';
  CatalogChoice _choice = CatalogChoice.steam;
  int _selected = 0;
  int _columns = 1;
  List<CatalogItem> _visible = const [];
  late Future<List<CatalogItem>> _future;

  CatalogSource get _source => switch (_choice) {
    CatalogChoice.steam => _steam,
    CatalogChoice.gog => _gog,
    CatalogChoice.steamRip => _steamRip,
    CatalogChoice.steamUnlocked => _steamUnlocked,
    CatalogChoice.feed => _feed ?? _steam,
  };

  @override
  void initState() {
    super.initState();
    GamepadInput.register(this, _handleGamepad);
    _future = _load();
  }

  Future<List<CatalogItem>> _load() async {
    final items = await _source.fetch(query: _searchController.text);
    if (mounted) setState(() => _selected = 0);
    return items;
  }

  void _reload() => setState(() => _future = _load());

  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), _reload);
  }

  bool _handleGamepad(GamepadAction action) {
    switch (action) {
      case GamepadAction.up:
      case GamepadAction.down:
      case GamepadAction.left:
      case GamepadAction.right:
        if (_visible.isEmpty) return true;
        final offset = switch (action) {
          GamepadAction.up => -_columns,
          GamepadAction.down => _columns,
          GamepadAction.left => -1,
          _ => 1,
        };
        final next = (_selected + offset).clamp(0, _visible.length - 1);
        if (next != _selected) {
          setState(() => _selected = next);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final context = _cardKeys[_visible[next].id]?.currentContext;
            if (context != null) {
              unawaited(
                Scrollable.ensureVisible(context, duration: Motion.fast),
              );
            }
          });
        }
        return true;
      case GamepadAction.accept:
        if (_visible.isNotEmpty) unawaited(_open(_visible[_selected]));
        return true;
      case GamepadAction.back:
        widget.onBack?.call();
        return true;
      case GamepadAction.keyboard:
        unawaited(
          showGamepadKeyboard(
            context,
            controller: _searchController,
            accent:
                ref.read(launcherSettingsProvider).valueOrNull?.accentColor ??
                Theme.of(context).colorScheme.primary,
            onChanged: _onSearchChanged,
          ),
        );
        return true;
      default:
        return false;
    }
  }

  Future<void> _open(CatalogItem item) async {
    final opened = await launchUrl(
      item.url,
      mode: LaunchMode.externalApplication,
    );
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo abrir la ficha.')),
      );
    }
  }

  void _selectCatalog(CatalogChoice choice) {
    if (choice == CatalogChoice.feed) {
      unawaited(_editFeed());
      return;
    }
    setState(() => _choice = choice);
    _reload();
  }

  Future<void> _editFeed() async {
    final url = await showFeedUrlDialog(context, _feedUrl);
    if (url == null || url.trim().isEmpty) return;
    final uri = Uri.tryParse(url.trim());
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Introduce una URL HTTPS válida.')),
        );
      }
      return;
    }
    _feed?.close();
    setState(() {
      _feedUrl = url.trim();
      _feed = JsonFeedCatalogSource(feedUrl: uri);
      _choice = CatalogChoice.feed;
    });
    _reload();
  }

  @override
  void dispose() {
    GamepadInput.unregister(this);
    _debounce?.cancel();
    _searchController.dispose();
    _searchFocus.dispose();
    if (widget.steamSource == null) _steam.close();
    if (widget.gogSource == null) _gog.close();
    if (widget.steamRipSource == null) _steamRip.close();
    if (widget.steamUnlockedSource == null) _steamUnlocked.close();
    _feed?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(launcherSettingsProvider).valueOrNull;
    final accent =
        settings?.accentColor ?? Theme.of(context).colorScheme.primary;

    return Stack(
      fit: StackFit.expand,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const StoreAwning(),
            StoreHeader(
              selected: _choice,
              hasFeed: _feedUrl.isNotEmpty,
              onSelect: _selectCatalog,
              onBack: widget.onBack,
              searchField: StoreSearchField(
                controller: _searchController,
                focusNode: _searchFocus,
                sourceName: _source.name,
                onChanged: _onSearchChanged,
              ),
            ),
            Expanded(child: _results(accent)),
          ],
        ),
      ],
    );
  }

  Widget _results(Color accent) {
    return FutureBuilder<List<CatalogItem>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const StoreLoading();
        }
        if (snapshot.hasError) {
          return StoreMessage(
            icon: Icons.cloud_off_rounded,
            title: 'No se pudo cargar el catálogo',
            detail: '${snapshot.error}',
            onRetry: _reload,
          );
        }
        final items = snapshot.data ?? const [];
        _visible = items;
        if (items.isEmpty) {
          return const StoreMessage(
            icon: Icons.search_off_rounded,
            title: 'Sin resultados',
            detail: 'Prueba con otro nombre.',
          );
        }
        return LayoutBuilder(
          builder: (context, constraints) {
            _columns = (constraints.maxWidth / 250).floor().clamp(1, 6);
            return GridView.builder(
              padding: const EdgeInsets.fromLTRB(28, 10, 28, 28),
              itemCount: items.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: _columns,
                mainAxisExtent: 224,
                crossAxisSpacing: 22,
                mainAxisSpacing: 22,
              ),
              itemBuilder: (context, index) => PasteIn(
                index: index % _columns + index ~/ _columns,
                child: _card(items[index], index, accent),
              ),
            );
          },
        );
      },
    );
  }

  Widget _card(CatalogItem item, int index, Color accent) {
    return KeyedSubtree(
      key: _cardKeys.putIfAbsent(item.id, GlobalKey.new),
      child: CatalogCard(
        item: item,
        selected: index == _selected,
        accent: accent,
        onTap: () => unawaited(_open(item)),
      ),
    );
  }
}
