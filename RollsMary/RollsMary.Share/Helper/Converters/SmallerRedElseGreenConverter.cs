using System;
using System.Globalization;
using System.Windows.Data;
using System.Windows.Media;

namespace RollsMary.Share.Helper.Converters {

    public sealed class SmallerRedElseGreenConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            SolidColorBrush _rtn = new SolidColorBrush(Colors.Green);
            if ((value is int || value is decimal || value is double) && (parameter is string || parameter is int || parameter is decimal || parameter is double)) {
                if (System.Convert.ToDecimal(value) < System.Convert.ToDecimal(parameter)) {
                    _rtn = new SolidColorBrush(Colors.Red);
                }
            }
            return _rtn;
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            throw new NotImplementedException();
        }
    }
}