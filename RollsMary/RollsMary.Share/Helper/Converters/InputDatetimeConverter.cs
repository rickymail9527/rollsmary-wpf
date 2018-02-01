using System;
using System.Globalization;
using System.Linq;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {
    public sealed class InputDatetimeConverter : IValueConverter {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            string _dateFormat = string.Empty;
            DateTime _datetime = new DateTime();
            if (value != null) {
                //_datetime = (DateTime)value;
                _datetime = DateTime.Parse(value.ToString());

                if (_datetime != _datetime.Date && _datetime != _datetime.Date.AddHours(12)) {
                    DateTime _utcData = _datetime.AddHours(-8);
                    DateTime _utcDateTime = new DateTime(_utcData.Year, _utcData.Month, _utcData.Day, _utcData.Hour, _utcData.Minute, _utcData.Second, _utcData.Millisecond, DateTimeKind.Utc);
                    _datetime = TimeZoneInfo.ConvertTime(_utcDateTime, TimeZoneInfo.Local);
                }
                if (parameter != null) {
                    _dateFormat = parameter.ToString();
                } else {
                    if (_datetime == _datetime.Date || _datetime == _datetime.Date.AddHours(12)) {
                        _dateFormat = Global.Constants.ConstantString.STR_DATE;
                    } else {
                        _dateFormat = Global.Constants.ConstantString.STR_DATETIME;
                    }
                }

                if (_datetime == DateTime.MinValue) {
                    return string.Empty;
                }
                return _datetime.ToString(_dateFormat);
            }
            return string.Empty;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            DateTime _return = new DateTime();

            if (value is string) {
                string _input = new String(value.ToString().Where(Char.IsDigit).ToArray());
                if (_input.Length == 4) {
                    //yyyy
                    _input = _input + "-01-01";
                } else if (_input.Length == 8) {
                    //yyyyMMdd
                    _input = _input.Substring(0, 4) + "-" + _input.Substring(4, 2) + "-" + _input.Substring(6, 2);
                } else if (_input.Length == 12) {
                    //yyyyMMddhhmm
                    _input = _input.Substring(0, 4) + "-" + _input.Substring(4, 2) + "-" + _input.Substring(6, 2) + " " + _input.Substring(8, 2) + ":" + _input.Substring(10, 2) + ":00";
                } else if (_input.Length == 14) {
                    //yyyyMMddhhmm
                    _input = _input.Substring(0, 4) + "-" + _input.Substring(4, 2) + "-" + _input.Substring(6, 2) + " " + _input.Substring(8, 2) + ":" + _input.Substring(10, 2) + ":" + _input.Substring(12, 2);
                }

                DateTime.TryParse(_input, out _return);
                if (_return != _return.Date && _return != _return.Date.AddHours(12)) {
                    _return = _return.AddHours(-1 * TimeZoneInfo.Local.BaseUtcOffset.Hours).AddMinutes(-1 * TimeZoneInfo.Local.BaseUtcOffset.Minutes).AddHours(8);
                }
            }
            return _return;
        }
    }
}
