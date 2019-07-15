using System;
using System.Globalization;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class IsNonZeroValueConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value == null) return true;
            try {
                if ((Decimal)value <= 0) return false;
                else return true;
            }
            catch { return false; }
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value is bool && parameter != null) return ((bool)value) ? parameter : 0;
            return value;
        }
    }
}