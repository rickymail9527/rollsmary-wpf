using System;
using System.Globalization;
using System.Windows;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class ShowMatchedStrConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value == null || parameter == null) return Visibility.Collapsed;
            if (parameter.ToString().Contains(value.ToString())) return Visibility.Visible;
            else return Visibility.Collapsed;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value is bool && parameter != null) return ((bool)value) ? parameter : "";
            return value;
        }
    }
}