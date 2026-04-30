import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Visual configuration for [DateRangePickerSheet].
///
/// All fields are optional; any color left as `null` will fall back to a
/// sensible default derived from the ambient [Theme] / [ColorScheme].
class DateRangePickerSheetTheme {
  const DateRangePickerSheetTheme({
    this.primaryColor,
    this.backgroundColor,
    this.surfaceColor,
    this.borderColor,
    this.textColor,
    this.subtitleColor,
    this.disabledColor,
    this.sundayColor,
    this.resetColor,
    this.borderRadius = 20.0,
    this.fieldBorderRadius = 8.0,
    this.chipBorderRadius = 16.0,
  });

  /// Primary accent color used for selected dates, the confirm button, etc.
  final Color? primaryColor;

  /// Background color of the bottom sheet.
  final Color? backgroundColor;

  /// Background color of the from/to date fields.
  final Color? surfaceColor;

  /// Border color of the from/to date fields.
  final Color? borderColor;

  /// Default text color (titles, day numbers, etc.).
  final Color? textColor;

  /// Color for secondary labels (week labels, "From"/"To" labels, etc.).
  final Color? subtitleColor;

  /// Color used for days outside of the selectable range.
  final Color? disabledColor;

  /// Color used for the "SUN" header label.
  final Color? sundayColor;

  /// Color used for the "Reset" action.
  final Color? resetColor;

  /// Outer border radius of the sheet.
  final double borderRadius;

  /// Border radius of the from/to date field containers.
  final double fieldBorderRadius;

  /// Border radius of the quick-select chips.
  final double chipBorderRadius;
}

/// Localized strings shown inside the [DateRangePickerSheet].
///
/// Override any value to translate the picker into another language.
class DateRangePickerSheetLabels {
  const DateRangePickerSheetLabels({
    this.title = 'Date range',
    this.reset = 'Reset',
    this.quickSelect = 'Quick select',
    this.today = 'Today',
    this.lastWeek = 'Last week',
    this.lastMonth = 'Last month',
    this.from = 'From',
    this.to = 'To',
    this.close = 'Close',
    this.confirm = 'Confirm',
    this.weekLabels = const ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT'],
  });

  final String title;
  final String reset;
  final String quickSelect;
  final String today;
  final String lastWeek;
  final String lastMonth;
  final String from;
  final String to;
  final String close;
  final String confirm;

  /// Day-of-week labels starting from Sunday.
  final List<String> weekLabels;
}

/// A bottom-sheet style date range picker with an inline month calendar,
/// quick-select chips, and from/to fields.
///
/// Selection rules:
///  * Tapping any selectable day starts a new range from that day.
///  * Tapping a second day extends/closes the range.
///  * Tapping a date earlier than the current "from" while picking the "to"
///    will move the "from" to the earlier date instead.
///
/// The picker is bound between [minDate] (inclusive) and [maxDate] (inclusive).
/// If neither is provided, the default range is "no past limit, today + 14 days".
///
/// Use [DateRangePickerSheet.show] to present the picker as a modal bottom
/// sheet, or embed the widget directly in any layout.
class DateRangePickerSheet extends StatefulWidget {
  const DateRangePickerSheet({
    super.key,
    required this.initialFromStr,
    required this.initialToStr,
    required this.onConfirm,
    required this.onClose,
    this.onReset,
    this.minDate,
    this.maxDate,
    this.dateFormat = 'dd-MMM-yyyy',
    this.uppercaseFormattedDate = true,
    this.theme = const DateRangePickerSheetTheme(),
    this.labels = const DateRangePickerSheetLabels(),
    this.showQuickSelect = true,
  });

  /// Initial "from" date as a formatted string (matching [dateFormat]).
  final String initialFromStr;

  /// Initial "to" date as a formatted string (matching [dateFormat]).
  final String initialToStr;

  /// Called when the user taps Confirm. Both arguments are formatted with
  /// [dateFormat] (and uppercased if [uppercaseFormattedDate] is true).
  final void Function(String fromStr, String toStr) onConfirm;

  /// Called when the user taps Close.
  final VoidCallback onClose;

  /// Optional reset callback. When provided, a "Reset" action becomes visible
  /// in the header.
  final VoidCallback? onReset;

  /// Earliest selectable date (inclusive). When null there is no lower bound.
  final DateTime? minDate;

  /// Latest selectable date (inclusive). Defaults to today + 14 days.
  final DateTime? maxDate;

  /// `intl` date format used for parsing [initialFromStr]/[initialToStr] and
  /// for formatting the values passed back to [onConfirm].
  final String dateFormat;

  /// If true (default), the formatted output is uppercased
  /// (e.g. `09-SEP-2025`).
  final bool uppercaseFormattedDate;

  /// Visual theme overrides.
  final DateRangePickerSheetTheme theme;

  /// String overrides for translation.
  final DateRangePickerSheetLabels labels;

  /// Whether to show the "Quick select" row of chips.
  final bool showQuickSelect;

  /// Format a [DateTime] using [pattern] (default `dd-MMM-yyyy`).
  static String formatOrderDate(
    DateTime d, {
    String pattern = 'dd-MMM-yyyy',
    bool uppercase = true,
  }) {
    final formatted = DateFormat(pattern).format(d);
    return uppercase ? formatted.toUpperCase() : formatted;
  }

  /// Parse a date string using [pattern]. Returns `null` if the string is
  /// empty or cannot be parsed.
  static DateTime? parseOrderDate(String? s, {String pattern = 'dd-MMM-yyyy'}) {
    if (s == null || s.isEmpty) return null;
    try {
      return DateFormat(pattern).parse(s);
    } catch (_) {}
    // Common case: stored as uppercase month (09-SEP-2025) but DateFormat
    // expects title-case (09-Sep-2025).
    try {
      final parts = s.trim().split('-');
      if (parts.length == 3 && parts[1].length >= 3) {
        final month =
            parts[1][0].toUpperCase() + parts[1].substring(1).toLowerCase();
        final normalized = '${parts[0]}-$month-${parts[2]}';
        return DateFormat(pattern).parse(normalized);
      }
    } catch (_) {}
    return null;
  }

  /// Convenience helper that presents [DateRangePickerSheet] as a modal
  /// bottom sheet.
  ///
  /// [onApply] is invoked **after** the sheet has been popped, with the
  /// selected from/to strings.
  static Future<void> show(
    BuildContext context, {
    required String initialFromStr,
    required String initialToStr,
    required void Function(String fromStr, String toStr) onApply,
    VoidCallback? onReset,
    DateTime? minDate,
    DateTime? maxDate,
    String dateFormat = 'dd-MMM-yyyy',
    bool uppercaseFormattedDate = true,
    DateRangePickerSheetTheme theme = const DateRangePickerSheetTheme(),
    DateRangePickerSheetLabels labels = const DateRangePickerSheetLabels(),
    bool showQuickSelect = true,
  }) {
    return showModalBottomSheet<void>(
      useSafeArea: true,
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => DateRangePickerSheet(
        initialFromStr: initialFromStr,
        initialToStr: initialToStr,
        minDate: minDate,
        maxDate: maxDate,
        dateFormat: dateFormat,
        uppercaseFormattedDate: uppercaseFormattedDate,
        theme: theme,
        labels: labels,
        showQuickSelect: showQuickSelect,
        onConfirm: (fromStr, toStr) {
          Navigator.of(sheetContext).pop();
          onApply(fromStr, toStr);
        },
        onClose: () => Navigator.of(sheetContext).pop(),
        onReset: onReset,
      ),
    );
  }

  @override
  State<DateRangePickerSheet> createState() => _DateRangePickerSheetState();
}

class _DateRangePickerSheetState extends State<DateRangePickerSheet> {
  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  late DateTime _rangeFrom;
  late DateTime _rangeTo;
  late DateTime _displayMonth;

  DateTime get _today => _dateOnly(DateTime.now());
  DateTime get _maxDate =>
      widget.maxDate != null ? _dateOnly(widget.maxDate!) : _today.add(const Duration(days: 14));
  DateTime? get _minDate =>
      widget.minDate != null ? _dateOnly(widget.minDate!) : null;

  String _format(DateTime d) => DateRangePickerSheet.formatOrderDate(
        d,
        pattern: widget.dateFormat,
        uppercase: widget.uppercaseFormattedDate,
      );
  DateTime? _parse(String? s) =>
      DateRangePickerSheet.parseOrderDate(s, pattern: widget.dateFormat);

  @override
  void initState() {
    super.initState();
    final from = _parse(widget.initialFromStr);
    final to = _parse(widget.initialToStr);
    if (from != null && to != null) {
      _rangeFrom = _dateOnly(from);
      _rangeTo = _dateOnly(to);
      if (_rangeTo.isBefore(_rangeFrom)) _rangeTo = _rangeFrom;
    } else {
      _rangeFrom = _today;
      _rangeTo = _today;
    }
    _displayMonth = DateTime(_rangeFrom.year, _rangeFrom.month, 1);
  }

  void _reset() {
    setState(() {
      _rangeFrom = _today;
      _rangeTo = _today;
      _displayMonth = DateTime(_today.year, _today.month, 1);
    });
    widget.onReset?.call();
  }

  void _applyQuickSelect(DateTime from, DateTime to) {
    final clampedFrom = _clamp(_dateOnly(from));
    final clampedTo = _clamp(_dateOnly(to));
    setState(() {
      _rangeFrom = clampedFrom;
      _rangeTo = clampedTo.isBefore(clampedFrom) ? clampedFrom : clampedTo;
      _displayMonth = DateTime(_rangeFrom.year, _rangeFrom.month, 1);
    });
  }

  DateTime _clamp(DateTime d) {
    var x = d;
    final min = _minDate;
    if (min != null && x.isBefore(min)) x = min;
    if (x.isAfter(_maxDate)) x = _maxDate;
    return x;
  }

  bool _isDayDisabled(DateTime day) {
    final d = _dateOnly(day);
    if (d.isAfter(_maxDate)) return true;
    final min = _minDate;
    if (min != null && d.isBefore(min)) return true;
    return false;
  }

  void _onDayTap(DateTime day) {
    final d = _dateOnly(day);
    if (_isDayDisabled(d)) return;

    setState(() {
      if (_rangeFrom == _rangeTo) {
        if (d.isBefore(_rangeFrom)) {
          _rangeTo = _rangeFrom;
          _rangeFrom = d;
        } else {
          _rangeTo = d;
        }
      } else {
        _rangeFrom = d;
        _rangeTo = d;
      }
    });
  }

  // ----------------------------- Resolved theme ------------------------------

  Color _primary(BuildContext context) =>
      widget.theme.primaryColor ?? Theme.of(context).colorScheme.primary;
  Color _background(BuildContext context) =>
      widget.theme.backgroundColor ?? Theme.of(context).colorScheme.surface;
  Color _surface(BuildContext context) =>
      widget.theme.surfaceColor ??
      Theme.of(context).colorScheme.surfaceContainerHighest;
  Color _border(BuildContext context) =>
      widget.theme.borderColor ?? Theme.of(context).dividerColor;
  Color _text(BuildContext context) =>
      widget.theme.textColor ?? Theme.of(context).colorScheme.onSurface;
  Color _subtitle(BuildContext context) =>
      widget.theme.subtitleColor ??
      Theme.of(context).colorScheme.onSurfaceVariant;
  Color _disabled(BuildContext context) =>
      widget.theme.disabledColor ??
      Theme.of(context).disabledColor;
  Color _sunday(BuildContext context) =>
      widget.theme.sundayColor ?? Theme.of(context).colorScheme.error;
  Color _reset_(BuildContext context) =>
      widget.theme.resetColor ?? Theme.of(context).colorScheme.error;

  // --------------------------------- Build -----------------------------------

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final maxHeight = MediaQuery.sizeOf(context).height * 0.85;

    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: BoxDecoration(
        color: _background(context),
        borderRadius: BorderRadius.circular(widget.theme.borderRadius),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: 14,
          right: 14,
          top: 12,
          bottom: MediaQuery.of(context).padding.bottom + 12,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.labels.title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _text(context),
                  ),
                ),
                if (widget.onReset != null)
                  TextButton(
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: _reset,
                    child: Text(
                      widget.labels.reset,
                      style: TextStyle(color: _reset_(context), fontSize: 12),
                    ),
                  ),
              ],
            ),
            if (widget.showQuickSelect) ...[
              const SizedBox(height: 6),
              Text(
                widget.labels.quickSelect,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: _subtitle(context),
                ),
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  _chip(context, widget.labels.today,
                      () => _applyQuickSelect(now, now)),
                  _chip(context, widget.labels.lastWeek, () {
                    final from = now.subtract(const Duration(days: 6));
                    _applyQuickSelect(from, now);
                  }),
                  _chip(context, widget.labels.lastMonth, () {
                    final from = now.subtract(const Duration(days: 30));
                    _applyQuickSelect(from, now);
                  }),
                ],
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                    child:
                        _dateFieldCompact(context, widget.labels.from, _format(_rangeFrom))),
                const SizedBox(width: 8),
                Expanded(
                    child: _dateFieldCompact(
                        context, widget.labels.to, _format(_rangeTo))),
              ],
            ),
            const SizedBox(height: 10),
            _buildCalendar(context),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 8)),
                    onPressed: widget.onClose,
                    child: Text(
                      widget.labels.close,
                      style:
                          TextStyle(color: _subtitle(context), fontSize: 13),
                    ),
                  ),
                ),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primary(context),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    onPressed: () {
                      widget.onConfirm(_format(_rangeFrom), _format(_rangeTo));
                    },
                    child: Text(widget.labels.confirm),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _dateFieldCompact(BuildContext context, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: _surface(context),
        borderRadius: BorderRadius.circular(widget.theme.fieldBorderRadius),
        border: Border.all(color: _border(context)),
      ),
      child: Row(
        children: [
          Icon(Icons.calendar_today, size: 14, color: _primary(context)),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    color: _subtitle(context),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 11,
                    color: _text(context),
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(BuildContext context, String label, VoidCallback onTap) {
    final primary = _primary(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: primary.withAlpha(25),
          borderRadius: BorderRadius.circular(widget.theme.chipBorderRadius),
          border: Border.all(color: primary.withAlpha(76)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: primary,
          ),
        ),
      ),
    );
  }

  Widget _buildCalendar(BuildContext context) {
    final year = _displayMonth.year;
    final month = _displayMonth.month;
    final firstDay = DateTime(year, month, 1);
    final weekday = firstDay.weekday;
    final startPad = weekday == 7 ? 0 : weekday;
    final daysInMonth = DateUtils.getDaysInMonth(year, month);
    final weekLabels = widget.labels.weekLabels;
    assert(weekLabels.length == 7,
        'DateRangePickerSheetLabels.weekLabels must contain exactly 7 entries');
    final primary = _primary(context);

    final maxMonth = DateTime(_maxDate.year, _maxDate.month, 1);
    final minMonth = _minDate == null
        ? null
        : DateTime(_minDate!.year, _minDate!.month, 1);
    final canGoPrev =
        minMonth == null || DateTime(year, month - 1, 1).isAtSameMomentAs(minMonth) || DateTime(year, month - 1, 1).isAfter(minMonth);
    final canGoNext = !DateTime(year, month + 1, 1).isAfter(maxMonth);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              onTap: canGoPrev
                  ? () => setState(() =>
                      _displayMonth = DateTime(year, month - 1, 1))
                  : null,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Icon(
                  Icons.chevron_left,
                  color: canGoPrev ? _text(context) : _disabled(context),
                  size: 22,
                ),
              ),
            ),
            Text(
              DateFormat('MMM yyyy').format(_displayMonth),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _text(context),
              ),
            ),
            GestureDetector(
              onTap: canGoNext
                  ? () => setState(() =>
                      _displayMonth = DateTime(year, month + 1, 1))
                  : null,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Icon(
                  Icons.chevron_right,
                  color: canGoNext ? _text(context) : _disabled(context),
                  size: 22,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(7, (i) {
            final isSun = i == 0;
            return SizedBox(
              width: 32,
              child: Text(
                weekLabels[i],
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: isSun ? _sunday(context) : _subtitle(context),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 4),
        LayoutBuilder(
          builder: (context, constraints) {
            final cellWidth = (constraints.maxWidth - 4) / 7;
            const cellHeight = 28.0;
            final rows = <Widget>[];
            for (int row = 0; row < 6; row++) {
              final cells = <Widget>[];
              for (int col = 0; col < 7; col++) {
                final i = row * 7 + col;
                if (i < startPad) {
                  cells.add(SizedBox(width: cellWidth, height: cellHeight));
                  continue;
                }
                final dayIndex = i - startPad;
                if (dayIndex >= daysInMonth) {
                  cells.add(SizedBox(width: cellWidth, height: cellHeight));
                  continue;
                }
                final day = dayIndex + 1;
                final date = DateTime(year, month, day);
                final d = _dateOnly(date);
                final isFrom = d == _rangeFrom;
                final isTo = d == _rangeTo;
                final inRange = (_rangeFrom.isBefore(d) && _rangeTo.isAfter(d)) ||
                    isFrom ||
                    isTo;
                final disabled = _isDayDisabled(date);

                cells.add(
                  SizedBox(
                    width: cellWidth,
                    height: cellHeight,
                    child: GestureDetector(
                      onTap: disabled ? null : () => _onDayTap(date),
                      child: Center(
                        child: Container(
                          width: (cellWidth - 2).clamp(0.0, double.infinity),
                          height: (cellHeight - 2).clamp(0.0, double.infinity),
                          decoration: BoxDecoration(
                            color: disabled
                                ? Colors.transparent
                                : isFrom || isTo
                                    ? primary
                                    : inRange
                                        ? primary.withAlpha(60)
                                        : null,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '$day',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: disabled
                                    ? _disabled(context)
                                    : (isFrom || isTo
                                        ? Colors.white
                                        : _text(context)),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }
              rows.add(Row(children: cells));
            }
            return Column(children: rows);
          },
        ),
      ],
    );
  }
}
