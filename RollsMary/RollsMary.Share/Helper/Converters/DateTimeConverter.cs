using System;
using System.Threading;
using System.Windows.Data;
using System.Windows.Markup;

namespace RollsMary.Share.Helper.Converters {

    /// <summary>
    /// 合併 DateTimeToLocalConverter
    /// </summary>
    public sealed class DateTimeConverter : MarkupExtension, IValueConverter {

        public bool ToLocal { get; set; } = false;

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (ToLocal) {
                if (!(value is DateTime)) {
                    return null;
                }

                if (((DateTime)value) == DateTime.MinValue)
                    return DateTime.MinValue;

                string format = parameter as string;

                DateTime _utcData = ((DateTime)value).AddHours(-8);
                DateTime _utcDateTime = new DateTime(_utcData.Year, _utcData.Month, _utcData.Day, _utcData.Hour, _utcData.Minute, _utcData.Second, _utcData.Millisecond, DateTimeKind.Utc);
                var dt = TimeZoneInfo.ConvertTime(_utcDateTime, TimeZoneInfo.Local);

                return string.IsNullOrEmpty(format) ? (object)dt : (object)dt.ToString(format);
            } else {
                DateTime bindingDate;

                if (!DateTime.TryParse((value ?? "").ToString(), out bindingDate)) {
                    return string.Empty;
                }

                if (culture == null) {
                    culture = Thread.CurrentThread.CurrentUICulture;
                }

                if (bindingDate != null) {
                    string dateTimeFormat = parameter as string;
                    return bindingDate.ToString(dateTimeFormat, culture);
                }
            }

            return string.Empty;
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (ToLocal)
                return ((DateTime)value).AddHours(-1 * TimeZoneInfo.Local.BaseUtcOffset.Hours).AddMinutes(-1 * TimeZoneInfo.Local.BaseUtcOffset.Minutes).AddHours(8);
            else
                throw new NotImplementedException();
        }

        public override object ProvideValue(IServiceProvider serviceProvider) {
            return this;
        }
    }
}