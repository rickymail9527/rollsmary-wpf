using System;
using System.Globalization;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public sealed class Amount100MConvertor : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value == null) return "";
            try {
                if (value is decimal) {
                    return ((decimal)value) / 100000000;
                }
                else
                    return (double)value / 100000000.0;
            }
            catch (Exception e) {
                return "";
            }
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value == null) return (decimal)0;
            try {
                return decimal.Parse(value.ToString()) * 100000000;
                //if (value is decimal) {
                //    return (decimal)value * 10000;
                //}
                //else
                //    return (double)value * 10000.0;
            }
            catch (Exception e) {
                return "";
            }
        }
    }
}