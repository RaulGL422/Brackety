import 'dart:typed_data';

import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../core/download/file_download.dart';
import '../../core/panel_header.dart';
import '../../l10n/gen/app_localizations.dart';
import 'rulebook_viewer_parts.dart';

const rulebookFileName = 'reglamento.pdf';

/// A rulebook to show: its title, where its PDF comes from and the key its last page is kept by.
typedef RulebookDoc = ({
  String title,
  FutureProvider<List<int>?> pdf,
  String key,
});

typedef PdfView = Widget Function(
  Uint8List pdf,
  PdfViewerController controller,
  PdfViewerParams params,
);

/// The PDF itself, as a provider so tests (no PDFium there) can stand in for it.
final pdfViewProvider = Provider<PdfView>(
  (ref) =>
      (pdf, controller, params) => PdfViewer.data(
        pdf,
        sourceName: rulebookFileName,
        controller: controller,
        params: params,
      ),
);

/// The page each rulebook was left on, on this device (Raul, 2026-12-14).
class RulebookPages {
  const RulebookPages();

  static const _storage = FlutterSecureStorage();

  Future<int?> read(String key) async {
    try {
      return int.tryParse(await _storage.read(key: 'rulebook_page_$key') ?? '');
    } catch (_) {
      return null;
    }
  }

  /// Saved on closing: a storage that fails only loses the page.
  Future<void> write(String key, int page) async {
    try {
      await _storage.write(key: 'rulebook_page_$key', value: '$page');
    } catch (_) {}
  }
}

final rulebookPagesProvider = Provider((ref) => const RulebookPages());

/// Where the desktop mat board shows the rulebook: beside the match (Raul, 2026-12-14).
class RulebookPanelScope extends InheritedWidget {
  const RulebookPanelScope({
    super.key,
    required this.show,
    required super.child,
  });

  final ValueChanged<RulebookDoc> show;

  @override
  bool updateShouldNotify(RulebookPanelScope oldWidget) =>
      show != oldWidget.show;
}

/// In the mat board's panel when there is one; else on a page of its own.
void showRulebook(BuildContext context, RulebookDoc doc) {
  final panel = context.getInheritedWidgetOfExactType<RulebookPanelScope>();
  if (panel != null) return panel.show(doc);
  _pushPage(Navigator.of(context), doc);
}

void _pushPage(NavigatorState navigator, RulebookDoc doc) => navigator.push(
  MaterialPageRoute<void>(builder: (_) => RulebookViewer(doc: doc)),
);

/// The rulebook inside the app, so the mat manager never leaves it: pages, zoom, search, the
/// PDF's contents and its download.
class RulebookViewer extends ConsumerStatefulWidget {
  const RulebookViewer({super.key, required this.doc, this.onClose});

  final RulebookDoc doc;

  /// In the desktop panel: closes it. Null: a page of its own, with its back button.
  final VoidCallback? onClose;

  @override
  ConsumerState<RulebookViewer> createState() => _RulebookViewerState();
}

class _RulebookViewerState extends ConsumerState<RulebookViewer> {
  final _controller = PdfViewerController();
  late final _searcher = PdfTextSearcher(_controller)..addListener(_changed);
  late final _pages = ref.read(rulebookPagesProvider);
  final _query = TextEditingController();
  Widget? _viewer;

  /// The PDF [_viewer] shows: a new one (the club replaced it) builds it again.
  List<int>? _shown;
  var _ready = false;
  var _searching = false;
  int? _page;
  List<PdfOutlineNode> _outline = const [];

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    if (_page case final page?) _pages.write(widget.doc.key, page);
    _searcher.dispose();
    _query.dispose();
    super.dispose();
  }

  Future<void> _onReady(PdfDocument document, PdfViewerController c) async {
    setState(() {
      _ready = true;
      _page = c.pageNumber;
    });
    final outline = await document.loadOutline();
    final saved = await _pages.read(widget.doc.key);
    if (!mounted) return;
    setState(() => _outline = outline);
    if (saved != null && saved > 1) {
      await c.goToPage(pageNumber: saved.clamp(1, c.pageCount));
    }
  }

  void _closeSearch() {
    _searcher.resetTextSearch();
    _query.clear();
    setState(() => _searching = false);
  }

  @override
  Widget build(BuildContext context) {
    final pdf = ref.watch(widget.doc.pdf);
    final tools = _tools();
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Always in the tree: opening the search must not rebuild the PDF below.
        DecoratedBox(
          decoration: BoxDecoration(
            border: tools == null
                ? null
                : Border(bottom: Divider.createBorderSide(context)),
          ),
          child: tools ?? const SizedBox.shrink(),
        ),
        Expanded(child: _body(pdf)),
      ],
    );
    final actions = _actions(pdf.value);
    final close = widget.onClose;
    if (close == null) {
      final colors = BracketyColors.of(context);
      return Scaffold(
        appBar: AppBar(
          backgroundColor: colors.band,
          foregroundColor: colors.onBand,
          title: Text(widget.doc.title),
          actions: actions,
        ),
        body: content,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PanelHeader(
          title: widget.doc.title,
          actions: actions,
          close: IconButton(
            icon: const Icon(Icons.close),
            tooltip: AppLocalizations.of(context).rulebookClose,
            onPressed: close,
          ),
        ),
        Expanded(child: content),
      ],
    );
  }

  Widget _body(AsyncValue<List<int>?> pdf) {
    final l10n = AppLocalizations.of(context);
    return switch (pdf) {
      AsyncData(value: final List<int> bytes) => _document(bytes),
      AsyncLoading() => RulebookLoading(label: l10n.rulebookLoading),
      // Removed by the club meanwhile: not the connection's fault.
      AsyncData() => RulebookMessage(
        icon: Icons.menu_book_outlined,
        title: l10n.rulebookNone,
        action: l10n.rulebookRetry,
        actionIcon: Icons.refresh,
        onAction: () => ref.invalidate(widget.doc.pdf),
      ),
      _ => RulebookMessage(
        icon: Icons.wifi_off,
        title: l10n.rulebookOpenError,
        action: l10n.rulebookRetry,
        actionIcon: Icons.refresh,
        onAction: () => ref.invalidate(widget.doc.pdf),
      ),
    };
  }

  /// Search while searching; else, on wider windows, the page and the zoom.
  Widget? _tools() {
    if (!_ready) return null;
    if (_searching) {
      return RulebookSearchBar(
        query: _query,
        searcher: _searcher,
        onClose: _closeSearch,
      );
    }
    if (WindowSize.of(context) == WindowSize.compact) return null;
    return RulebookToolbar(controller: _controller, page: _page);
  }

  List<Widget> _actions(List<int>? bytes) {
    final l10n = AppLocalizations.of(context);
    return [
      if (_ready && !_searching)
        IconButton(
          icon: const Icon(Icons.search),
          tooltip: l10n.rulebookSearch,
          onPressed: () => setState(() => _searching = true),
        ),
      if (_outline.isNotEmpty)
        RulebookOutlineMenu(outline: _outline, onPick: _controller.goToDest),
      if (bytes != null)
        PopupMenuButton<VoidCallback>(
          tooltip: l10n.rulebookMore,
          icon: const Icon(Icons.more_vert),
          onSelected: (action) => action(),
          itemBuilder: (_) => [
            PopupMenuItem(
              value: () => ref.read(saveFileProvider)(
                rulebookFileName,
                bytes,
                'application/pdf',
              ),
              child: Text(l10n.rulebookDownload),
            ),
            if (widget.onClose case final close?)
              PopupMenuItem(
                value: () {
                  final navigator = Navigator.of(context);
                  close();
                  _pushPage(navigator, widget.doc);
                },
                child: Text(l10n.rulebookFullScreen),
              ),
          ],
        ),
    ];
  }

  Widget _document(List<int> bytes) {
    final l10n = AppLocalizations.of(context);
    if (!identical(bytes, _shown)) {
      _shown = bytes;
      _viewer = null;
    }
    return _viewer ??= ref.read(pdfViewProvider)(
      bytes is Uint8List ? bytes : Uint8List.fromList(bytes),
      _controller,
      PdfViewerParams(
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        onViewerReady: _onReady,
        onPageChanged: (page) => setState(() => _page = page),
        pagePaintCallbacks: [_searcher.pageTextMatchPaintCallback],
        viewerOverlayBuilder: (context, size, _) => [
          PdfViewerScrollThumb(
            controller: _controller,
            thumbBuilder: (context, size, page, _) => RulebookThumb(page: page),
          ),
        ],
        errorBannerBuilder: (context, error, stack, ref) => RulebookMessage(
          icon: Icons.broken_image_outlined,
          title: l10n.rulebookUnreadable,
          hint: l10n.rulebookUnreadableHint,
          action: l10n.rulebookDownload,
          actionIcon: Icons.download,
          onAction: () => this.ref.read(saveFileProvider)(
            rulebookFileName,
            bytes,
            'application/pdf',
          ),
        ),
      ),
    );
  }
}
