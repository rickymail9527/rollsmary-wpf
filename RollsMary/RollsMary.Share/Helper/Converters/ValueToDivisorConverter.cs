using System;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public sealed class ValueToDivisorConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value is int || value is decimal || value is long || value is double) {
                decimal _value = 0;
                if (decimal.TryParse(value.ToString(), out _value)) {
                    if (_value > 0)
                        return 1 / _value;
                    else
                        return 1;
                }
                else
                    return 1;
            }
            else
                return 1;
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value is int || value is decimal || value is long || value is double) {
                decimal _value = 0;
                if (decimal.TryParse(value.ToString(), out _value)) {
                    if (_value > 0)
                        return 1 / _value;
                    else
                        return 1;
                }
                else
                    return 1;
            }
            else
                return 1;
        }
    }
}