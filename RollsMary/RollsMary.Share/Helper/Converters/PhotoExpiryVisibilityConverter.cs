using System;
using System.Windows;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public sealed class PhotoExpiryVisibilityConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            // value is photo update datetime
            Visibility _rtn = Visibility.Collapsed;
            if (value is DateTime) {
                if (!value.Equals(DateTime.MinValue))
                    _rtn = ((DateTime)value).AddMonths(3) <= DateTime.UtcNow.AddHours(8) ? Visibility.Visible : Visibility.Hidden;
            }
            return _rtn;
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            return value;
        }
    }
}
