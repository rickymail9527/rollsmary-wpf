using System;
using System.Globalization;
using System.Windows.Data;
using System.Linq;

namespace RollsMary.Share.Helper.Converters {

    public class IsSysTranConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {

            if (value != null) {
                string _guidCode = value.ToString().Substring(value.ToString().Length - 3);
                return !new string[] { "STC", "CTC", "BTC", "RTC" }.Contains(_guidCode);
            } else {
                return false;
            }

        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            return value;
        }
    }
}