using System;
using System.Globalization;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {
    public sealed class IsNullConverter : IValueConverter {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            if (parameter is string) {
                switch (parameter.ToString()) {
                    case "Visibility":
                        return value == null ? System.Windows.Visibility.Visible : System.Windows.Visibility.Collapsed;
                    case "Boolean":
                        return value == null;
                    default:
                        return value == null;
                }
            } else {
                return value == null;
            }
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value is bool && parameter != null) return ((bool)value) ? parameter : null;
            return value;
        }
    }
}
