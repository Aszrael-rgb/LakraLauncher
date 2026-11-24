import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../providers/launcher_settings_provider.dart';
import '../services/catalog_source.dart';
import '../services/gamepad_input.dart';
import '../theme/lakra_colors.dart';
import '../theme/motion.dart';
import 'gamepad_keyboard.dart';
import 'paper_kit.dart';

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
  bool _useFeed = false;
  bool _useGog = false;
  bool _useSteamRip = false;
  bool _useSteamUnlocked = false;
  int _selected = 0;
  int _columns = 1;
  List<CatalogItem> _visible = const [];
  late Future<List<CatalogItem>> _future;

  CatalogSource get _source => _useFeed && _feed != null
      ? _feed!
      : _useGog
      ? _gog
      : _useSteamRip
      ? _steamRip
      : _useSteamUnlocked
      ? _steamUnlocked
      : _steam;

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

  Future<void> _editFeed() async {
    final controller = TextEditingController(text: _feedUrl);
    final url = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('URL del feed JSON'),
        content: SizedBox(
          width: 420,
          child: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'https://ejemplo.com/catalogo.json',
              helperText: 'Solo HTTPS. Formato: [{title, url, coverUrl?}]',
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Usar'),
          ),
        ],
      ),
    );
    controller.dispose();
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
      _useFeed = true;
      _useGog = false;
      _useSteamRip = false;
      _useSteamUnlocked = false;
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
            const _Awning(),
            _header(accent),
            Expanded(child: _results(accent)),
          ],
        ),
      ],
    );
  }

  Widget _header(Color accent) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 12, 26, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (widget.onBack != null) ...[
                StickerButton(
                  tooltip: 'Volver',
                  icon: Icons.arrow_back_rounded,
                  onPressed: widget.onBack,
                  fill: Colors.white,
                  angle: -0.08,
                ),
                const SizedBox(width: 14),
              ],
              Flexible(
                child: Transform.rotate(
                  angle: -0.015,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
                    decoration: BoxDecoration(
                      color: LakraColors.ink,
                      border: Border.all(color: LakraColors.yellow, width: 3),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x99000000),
                          offset: Offset(-2, 4),
                          blurRadius: 3,
                        ),
                        BoxShadow(
                          color: Color(0x73000000),
                          offset: Offset(-8, 16),
                          blurRadius: 22,
                        ),
                      ],
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: const StencilText(
                        'La tienda de la esquina',
                        size: 34,
                        color: Colors.white,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const MarkerText(
            'Catálogo público · solo fichas y portadas',
            size: 17,
            color: Color(0xFFF1E9C9),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StickerButton(
                tooltip: 'Catálogo de Steam',
                label: 'STEAM',
                fill:
                    !_useFeed &&
                        !_useGog &&
                        !_useSteamRip &&
                        !_useSteamUnlocked
                    ? LakraColors.yellow
                    : Colors.white,
                angle: -0.03,
                onPressed: () {
                  setState(() {
                    _useFeed = false;
                    _useGog = false;
                    _useSteamRip = false;
                    _useSteamUnlocked = false;
                  });
                  _reload();
                },
              ),
              StickerButton(
                tooltip: 'Catálogo local de GOG',
                label: 'GOG',
                fill: _useGog ? LakraColors.yellow : Colors.white,
                angle: 0.01,
                onPressed: () {
                  setState(() {
                    _useFeed = false;
                    _useGog = true;
                    _useSteamRip = false;
                    _useSteamUnlocked = false;
                  });
                  _reload();
                },
              ),
              StickerButton(
                tooltip: 'Catálogo de SteamRip',
                label: 'STEAMRIP',
                fill: _useSteamRip ? LakraColors.yellow : Colors.white,
                angle: -0.02,
                onPressed: () {
                  setState(() {
                    _useFeed = false;
                    _useGog = false;
                    _useSteamRip = true;
                    _useSteamUnlocked = false;
                  });
                  _reload();
                },
              ),
              StickerButton(
                tooltip: 'Catálogo de SteamUnlocked',
                label: 'STEAMUNLOCKED',
                fill: _useSteamUnlocked ? LakraColors.yellow : Colors.white,
                angle: 0.02,
                onPressed: () {
                  setState(() {
                    _useFeed = false;
                    _useGog = false;
                    _useSteamRip = false;
                    _useSteamUnlocked = true;
                  });
                  _reload();
                },
              ),
              StickerButton(
                tooltip: 'Feed JSON de otra tienda',
                label: _feedUrl.isEmpty ? 'FEED JSON…' : 'FEED JSON',
                fill: _useFeed ? LakraColors.yellow : Colors.white,
                angle: 0.03,
                onPressed: () => unawaited(_editFeed()),
              ),
              Container(
                width: 320,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: LakraColors.ink, width: 2),
                  boxShadow: const [
                    BoxShadow(color: LakraColors.ink, offset: Offset(3, 3)),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  focusNode: _searchFocus,
                  onChanged: _onSearchChanged,
                  cursorColor: LakraColors.red,
                  style: const TextStyle(
                    fontFamily: LakraFonts.marker,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: LakraColors.ink,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    contentPadding: const EdgeInsets.symmetric(vertical: 11),
                    hintText: 'Buscar en ${_source.name}…',
                    hintStyle: const TextStyle(
                      fontFamily: LakraFonts.marker,
                      fontSize: 18,
                      color: LakraColors.subtle,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: LakraColors.ink,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _results(Color accent) {
    return FutureBuilder<List<CatalogItem>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(
            child: Sticker(
              fill: LakraColors.yellow,
              angle: -0.04,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: LakraColors.ink,
                    ),
                  ),
                  SizedBox(width: 10),
                  StencilText('ABRIENDO LA TIENDA…', size: 18),
                ],
              ),
            ),
          );
        }
        if (snapshot.hasError) {
          return _message(
            Icons.cloud_off_rounded,
            'No se pudo cargar el catálogo',
            '${snapshot.error}',
            onRetry: _reload,
          );
        }
        final items = snapshot.data ?? const [];
        _visible = items;
        if (items.isEmpty) {
          return _message(
            Icons.search_off_rounded,
            'Sin resultados',
            'Prueba con otro nombre.',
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
    final selected = index == _selected;
    final tilt = Jitter('store:${item.id}').range(-0.03, 0.03);
    return KeyedSubtree(
      key: _cardKeys.putIfAbsent(item.id, GlobalKey.new),
      child: LiftOnHover(
        lift: 8,
        builder: (context, hovered, _) {
          final lit = hovered || selected;
          return GestureDetector(
            onTap: () => unawaited(_open(item)),
            behavior: HitTestBehavior.opaque,
            child: AnimatedContainer(
              duration: Motion.medium,
              curve: Curves.easeOutBack,
              transformAlignment: Alignment.center,
              transform: Matrix4.rotationZ(lit ? 0 : tilt),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        boxShadow: lit ? liftedShadow : paperShadow,
                      ),
                      child: ClipRect(
                        child: CustomPaint(
                          painter: PaperPainter(
                            seed: 'tag:${item.id}',
                            color: Colors.white,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: LakraColors.ink,
                                        width: 1.4,
                                      ),
                                      color: LakraColors.paperShade,
                                    ),
                                    child: SizedBox.expand(
                                      child: item.coverUrl == null
                                          ? const Icon(
                                              Icons.sports_esports_outlined,
                                              size: 36,
                                            )
                                          : Image.network(
                                              item.coverUrl.toString(),
                                              fit: BoxFit.cover,
                                              cacheWidth: 460,
                                              errorBuilder: (_, _, _) =>
                                                  const Icon(
                                                    Icons.broken_image_outlined,
                                                  ),
                                            ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                MarkerText(item.title, size: 16, maxLines: 1),
                                if (item.subtitle != null) ...[
                                  const SizedBox(height: 3),
                                  LabelStrip(
                                    item.subtitle!.toUpperCase(),
                                    color: LakraColors.red,
                                    size: LakraText.micro,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: -10,
                    left: 22,
                    child: IgnorePointer(child: Tape(angle: tilt * 4)),
                  ),
                  if (selected)
                    Positioned.fill(
                      left: -9,
                      top: -9,
                      right: -9,
                      bottom: -9,
                      child: IgnorePointer(
                        child: DrawnMarker(
                          color: accent == Colors.white
                              ? LakraColors.red
                              : accent,
                          seed: 'store-sel:${item.id}',
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _message(
    IconData icon,
    String title,
    String detail, {
    VoidCallback? onRetry,
  }) {
    return SingleChildScrollView(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: PaperSheet(
            seed: 'store-msg',
            angle: -0.02,
            padding: const EdgeInsets.fromLTRB(26, 22, 26, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 36, color: LakraColors.red),
                const SizedBox(height: 8),
                StencilText(title, size: 24, align: TextAlign.center),
                const SizedBox(height: 6),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: MarkerText(detail, size: 15, align: TextAlign.center),
                ),
                if (onRetry != null) ...[
                  const SizedBox(height: 12),
                  StickerButton(
                    tooltip: 'Reintentar',
                    label: 'REINTENTAR',
                    onPressed: onRetry,
                    fill: LakraColors.yellow,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Toldo a rayas rojas y blancas con el borde festoneado.
class _Awning extends StatelessWidget {
  const _Awning();

  @override
  Widget build(BuildContext context) => const SizedBox(
    height: 40,
    width: double.infinity,
    child: CustomPaint(painter: _AwningPainter()),
  );
}

class _AwningPainter extends CustomPainter {
  const _AwningPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const stripe = 38.0;
    final count = (size.width / stripe).ceil() + 1;
    final body = size.height - 14;
    for (var i = 0; i < count; i++) {
      final x = i * stripe;
      final color = i.isEven ? LakraColors.red : Colors.white;
      canvas.drawRect(
        Rect.fromLTWH(x, 0, stripe, body),
        Paint()..color = color,
      );
      // Festón semicircular al final de cada franja.
      canvas.drawArc(
        Rect.fromLTWH(x, body - stripe / 2, stripe, stripe),
        0,
        3.14159,
        true,
        Paint()..color = color,
      );
      canvas.drawArc(
        Rect.fromLTWH(x, body - stripe / 2, stripe, stripe),
        0,
        3.14159,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = LakraColors.ink,
      );
    }
    canvas.drawLine(
      Offset(0, 0),
      Offset(size.width, 0),
      Paint()
        ..strokeWidth = 3
        ..color = LakraColors.ink,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
