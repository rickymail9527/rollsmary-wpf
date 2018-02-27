using System;
using System.Globalization;
using System.Windows;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public sealed class ShowEmptyOrNullStrConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value == null) return Visibility.Visible;
            if (String.IsNullOrEmpty(value.ToString())) return Visibility.Visible;
            else return Visibility.Collapsed;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            throw new NotImplementedException();
        }
    }
}