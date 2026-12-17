part of 'my_time_picker.dart';

/// Which end of a time range a view edits.
enum MyTimeRangeViewType {
  /// The start of the range.
  start,

  /// The end of the range.
  end,
}

/// A dialog that lets the user pick a start and an end time on two tabs.
///
/// Pops with a [MyTimeRange] when confirmed. Usually shown through
/// `MyDatePicker.timeRange`.
class MyTimeRangeDialog extends StatefulWidget {
  /// Creates a [MyTimeRangeDialog].
  const MyTimeRangeDialog({
    required this.autoAdjust,
    this.startTime,
    this.endTime,
    super.key,
  });

  /// Whether changing one end automatically moves the other end of the range
  /// so that the start never lies after the end.
  final bool autoAdjust;

  /// The initial start time, defaults to the current time.
  final TimeOfDay? startTime;

  /// The initial end time, defaults to the current time.
  final TimeOfDay? endTime;

  @override
  State createState() => _MyTimeRangeDialogState();
}

class _MyTimeRangeDialogState extends State<MyTimeRangeDialog>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  TimeOfDay? _startDefaultTime;
  TimeOfDay? _endDefaultTime;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(vsync: this, length: 2);
    _startTime = widget.startTime;
    _endTime = widget.endTime;
    _startDefaultTime = _startTime ?? TimeOfDay.now();
    _endDefaultTime = _endTime ?? TimeOfDay.now();
    // A missing end defaults to now, which may lie before the given start.
    if (widget.autoAdjust &&
        _minutes(_endDefaultTime!) < _minutes(_startDefaultTime!)) {
      _endDefaultTime = _startDefaultTime;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MyDialogScaffold(
      body: MyDialogInfoWidget(
        title: MyTranslations.of(context).selectTimeRange,
        titleAlignment: AlignmentDirectional.centerStart,
        contentWidget: Column(
          children: [
            MyTabBar(
              indicator: MyTabIndicator(context),
              controller: _tabController,
              tabs: [
                MyTab(text: MyTranslations.of(context).from),
                MyTab(text: MyTranslations.of(context).to),
              ],
            ).preferredSize,
            MyTabView(
              controller: _tabController,
              children: [_startTimePicker(), _endTimePicker()],
            ).sizedBox(height: 460),
          ],
        ),
      ),
    );
  }

  void _updateTime({TimeOfDay? startTime, TimeOfDay? endTime}) {
    _autoAdjustTime(startTime: startTime, endTime: endTime);
    setState(() {
      if (startTime != null) _startTime = startTime;
      if (endTime != null) _endTime = endTime;
    });
  }

  // Compares whole minutes of the day: moving only the hour can leave the
  // other end before this one (10:45 against a 10:30 end).
  void _autoAdjustTime({TimeOfDay? startTime, TimeOfDay? endTime}) {
    if (!widget.autoAdjust) return;
    if (startTime != null) {
      _startTime = startTime;
      if (_minutes(startTime) > _minutes(_effectiveEnd)) _endTime = startTime;
    }
    if (endTime != null) {
      _endTime = endTime;
      if (_minutes(_effectiveStart) > _minutes(endTime)) _startTime = endTime;
    }
    setState(() {});
  }

  TimeOfDay get _effectiveStart =>
      _startTime ?? _startDefaultTime ?? TimeOfDay.now();

  TimeOfDay get _effectiveEnd => _endTime ?? _endDefaultTime ?? TimeOfDay.now();

  static int _minutes(TimeOfDay time) => time.hour * 60 + time.minute;

  Widget _startTimePicker() {
    final left = MyDialogButtonOptions(
      title: MyTranslations.of(context).cancel,
      type: MyButtonType.outline,
      action: _handleCancel,
    );

    final right = MyDialogButtonOptions(
      title: MyTranslations.of(context).next,
      titleColor: context.colorScheme.primaryForeground,
      action: _handleNext,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _TimePicker(
          time: _effectiveStart,
          onTimeChanged: (start) => _updateTime(startTime: start),
          restorationId: 'start_time_picker',
        ),
        const MyGap(24),
        // The pages have a fixed height: keep the buttons' tap area to
        // their painted size.
        Theme(
          data: Theme.of(
            context,
          ).copyWith(materialTapTargetSize: MaterialTapTargetSize.shrinkWrap),
          child: MyDialogShrinkButtons(
            leadingBtn: left,
            trailingBtn: right,
            padding: EdgeInsets.zero,
          ),
        ),
        const MyGap(24),
      ],
    );
  }

  Widget _endTimePicker() {
    final left = MyDialogButtonOptions(
      title: MyTranslations.of(context).back,
      type: MyButtonType.outline,
      action: _handleBack,
    );

    final right = MyDialogButtonOptions(
      title: MyTranslations.of(context).ok,
      titleColor: context.colorScheme.primaryForeground,
      action: _handleOk,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _TimePicker(
          time: _effectiveEnd,
          onTimeChanged: (end) => _updateTime(endTime: end),
          restorationId: 'end_time_picker',
        ),
        const MyGap(24),
        // The pages have a fixed height: keep the buttons' tap area to
        // their painted size.
        Theme(
          data: Theme.of(
            context,
          ).copyWith(materialTapTargetSize: MaterialTapTargetSize.shrinkWrap),
          child: MyDialogShrinkButtons(
            leadingBtn: left,
            trailingBtn: right,
            padding: EdgeInsets.zero,
          ),
        ),
        const MyGap(24),
      ],
    );
  }

  void _handleCancel() {
    Navigator.pop(context);
  }

  void _handleBack() {
    _tabController.animateTo(0);
  }

  void _handleNext() {
    _tabController.animateTo(1);
  }

  void _handleOk() {
    Navigator.pop(
      context,
      MyTimeRange(start: _effectiveStart, end: _effectiveEnd),
    );
  }
}
