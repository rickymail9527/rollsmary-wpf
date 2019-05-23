using System;
using System.Globalization;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public sealed class CheckBoxEmptyStrConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value == null) return false;
            if (string.IsNullOrEmpty(value.ToString())) return false;
            else {
                if (value.ToString() == string.Empty) {
                    return true;
                }
                else return false;
            }
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            if ((bool)value == true)
                return string.Empty;
            else
                return string.Empty;
        }
    }
}