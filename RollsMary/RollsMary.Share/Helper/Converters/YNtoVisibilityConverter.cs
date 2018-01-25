using System;
using System.Globalization;
using System.Windows;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {
    /// <summary>
    /// Boolean to visibility converter
    /// </summary>
    public sealed class YNToVisibilityConverter : IValueConverter {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value == null) return Visibility.Collapsed;

            if (value.ToString().ToLower().Equals("y")) {
                return Visibility.Visible;
            }
            return Visibility.Collapsed;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            var _visibility = (Visibility)value;
            if (_visibility == Visibility.Visible)
                return 'Y';
            else
                return 'N';
        }
    }
}
