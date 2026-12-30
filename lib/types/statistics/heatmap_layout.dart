/// Rows and columns of a listening heatmap. The name is sent to the server.
enum HeatmapLayout {
  /// Rows are weekdays (0 is sunday), columns are hours of the day.
  weekdayHour,

  /// Rows are months (1 is january), columns are weekdays (0 is sunday).
  monthWeekday,

  /// Rows are years, columns are months (1 is january).
  yearMonth,
}
