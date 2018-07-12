using System;
using System.Globalization;
using System.Windows.Data;
namespace RollsMary.Share.Helper.Converters {
    public sealed class Amount10kConvertorNoShowZero : IValueConverter {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value == null) return "";
            try {
                if (value is decimal) {
                    if ((decimal)value == 0) {
                        return "";
                    }
                    return ((decimal)value) / 10000;
                }
                else {
                    if ((double)value == 0) {
                        return "";
                    }
                    return (double)value / 10000.0;
                }
            }
            catch (Exception) {
                return "";
            }
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value == null) return (decimal)0;
            try {
                return decimal.Parse(value.ToString()) * 10000;
                //if (value is decimal) {
                //    return (decimal)value * 10000;
                //}
                //else
                //    return (double)value * 10000.0;
            }
            catch (Exception) {
                return "";
            }
        }
    }
}
