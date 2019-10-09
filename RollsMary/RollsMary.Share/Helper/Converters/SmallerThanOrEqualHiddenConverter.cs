using System;
using System.Windows;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public sealed class SmallerThanOrEqualHiddenConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            int _compare = 0;
            if (parameter == null || !int.TryParse(parameter.ToString(), out _compare)) return Visibility.Collapsed;

            decimal _val = 0;
            try {
                _val = decimal.Parse((value ?? 0).ToString());
            }
            catch { }

            return (_val <= _compare) ? Visibility.Collapsed : Visibility.Visible;
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            return value;
        }
    }
}