import 'package:material_ui/material_ui.dart';
import 'package:oasis_ui/oasis_ui.dart';

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// "23 Dec 2026", or "Today".
String dayLabel(DateTime d) =>
    DateUtils.isSameDay(d, DateTime.now()) ? 'Today' : '${d.day} ${_months[d.month - 1]} ${d.year}';

/// The day shown, with arrows to the day before and after (never past today).
class DayStepper extends StatelessWidget {
  const DayStepper({super.key, required this.day, required this.onChanged});
  final DateTime day;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    final today = DateUtils.isSameDay(day, DateTime.now());
    return Row(
      children: [
        OasisIconButton(
          icon: Icons.chevron_left_rounded,
          semanticLabel: 'Day before',
          onPressed: () => onChanged(DateUtils.addDaysToDate(day, -1)),
        ),
        Expanded(
          child: Text(dayLabel(day), textAlign: TextAlign.center, style: OasisText.title),
        ),
        if (today)
          const SizedBox(width: 44)
        else
          OasisIconButton(
            icon: Icons.chevron_right_rounded,
            semanticLabel: 'Next day',
            onPressed: () => onChanged(DateUtils.addDaysToDate(day, 1)),
          ),
      ],
    );
  }
}
