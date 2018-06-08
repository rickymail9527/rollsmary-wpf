using System;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    /// <summary>
    /// Multiply Value Converter
    /// </summary>
    public sealed class MultiplyValueConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            double _multiplier = 0;
            if (parameter == null || !double.TryParse(parameter.ToString(), out _multiplier)) return 0;

            double _val = 0;
            if (value == null || !double.TryParse(value.ToString(), out _val)) return 0;

            return _val * _multiplier;
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            return value;
        }
    }
}