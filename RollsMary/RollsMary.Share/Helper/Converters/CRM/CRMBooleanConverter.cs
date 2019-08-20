using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class CRMYNBooleanConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value != null && value.ToString().Length > 0 ) {
                return System.Convert.ToChar(value).Equals('Y');
            }
            return false;
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value is bool && !string.IsNullOrEmpty(value.ToString())) {
                return System.Convert.ToBoolean(value) ? 'Y' : 'N';
            }
            return ' ';
        }
    }
}