using System;
using System.Globalization;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class GuidConverter : IValueConverter {

        //   if (value == null
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            string _guidCode = value.ToString().Substring(value.ToString().Length - 3);
            return !String.Equals(_guidCode, "STC");
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            return value;
        }
    }
}