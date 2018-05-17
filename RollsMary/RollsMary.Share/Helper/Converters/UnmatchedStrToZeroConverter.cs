using System;
using System.Globalization;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class UnmatchedStrToZeroConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            int _value = 0;
            if (parameter != null) {
                string[] _strArr = parameter.ToString().Split('|');

                if (_strArr.Length == 2)
                    if (!int.TryParse(_strArr[1], out _value))
                        _value = 0;

                if(_strArr.Length == 1 || _strArr.Length == 2) {
                    if (_strArr[0].Contains(value.ToString()))
                        return _value;
                    else
                        return 0;
                }
            }

            return 0;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            throw new NotImplementedException();
        }
    }
}