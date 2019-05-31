using System;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public sealed class ConcatToStringConverter : IMultiValueConverter {

        public object Convert(object[] values, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (values == null) return string.Empty;

            string _rtn = string.Empty;
            for (int i = 1; i < values.Length; i++) {
                _rtn = _rtn + values.ToString();
            }

            return _rtn;
        }

        public object[] ConvertBack(object value, Type[] targetTypes, object parameter, System.Globalization.CultureInfo culture) {
            throw new NotImplementedException();
        }
    }
}
