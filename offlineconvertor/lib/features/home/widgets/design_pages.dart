import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dart_pdf_editor/dart_pdf_editor.dart';
import 'package:pdf/pdf.dart' as pp;
import 'package:pdf/widgets.dart' as pw;

import '../../../core/extensions/context_extensions.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/conversion_history_entry.dart';
import '../../../models/media_type.dart';
import '../../../providers/conversion_flow_provider.dart';
import '../../../services/file_system_service.dart';
import '../../../widgets/status_badge.dart';

/// Searchable local history of finished conversion jobs.
class HistoryWorkspace extends StatefulWidget {
  const HistoryWorkspace({super.key});

  @override
  State<HistoryWorkspace> createState() => _HistoryWorkspaceState();
}

class _HistoryWorkspaceState extends State<HistoryWorkspace> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final flow = context.watch<ConversionFlowProvider>();
    final List<ConversionHistoryEntry> jobs = flow.history.where((
      ConversionHistoryEntry job,
    ) {
      return job.fileName.toLowerCase().contains(_query.toLowerCase()) ||
          job.outputFileName.toLowerCase().contains(_query.toLowerCase()) ||
          job.outputFormat.toLowerCase().contains(_query.toLowerCase());
    }).toList();
    final palette = context.palette;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: palette.surfaceSunken,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Row(
            children: <Widget>[
              Icon(Icons.circle, size: 7, color: palette.accent),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'LOCAL ENGINE LEDGER',
                  style: context.text.labelSmall?.copyWith(
                    color: palette.accent,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
              Text(
                '${flow.history.length} SAVED JOBS',
                style: context.text.labelSmall?.copyWith(
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          onChanged: (String value) => setState(() => _query = value),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'Search conversions by file name or format...',
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'CONVERSION HISTORY',
          style: context.text.labelSmall?.copyWith(
            fontFamily: 'serif',
            letterSpacing: 0.7,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (jobs.isEmpty)
          Container(
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              color: palette.surface,
              border: Border.all(color: palette.border),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Column(
              children: <Widget>[
                Icon(
                  Icons.history_rounded,
                  size: 32,
                  color: palette.textTertiary,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  _query.isEmpty
                      ? 'No conversion history yet'
                      : 'No matching conversions',
                  style: context.text.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Your completed and failed conversions will appear here.',
                  textAlign: TextAlign.center,
                  style: context.text.bodySmall,
                ),
              ],
            ),
          )
        else
          for (final ConversionHistoryEntry job in jobs) ...<Widget>[
            Container(
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: palette.surface,
                border: Border.all(color: palette.border),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.description_outlined,
                        size: 19,
                        color: palette.accent,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          job.fileName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleSmall,
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward,
                        size: 15,
                        color: palette.textTertiary,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        job.outputFormat,
                        style: context.text.labelSmall?.copyWith(
                          fontFamily: 'monospace',
                          color: palette.accent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: <Widget>[
                      Text(
                        Formatters.fileSize(job.inputSizeBytes),
                        style: context.text.labelSmall?.copyWith(
                          fontFamily: 'monospace',
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        Formatters.smartDate(job.completedAt),
                        style: context.text.labelSmall?.copyWith(
                          fontFamily: 'monospace',
                        ),
                      ),
                      const Spacer(),
                      StatusBadge(status: job.status, compact: true),
                    ],
                  ),
                ],
              ),
            ),
          ],
        Container(
          margin: const EdgeInsets.only(top: AppSpacing.lg),
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: palette.surfaceSunken,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(Icons.shield_outlined, size: 18, color: palette.accent),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Your conversion history is stored on this device.',
                  style: context.text.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// On-device PDF editor with annotations and page management.
class PdfToolsWorkspace extends StatefulWidget {
  const PdfToolsWorkspace({super.key});

  @override
  State<PdfToolsWorkspace> createState() => _PdfToolsWorkspaceState();
}

class _PdfToolsWorkspaceState extends State<PdfToolsWorkspace> {
  String? _documentName;
  PdfEditingController? _editor;
  bool _opening = false;

  @override
  void dispose() {
    _editor?.dispose();
    super.dispose();
  }

  Future<void> _openPdf() async {
    if (_opening) return;
    setState(() => _opening = true);
    try {
      final List<String> selected = await context
          .read<FileSystemService>()
          .pickFilesFor(MediaType.document);
      final String? path = selected
          .where((String file) => file.toLowerCase().endsWith('.pdf'))
          .firstOrNull;
      if (path == null) return;
      final Uint8List bytes = await File(path).readAsBytes();
      if (!mounted) return;
      final PdfEditingController editor = PdfEditingController(bytes);
      final PdfEditingController? previous = _editor;
      setState(() {
        _editor = editor;
        _documentName = path.split(RegExp(r'[/\\]')).last;
      });
      previous?.dispose();
    } catch (error) {
      if (mounted) {
        context.showToast(
          'Could not open this PDF: $error',
          icon: Icons.error_outline,
          accent: context.palette.error,
        );
      }
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  Future<void> _savePdf(Uint8List bytes, {String? name}) async {
    final String base = (_documentName ?? 'document.pdf').replaceFirst(
      RegExp(r'\.pdf$', caseSensitive: false),
      '',
    );
    final SaveOutcome outcome = await context
        .read<FileSystemService>()
        .saveBytesToUserLocation(
          bytes: bytes,
          suggestedName: name ?? '${base}_edited.pdf',
        );
    if (!mounted || outcome == SaveOutcome.cancelled) return;
    context.showToast(
      outcome == SaveOutcome.saved ? 'PDF saved' : 'Could not save PDF',
      icon: outcome == SaveOutcome.saved
          ? Icons.check_circle_outline
          : Icons.error_outline,
      accent: outcome == SaveOutcome.saved
          ? context.palette.success
          : context.palette.error,
    );
  }

  Future<List<PdfInsertFile>> _pickPdfsToMerge() async {
    final List<String> selected = await context
        .read<FileSystemService>()
        .pickFilesFor(MediaType.document);
    final List<PdfInsertFile> files = <PdfInsertFile>[];
    for (final String path in selected) {
      if (!path.toLowerCase().endsWith('.pdf')) continue;
      files.add(
        PdfInsertFile(
          path.split(RegExp(r'[/\\]')).last,
          await File(path).readAsBytes(),
        ),
      );
    }
    return files;
  }

  Future<void> _saveSplitPdfs(List<Uint8List> documents) async {
    final String base = (_documentName ?? 'document.pdf').replaceFirst(
      RegExp(r'\.pdf$', caseSensitive: false),
      '',
    );
    for (int i = 0; i < documents.length; i++) {
      await _savePdf(documents[i], name: '${base}_part_${i + 1}.pdf');
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: <Widget>[
        if (_editor == null) ...<Widget>[
          Text('PDF tools', style: context.text.headlineSmall),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Open a PDF to read, annotate, sign, or organize its pages.',
            style: context.text.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.md),
        ] else ...<Widget>[
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: palette.surface,
              border: Border.all(color: palette.border),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(Icons.picture_as_pdf_outlined, color: palette.accent),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text('Open document', style: context.text.labelSmall),
                          Text(
                            _documentName ?? 'PDF document',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.titleSmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: <Widget>[
                    OutlinedButton.icon(
                      onPressed: _opening ? null : _openPdf,
                      icon: const Icon(Icons.folder_open_outlined, size: 18),
                      label: const Text('Open another'),
                    ),
                    FilledButton.icon(
                      onPressed: () => unawaited(_savePdf(_editor!.bytes)),
                      icon: const Icon(Icons.save_alt, size: 18),
                      label: const Text('Save a copy'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (_editor == null)
          Container(
            height: 420,
            alignment: Alignment.center,
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              color: palette.surface,
              border: Border.all(color: palette.border),
              borderRadius: BorderRadius.circular(AppRadius.xs),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  Icons.picture_as_pdf_outlined,
                  size: 48,
                  color: palette.accent,
                ),
                const SizedBox(height: AppSpacing.md),
                Text('Open a PDF to begin', style: context.text.headlineMedium),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Open a PDF to add text, highlight passages, leave notes, or sign.',
                  textAlign: TextAlign.center,
                  style: context.text.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.lg),
                OutlinedButton.icon(
                  onPressed: _opening ? null : _openPdf,
                  icon: const Icon(Icons.folder_open_outlined),
                  label: Text(_opening ? 'Opening…' : 'Choose PDF'),
                ),
              ],
            ),
          )
        else
          SizedBox(
            height: (MediaQuery.sizeOf(context).height * 0.68)
                .clamp(440.0, 720.0)
                .toDouble(),
            child: PdfEditorView(
              key: ValueKey<String>(_documentName ?? 'pdf-editor'),
              controller: _editor!,
              onSave: (Uint8List bytes) => unawaited(_savePdf(bytes)),
              onSaveAs: (Uint8List bytes) => unawaited(_savePdf(bytes)),
              onPickPdfFilesToInsert: _pickPdfsToMerge,
              onExportPages: (Uint8List bytes) =>
                  unawaited(_savePdf(bytes, name: 'selected_pages.pdf')),
              onSplitPages: (List<Uint8List> docs) =>
                  unawaited(_saveSplitPdfs(docs)),
              showSaveButton: false,
              features: const PdfEditorFeatures(
                tools: <PdfEditTool>{
                  PdfEditTool.select,
                  PdfEditTool.freeText,
                  PdfEditTool.highlight,
                  PdfEditTool.note,
                  PdfEditTool.signature,
                },
                pageEditing: false,
                annotationSidebar: false,
                annotationLibrary: false,
                propertiesPanel: false,
                // Keep annotation styling available on phones so text and its
                // fill/background can be changed from the editor toolbar.
                styleControls: true,
                colorControls: true,
                thumbnails: false,
                bookmarks: false,
                viewOptions: false,
                reflowView: false,
                colorProcessing: false,
                flatten: false,
              ),
              initialFit: PdfViewerFit.width,
            ),
          ),
      ],
    );
  }
}

/// Markdown editor with an offline PDF export path.
class MarkdownWorkspace extends StatefulWidget {
  const MarkdownWorkspace({super.key});

  @override
  State<MarkdownWorkspace> createState() => _MarkdownWorkspaceState();
}

class _MarkdownWorkspaceState extends State<MarkdownWorkspace> {
  final TextEditingController _controller = TextEditingController(
    text: '# Untitled document\n\nWrite your Markdown here.',
  );
  bool _preview = true;
  bool _exporting = false;

  Future<void> _exportPdf() async {
    if (_controller.text.trim().isEmpty || _exporting) return;
    final FileSystemService fileSystem = context.read<FileSystemService>();
    setState(() => _exporting = true);
    try {
      final pw.Document document = pw.Document();
      document.addPage(
        pw.MultiPage(
          pageFormat: pp.PdfPageFormat.a4,
          margin: const pw.EdgeInsets.fromLTRB(48, 52, 48, 52),
          build: (_) => _markdownPdfBlocks(_controller.text),
        ),
      );
      final Uint8List bytes = await document.save();
      final SaveOutcome outcome = await fileSystem.saveBytesToUserLocation(
        bytes: bytes,
        suggestedName: 'Markdown.pdf',
      );
      if (!mounted) return;
      if (outcome == SaveOutcome.saved) {
        context.showToast(
          'PDF saved.',
          icon: Icons.check_circle_outline,
          accent: context.palette.accent,
        );
      } else if (outcome == SaveOutcome.cancelled) {
        return;
      } else {
        context.showToast(
          'Could not save the PDF.',
          icon: Icons.error_outline,
          accent: context.palette.warning,
        );
      }
    } catch (error) {
      if (mounted) {
        context.showToast(
          'Could not export Markdown: $error',
          icon: Icons.error_outline,
          accent: context.palette.error,
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        final int pages = (_controller.text.length / 2200)
            .ceil()
            .clamp(1, 99)
            .toInt();
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: palette.surfaceSunken,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Row(
                children: <Widget>[
                  Icon(Icons.article_outlined, color: palette.accent),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'UNTITLED.md',
                          style: context.text.labelLarge?.copyWith(
                            fontFamily: 'monospace',
                          ),
                        ),
                        Text(
                          '${Formatters.fileSize(_controller.text.length)} · Local draft',
                          style: context.text.labelSmall?.copyWith(
                            fontFamily: 'monospace',
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: _exporting ? null : _exportPdf,
                    icon: const Icon(Icons.picture_as_pdf_outlined, size: 17),
                    label: Text(_exporting ? 'Preparing…' : 'Export PDF'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: <Widget>[
                ChoiceChip(
                  label: const Text('Source'),
                  selected: !_preview,
                  onSelected: (_) => setState(() => _preview = false),
                ),
                const SizedBox(width: AppSpacing.xs),
                ChoiceChip(
                  label: const Text('Preview'),
                  selected: _preview,
                  onSelected: (_) => setState(() => _preview = true),
                ),
                const Spacer(),
                Text(
                  'Offline renderer',
                  style: context.text.labelSmall?.copyWith(
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            if (_preview)
              Container(
                padding: const EdgeInsets.all(AppSpacing.xl),
                constraints: const BoxConstraints(minHeight: 420),
                decoration: BoxDecoration(
                  color: palette.surface,
                  border: Border.all(color: palette.border),
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'SHEET 1 OF $pages  ·  A4 ISO 216',
                      style: context.text.labelSmall?.copyWith(
                        fontFamily: 'monospace',
                        color: palette.textTertiary,
                      ),
                    ),
                    const Divider(height: AppSpacing.xl),
                    ..._markdownPreview(context, _controller.text),
                  ],
                ),
              )
            else
              TextField(
                controller: _controller,
                minLines: 18,
                maxLines: null,
                style: context.text.bodyMedium?.copyWith(
                  fontFamily: 'monospace',
                ),
                decoration: const InputDecoration(
                  filled: true,
                  hintText: 'Write Markdown…',
                ),
              ),
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: palette.surfaceSunken,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Row(
                children: <Widget>[
                  Icon(Icons.tune, color: palette.accent),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'Export Configuration',
                      style: context.text.titleMedium?.copyWith(
                        fontFamily: 'serif',
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                  Text(
                    'A4 · PDF 1.4',
                    style: context.text.labelSmall?.copyWith(
                      fontFamily: 'monospace',
                      color: palette.accent,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              color: palette.surfaceSunken,
              child: Row(
                children: <Widget>[
                  Icon(Icons.verified_user_outlined, color: palette.accent),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'Compiled locally. No remote service or network calls.',
                      style: context.text.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

List<pw.Widget> _markdownPdfBlocks(String markdown) {
  final List<pw.Widget> blocks = <pw.Widget>[];
  bool inCode = false;
  final StringBuffer code = StringBuffer();
  for (final String rawLine in markdown.split('\n')) {
    final String line = rawLine.trimRight();
    if (line.trimLeft().startsWith('```')) {
      if (inCode) {
        blocks.add(
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(9),
            color: pp.PdfColors.grey200,
            child: pw.Text(
              code.toString(),
              style: pw.TextStyle(font: pw.Font.courier(), fontSize: 9),
            ),
          ),
        );
        code.clear();
      }
      inCode = !inCode;
      continue;
    }
    if (inCode) {
      code.writeln(line);
      continue;
    }
    if (line.trim().isEmpty) {
      blocks.add(pw.SizedBox(height: 6));
    } else if (RegExp(r'^#{1,6}\s+').hasMatch(line)) {
      final int level = line.indexOf(' ');
      final String title = line.substring(level + 1).trim();
      blocks.add(
        pw.Padding(
          padding: const pw.EdgeInsets.only(top: 8, bottom: 4),
          child: pw.Text(
            title,
            style: pw.TextStyle(
              fontSize: level == 1
                  ? 24
                  : level == 2
                  ? 19
                  : 15,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ),
      );
    } else if (RegExp(r'^\s*[-*+]\s+').hasMatch(line)) {
      blocks.add(
        pw.Bullet(text: line.replaceFirst(RegExp(r'^\s*[-*+]\s+'), '')),
      );
    } else if (RegExp(r'^\s*\d+[.)]\s+').hasMatch(line)) {
      blocks.add(pw.Text(line, style: const pw.TextStyle(fontSize: 11)));
    } else if (line.trimLeft().startsWith('>')) {
      blocks.add(
        pw.Padding(
          padding: const pw.EdgeInsets.only(left: 12),
          child: pw.Text(
            line.trimLeft().substring(1).trim(),
            style: pw.TextStyle(
              fontStyle: pw.FontStyle.italic,
              color: pp.PdfColors.grey700,
            ),
          ),
        ),
      );
    } else if (RegExp(r'^\s*(---+|\*\*\*+)\s*$').hasMatch(line)) {
      blocks.add(pw.Divider());
    } else {
      blocks.add(
        pw.Text(line, style: const pw.TextStyle(fontSize: 11, lineSpacing: 3)),
      );
    }
  }
  if (inCode && code.isNotEmpty) {
    blocks.add(
      pw.Text(
        code.toString(),
        style: pw.TextStyle(font: pw.Font.courier(), fontSize: 9),
      ),
    );
  }
  return blocks;
}

List<Widget> _markdownPreview(BuildContext context, String markdown) {
  final List<Widget> widgets = <Widget>[];
  for (final String line in markdown.split('\n')) {
    final String trimmed = line.trim();
    if (trimmed.isEmpty) {
      widgets.add(const SizedBox(height: 7));
    } else if (RegExp(r'^#{1,6}\s+').hasMatch(trimmed)) {
      final int level = trimmed.indexOf(' ');
      widgets.add(
        Text(
          trimmed.substring(level + 1),
          style: context.text.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: level == 1
                ? 26
                : level == 2
                ? 21
                : 17,
          ),
        ),
      );
    } else if (RegExp(r'^\s*[-*+]\s+').hasMatch(line)) {
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Text(
            '•  ${line.replaceFirst(RegExp(r'^\s*[-*+]\s+'), '')}',
            style: context.text.bodyLarge?.copyWith(height: 1.6),
          ),
        ),
      );
    } else if (trimmed.startsWith('>')) {
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Text(
            trimmed.substring(1).trim(),
            style: context.text.bodyLarge?.copyWith(
              height: 1.6,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      );
    } else {
      widgets.add(
        Text(line, style: context.text.bodyLarge?.copyWith(height: 1.6)),
      );
    }
  }
  return widgets;
}
