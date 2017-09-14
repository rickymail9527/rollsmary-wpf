using System;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class StatusSymbolConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value != null) {
                char propertyValue = (char)value;
                if (propertyValue == 'C')
                    return "*";
                else
                    return "";
            }
            else {
                return "";
            }
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            return value;
        }
    }
}