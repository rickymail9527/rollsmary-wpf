using System;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class ProperDecimalConverter : IValueConverter {

        #region IValueConverter Members

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            Decimal _val;
            if (value != null) {
                if (Decimal.TryParse(value.ToString(), out _val)) {
                    return _val.ToString(parameter.ToString());
                }
            }

            return string.Empty;
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            Decimal _val;
            if (value != null) {
                if (Decimal.TryParse(value.ToString(), out _val)) {
                    return _val;
                }
            }

            return 0;
        }

        #endregion IValueConverter Members
    }
}