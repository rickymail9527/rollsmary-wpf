using System;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class StatusEnableConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            bool _rtn = false;
            string _status = "";
            if (value != null) {
                _status = value.ToString();
                if (parameter.ToString().Contains('|' + _status + '|'))
                    _rtn = true;
            }
            return _rtn;
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            return value;
        }
    }
}