using System;
using System.Threading;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    /// <summary>
    /// Boolean to visibility converter
    /// </summary>
    public sealed class DateTimeConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            DateTime bindingDate;

            if (!DateTime.TryParse((value ?? "").ToString(), out bindingDate)) { return string.Empty; }

            if (culture == null) {
                culture = Thread.CurrentThread.CurrentUICulture;
            }

            if (bindingDate != null) {
                string dateTimeFormat = parameter as string;
                return bindingDate.ToString(dateTimeFormat, culture);
            }

            return string.Empty;
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            throw new NotImplementedException();
        }
    }
}