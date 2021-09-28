using System;
using System.Windows.Data;
using System.Windows.Media;

namespace RollsMary.Share.Helper.Converters {

    /// <summary>
    /// Boolean to visibility converter
    /// </summary>
    public sealed class ShiftColourConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value != null) {
                string propertyValue = value.ToString();

                //if (propertyValue == "1")
                //    return new SolidColorBrush(Colors.Yellow);
                //else if (propertyValue == "2")
                //    return new SolidColorBrush(Colors.Orange);
                if (propertyValue == "3")
                    return new SolidColorBrush(Colors.Cyan);
                else
                    return new SolidColorBrush(Colors.Black);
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