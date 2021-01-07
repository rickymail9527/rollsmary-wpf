using System;
using System.Windows.Data;
using System.Windows.Media;

namespace RollsMary.Share.Helper.Converters {

    public class SettleSetStatusColourConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value != null) {
                string propertyValue = value.ToString();
                if (propertyValue == "C")
                    return new SolidColorBrush(Colors.Black);
                //else if (propertyValue == "OC" || propertyValue == "CC") //Change
                //    return new SolidColorBrush(Colors.Green);
                else
                    return new SolidColorBrush(Colors.Red);
            }
            else {
                return new SolidColorBrush(Colors.Black);
            }
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            return value;
        }
    }
}