using System;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class DecimalMoneyConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            string format = parameter as string;
            decimal? val = value as decimal?;
            if (format == null || val == null) return value;
            return val.Value.ToString(format);
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            throw new NotImplementedException();
        }
    }
}