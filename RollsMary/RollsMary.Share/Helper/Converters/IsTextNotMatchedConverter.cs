using System;
using System.Globalization;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    /// <summary>
    /// Boolean to visibility converter
    /// </summary>
    public sealed class IsTextNotMatchedConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value == null || parameter == null) return false;
            if (parameter.ToString() != value.ToString()) return true;
            else return false;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value is bool && parameter != null) return ((bool)value) ? parameter : "";
            return value;
        }
    }
}