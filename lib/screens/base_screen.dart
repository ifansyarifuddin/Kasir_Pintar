import 'package:flutter/material.dart';
import '../utils/app_text_styles.dart';

class BaseScreen extends StatelessWidget {
  final String title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final PreferredSizeWidget? customAppBar;
  final Color? backgroundColor;
  final bool resizeToAvoidBottomInset;

  const BaseScreen({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.showBackButton = true,
    this.onBackPressed,
    this.customAppBar,
    this.backgroundColor,
    this.resizeToAvoidBottomInset = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor ?? Theme.of(context).scaffoldBackgroundColor,
      appBar: customAppBar ?? AppBar(
        title: Text(
          title,
          style: AppTextStyles.heading4.copyWith(
            color: Theme.of(context).appBarTheme.titleTextStyle?.color,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        foregroundColor: Theme.of(context).appBarTheme.foregroundColor,
        actions: actions,
        leading: showBackButton
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: onBackPressed ?? () => Navigator.of(context).pop(),
              )
            : null,
      ),
      body: SafeArea(
        child: body,
      ),
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
    );
  }
}

class BaseScreenLayout extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const BaseScreenLayout({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: child,
    );
  }
}

class BaseListScreen extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final bool showBackButton;
  final VoidCallback? onRefresh;
  final ScrollPhysics? physics;

  const BaseListScreen({
    super.key,
    required this.title,
    required this.children,
    this.actions,
    this.floatingActionButton,
    this.showBackButton = true,
    this.onRefresh,
    this.physics,
  });

  @override
  Widget build(BuildContext context) {
    final listView = ListView(
      physics: physics,
      padding: const EdgeInsets.all(16),
      children: children,
    );

    return BaseScreen(
      title: title,
      actions: actions,
      showBackButton: showBackButton,
      floatingActionButton: floatingActionButton,
      body: onRefresh != null
          ? RefreshIndicator(
              onRefresh: () async => onRefresh!(),
              child: listView,
            )
          : listView,
    );
  }
}

class BaseGridScreen extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final int crossAxisCount;
  final double childAspectRatio;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final bool showBackButton;
  final VoidCallback? onRefresh;

  const BaseGridScreen({
    super.key,
    required this.title,
    required this.children,
    this.crossAxisCount = 2,
    this.childAspectRatio = 1.0,
    this.actions,
    this.floatingActionButton,
    this.showBackButton = true,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final gridView = GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: childAspectRatio,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: children.length,
      itemBuilder: (context, index) => children[index],
    );

    return BaseScreen(
      title: title,
      actions: actions,
      showBackButton: showBackButton,
      floatingActionButton: floatingActionButton,
      body: onRefresh != null
          ? RefreshIndicator(
              onRefresh: () async => onRefresh!(),
              child: gridView,
            )
          : gridView,
    );
  }
}