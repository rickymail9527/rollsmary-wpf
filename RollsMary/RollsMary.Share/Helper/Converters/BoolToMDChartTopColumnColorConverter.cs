using System;
using System.Globalization;
using System.Windows.Data;
using System.Windows.Media;

namespace RollsMary.Share.Helper.Converters {
    public class BoolToMDChartTopColumnColorConverter : IValueConverter {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value == null || string.IsNullOrEmpty(value.ToString())) return new SolidColorBrush(Colors.LawnGreen);

            if ((bool)value)
                return new SolidColorBrush(Colors.Red);

            return new SolidColorBrush(Colors.LawnGreen);
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            throw new NotImplementedException();
        }
    }
}
