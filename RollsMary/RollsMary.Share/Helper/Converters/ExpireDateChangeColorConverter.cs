using System;
using System.Globalization;
using System.Windows;
using System.Windows.Data;
using System.Windows.Media;

namespace RollsMary.Share.Helper.Converters {

    public class ExpireDateChangeColorConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            DateTime bindingDate;
            if (!DateTime.TryParse((value ?? "").ToString(), out bindingDate)) { return string.Empty; }

            if (bindingDate != null) {
                if (bindingDate < DateTime.UtcNow.AddHours(8).Date)
                    return new SolidColorBrush(Color.FromArgb(255, 255, 000, 000));
            }

            return new SolidColorBrush(Color.FromArgb(150, 000, 000, 000));
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            return value;
        }
    }
}