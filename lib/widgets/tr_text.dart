import 'package:flutter/material.dart';
import '../services/app_translation_service.dart';

/// Provides [AppTranslationService] down the widget tree and rebuilds
/// dependent widgets whenever the active language or cached translations update.
class TranslationScope extends InheritedNotifier<AppTranslationService> {
  const TranslationScope({
    super.key,
    required AppTranslationService super.notifier,
    required super.child,
  });

  static AppTranslationService? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<TranslationScope>()
        ?.notifier;
  }

  static AppTranslationService of(BuildContext context) {
    return maybeOf(context) ?? AppTranslationService.instance;
  }

  static String trOf(BuildContext context, String text) {
    return of(context).tr(text);
  }
}

extension TranslationContextExtension on BuildContext {
  String tr(String text) => TranslationScope.trOf(this, text);

  bool get isTamil => TranslationScope.of(this).isTamil;

  double scaledFontSize(double fontSize) =>
      TranslationScope.of(this).scaledFontSize(fontSize);
}

/// Drop-in replacement for [Text] that translates English text into Tamil via
/// [AppTranslationService] (Google ML Kit) when Tamil language mode is active.
class TrText extends StatelessWidget {
  final String data;
  final TextStyle? style;
  final StrutStyle? strutStyle;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final Locale? locale;
  final bool? softWrap;
  final TextOverflow? overflow;
  final TextScaler? textScaler;
  final int? maxLines;
  final String? semanticsLabel;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;
  final Color? selectionColor;

  const TrText(
    this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.textScaler,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
  });

  @override
  Widget build(BuildContext context) {
    final scoped = TranslationScope.maybeOf(context);
    if (scoped != null) {
      return _buildText(context, scoped.tr(data), scoped.isTamil);
    }

    return ListenableBuilder(
      listenable: AppTranslationService.instance,
      builder: (context, _) {
        final service = AppTranslationService.instance;
        return _buildText(context, service.tr(data), service.isTamil);
      },
    );
  }

  Widget _buildText(BuildContext context, String text, bool isTamil) {
    final isTranslatedTamil = isTamil &&
        (text != data || AppTranslationService.tamilCharPattern.hasMatch(text));
    final baseFontSize =
        style?.fontSize ?? DefaultTextStyle.of(context).style.fontSize;
    final effectiveStyle = (isTranslatedTamil && baseFontSize != null)
        ? (style ?? const TextStyle()).copyWith(
            fontSize: baseFontSize * AppTranslationService.tamilFontScale,
          )
        : style;

    return Text(
      text,
      style: effectiveStyle,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow,
      textScaler: textScaler,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
    );
  }
}
