using System;
using System.Globalization;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {
    public sealed class ZeroToNullConverter : IValueConverter {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value == null || (decimal)value == 0)
                return null;
            else
                return value;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            return value;
        }
    }
}
