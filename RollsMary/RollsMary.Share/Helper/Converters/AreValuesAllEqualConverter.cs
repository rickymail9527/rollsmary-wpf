using System;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public sealed class AreValuesAllEqualConverter : IMultiValueConverter {

        public object Convert(object[] values, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (values == null) return false;

            bool _allSame = true;
            for (int i = 1; i < values.Length; i++) {
                _allSame = _allSame && values[i].Equals(values[i - 1]);
            }

            return _allSame;
        }

        public object[] ConvertBack(object value, Type[] targetTypes, object parameter, System.Globalization.CultureInfo culture) {
            throw new NotImplementedException();
        }
    }
}
