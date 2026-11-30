import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

/// The scoreboard's bottom sheets (which action it was, the warnings, the clock): the same
/// handle, margins and scrolling for large text.
Future<T?> showScoreSheet<T>(BuildContext context, WidgetBuilder builder) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.m,
            0,
            AppSpacing.m,
            AppSpacing.m,
          ),
          child: builder(context),
        ),
      ),
    );
