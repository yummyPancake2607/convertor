import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/theme/app_spacing.dart';
import '../../providers/conversion_flow_provider.dart';
import 'widgets/category_step.dart';
import 'widgets/configure_step.dart';
import 'widgets/design_pages.dart';
import 'widgets/progress_step.dart';
import 'widgets/results_step.dart';

/// The application's only screen.
///
/// One screen with four steps rather than several pages: pick a type, pick
/// files, watch it convert, choose where to save. The step comes from
/// [ConversionFlowProvider.stage], so there is no navigation stack to keep in
/// sync with the conversion state.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final ConversionFlowProvider flow = context.watch<ConversionFlowProvider>();
    final FlowStage stage = flow.stage;
    final bool workflowActive = stage != FlowStage.chooseCategory && _tab == 1;
    final int selectedTab = _tab;

    // Android's back gesture should step back through the flow rather than
    // closing the app, whenever there is somewhere to step back to.
    final bool canGoBack =
        workflowActive &&
        (stage == FlowStage.configure || stage == FlowStage.results);

    return PopScope(
      canPop: !canGoBack,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop && canGoBack) flow.back();
      },
      child: Scaffold(
        backgroundColor: context.palette.windowBackground,
        appBar: AppBar(
          toolbarHeight: 64,
          automaticallyImplyLeading: false,
          leading: canGoBack
              ? IconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  tooltip: 'Start over',
                  onPressed: flow.back,
                )
              : null,
          title: Row(
            children: <Widget>[
              const _BrandMark(),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: stage == FlowStage.chooseCategory
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Text(
                                'Convertor',
                                style: context.text.titleMedium?.copyWith(
                                  fontFamily: 'serif',
                                  fontSize: 19,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Text(
                                _sectionFor(stage, _tab),
                                style: context.text.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: <Widget>[
                              Icon(
                                Icons.circle,
                                size: 6,
                                color: context.palette.accent,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Text(
                                '100% OFFLINE',
                                style: context.text.labelSmall?.copyWith(
                                  color: context.palette.accent,
                                  fontFamily: 'monospace',
                                  fontSize: 10,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ],
                          ),
                        ],
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Text(
                                'Convertor',
                                style: context.text.titleMedium?.copyWith(
                                  fontFamily: 'serif',
                                  fontSize: 19,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Text(
                                _sectionFor(stage, _tab),
                                style: context.text.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: <Widget>[
                              Icon(
                                Icons.circle,
                                size: 6,
                                color: context.palette.accent,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Text(
                                '100% OFFLINE',
                                style: context.text.labelSmall?.copyWith(
                                  color: context.palette.accent,
                                  fontFamily: 'monospace',
                                  fontSize: 10,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
        body: SafeArea(
          top: false,
          child: AnimatedSwitcher(
            duration: AppConstants.mediumAnimation,
            // Steps are full-height layouts with their own sticky bars, so they
            // must not be stacked centred during the cross-fade.
            layoutBuilder: (Widget? current, List<Widget> previous) => Stack(
              fit: StackFit.expand,
              children: <Widget>[...previous, ?current],
            ),
            child: switch (selectedTab) {
              0 => CategoryStep(
                key: const ValueKey<String>('home'),
                onCategoryPicked: () => setState(() => _tab = 1),
              ),
              2 => const PdfToolsWorkspace(key: ValueKey<String>('pdf-tools')),
              3 => const MarkdownWorkspace(key: ValueKey<String>('markdown')),
              4 => const HistoryWorkspace(key: ValueKey<String>('history')),
              _ => switch (stage) {
                FlowStage.chooseCategory => const CategoryStep(
                  key: ValueKey<String>('category'),
                ),
                FlowStage.configure => const ConfigureStep(
                  key: ValueKey<String>('configure'),
                ),
                FlowStage.converting => const ProgressStep(
                  key: ValueKey<String>('progress'),
                ),
                FlowStage.results => const ResultsStep(
                  key: ValueKey<String>('results'),
                ),
              },
            },
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedTab,
          onDestinationSelected: (int index) => setState(() => _tab = index),
          destinations: const <NavigationDestination>[
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.swap_horiz),
              selectedIcon: Icon(Icons.swap_horiz),
              label: 'Convert',
            ),
            NavigationDestination(
              icon: Icon(Icons.picture_as_pdf_outlined),
              selectedIcon: Icon(Icons.picture_as_pdf),
              label: 'PDF Tools',
            ),
            NavigationDestination(
              icon: Icon(Icons.article_outlined),
              selectedIcon: Icon(Icons.article),
              label: 'Markdown',
            ),
            NavigationDestination(
              icon: Icon(Icons.history),
              selectedIcon: Icon(Icons.history),
              label: 'History',
            ),
          ],
        ),
      ),
    );
  }

  static String _sectionFor(FlowStage stage, int tab) {
    if (stage != FlowStage.chooseCategory && tab == 1) return 'Convert';
    return switch (tab) {
      2 => 'Pdf Tools',
      3 => 'Markdown',
      4 => 'History',
      1 => 'Convert',
      _ => 'Home',
    };
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Image.asset(
        'assests/logo.png',
        width: 30,
        height: 30,
        fit: BoxFit.cover,
      ),
    );
  }
}
