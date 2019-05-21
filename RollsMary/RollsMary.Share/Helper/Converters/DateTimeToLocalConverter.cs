using System;
using System.Globalization;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public sealed class DateTimeToLocalConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            if (!(value is DateTime))
                return null;
            if (((DateTime)value) == DateTime.MinValue)
                return DateTime.MinValue;
            string format = parameter as string;

            DateTime _utcData = ((DateTime)value).AddHours(-8);
            DateTime _utcDateTime = new DateTime(_utcData.Year, _utcData.Month, _utcData.Day, _utcData.Hour, _utcData.Minute, _utcData.Second, _utcData.Millisecond, DateTimeKind.Utc);
            var dt = TimeZoneInfo.ConvertTime(_utcDateTime, TimeZoneInfo.Local);
            return string.IsNullOrEmpty(format) ? (object)dt : (object)dt.ToString(format);
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            return ((DateTime)value).AddHours(-1 * TimeZoneInfo.Local.BaseUtcOffset.Hours).AddMinutes(-1 * TimeZoneInfo.Local.BaseUtcOffset.Minutes).AddHours(8);
        }
    }
}