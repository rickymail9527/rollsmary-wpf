using System;
using System.Globalization;
using System.Windows;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    /// <summary>
    /// converter to hide control with empty string
    /// </summary>
    public sealed class HideEmptyStrConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value == null) return Visibility.Collapsed;
            if (string.IsNullOrEmpty(value.ToString())) return Visibility.Collapsed;
            else return Visibility.Visible;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value is bool && parameter != null) return ((bool)value) ? parameter : "";
            return value;
        }
    }
}