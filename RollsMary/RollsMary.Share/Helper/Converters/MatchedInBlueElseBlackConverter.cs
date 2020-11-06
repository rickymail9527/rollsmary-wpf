using System;
using System.Globalization;
using System.Windows.Data;
using System.Windows.Media;

namespace RollsMary.Share.Helper.Converters {

    public class MatchedInBlueElseBlackConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            SolidColorBrush _rtn = new SolidColorBrush();
            if (value is string && parameter is string) {
                if (value.ToString() == "BLUE") {
                    _rtn = new SolidColorBrush(Colors.Blue);
                }
                else {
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