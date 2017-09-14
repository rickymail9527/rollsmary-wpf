using System;
using System.Globalization;
using System.Windows;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    /// <summary>
    /// Boolean to visibility converter
    /// </summary>
    public sealed class ParamNotMatchToVisibilityConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            if ((value ?? "").ToString().ToLower() == (parameter ?? "").ToString().ToLower()) {
                return Visibility.Collapsed;
            }

            return Visibility.Visible;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            throw new NotImplementedException();
        }
    }
}