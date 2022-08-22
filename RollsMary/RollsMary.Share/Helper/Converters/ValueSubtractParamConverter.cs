using System;
using System.Globalization;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {
    public class ValueSubtractParamConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value == null || parameter == null) return value;
            try {
                if (value is decimal) {
                    decimal _paramValue = 0;
                    try {
                        _paramValue = decimal.Parse(parameter.ToString());
                    }
                    finally { }

                    return (decimal)value - _paramValue;
                }
                else {
                    double _paramValue = 0;
                    try {
                        _paramValue = double.Parse(parameter.ToString());
                    }
                    finally { }

                    return (double)value - _paramValue;
                }
            }
            catch { return value; }
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            throw new Exception();
        }
    }
}