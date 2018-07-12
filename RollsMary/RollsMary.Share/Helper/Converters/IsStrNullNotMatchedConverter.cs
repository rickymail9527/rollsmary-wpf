using System;
using System.Globalization;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    /// <summary>
    /// IsStrNull Not Matched converter
    /// </summary>
    public sealed class IsStrNullNotMatchedConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value == null || parameter == null) return true;
            if (parameter.ToString() != value.ToString()) return true;
            else return false;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value is bool && parameter != null) return ((bool)value) ? parameter : "";
            return value;
        }
    }
}