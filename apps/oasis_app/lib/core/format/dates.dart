/// Short date and time texts for orders, without a locale package.
library;

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// "12:45"
String clockTime(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// "22 Dec 2026, 12:45"
String dayAndTime(DateTime t) => '${t.day} ${_months[t.month - 1]} ${t.year}, ${clockTime(t)}';
