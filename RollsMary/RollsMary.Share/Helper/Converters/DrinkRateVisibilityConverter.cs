using System;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class DrinkRateVisibilityConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            string val = value as string;
            return string.IsNullOrEmpty(val) ? 0 : parameter;
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            throw new NotImplementedException();
        }
    }
}