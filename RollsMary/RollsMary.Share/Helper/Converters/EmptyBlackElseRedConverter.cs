using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Data;
using System.Windows.Media;

namespace RollsMary.Share.Helper.Converters {
    public class EmptyBlackElseRedConverter : IValueConverter {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            SolidColorBrush _rtn = new SolidColorBrush(Colors.Black);
            if (value is string) {
                if (!string.IsNullOrEmpty(value.ToString())) {
                    _rtn = new SolidColorBrush(Colors.Red);
                }
            }
            return _rtn;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            throw new NotImplementedException();
        }
    }
}
