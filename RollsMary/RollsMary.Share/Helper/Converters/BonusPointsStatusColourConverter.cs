using System;
using System.Windows.Data;
using System.Windows.Media;

namespace RollsMary.Share.Helper.Converters {
    public class BonusPointsStatusColourConverter : IValueConverter {
        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value != null) {
                string propertyValue = value.ToString();

                switch (propertyValue) {
                    case "A":
                        return new SolidColorBrush(Colors.LightGray);
                    case "C":
                        return new SolidColorBrush(Colors.Yellow);
                    case "R":
                        return new SolidColorBrush(Colors.LightGray);
                    case "N":
                    default:
                        return new SolidColorBrush(Colors.White);
                }

            }
            else {
                return new SolidColorBrush(Colors.White);
            }
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            return value;
        }
    }
}
