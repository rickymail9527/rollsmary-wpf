using System;
using System.Globalization;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class TelMaskConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value == null) return "";
            try {
                string _rtn = "";
                if (value.ToString().Length - 4 > 0) {
                    _rtn = new string('X', value.ToString().Length - 4);
                }
                _rtn = string.Concat(_rtn, value.ToString().Substring(value.ToString().Length - 4, 4));
                return _rtn;
            }
            catch { return ""; }
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            return value;
        }
    }
}