using System;
using System.Globalization;
using System.Windows.Data;
using System.Windows.Media;

namespace RollsMary.Share.Helper.Converters {

    public sealed class MatchedInGreenElseBlackConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            SolidColorBrush _rtn = new SolidColorBrush(Colors.Green);
            if (value != null && parameter != null) {
                if (value.ToString() != parameter.ToString()) {
                    _rtn = new SolidColorBrush(Colors.Black);
                }
            }
            return _rtn;
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            throw new NotImplementedException();
        }
    }
}