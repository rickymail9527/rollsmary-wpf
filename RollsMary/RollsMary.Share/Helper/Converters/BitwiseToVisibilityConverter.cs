using System;
using System.Windows;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    /// <summary>
    /// Bitwise to visibility converter
    /// </summary>
    public sealed class BitwiseToVisibilityConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            int _bitNum = 0;
            if (parameter == null || !int.TryParse(parameter.ToString(), out _bitNum)) return Visibility.Collapsed;

            int _val = 0;
            if (value == null || !int.TryParse(value.ToString(), out _val)) return Visibility.Collapsed;

            return ((_val >> (_bitNum - 1)) & 1) == 1 ? Visibility.Visible : Visibility.Collapsed;
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            return value;
        }
    }
}