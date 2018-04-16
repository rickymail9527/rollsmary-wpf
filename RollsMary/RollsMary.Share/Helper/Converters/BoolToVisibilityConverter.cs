using System;
using System.Globalization;
using System.Windows;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    /// <summary>
    /// Boolean to visibility converter
    /// </summary>
    public sealed class BoolToVisibilityConverter : IValueConverter {

        /// <summary>
        /// Convert function
        /// </summary>
        /// <param name="value"> The value. </param>
        /// <param name="targetType"> The target type. </param>
        /// <param name="parameter"> The parameter. </param>
        /// <param name="culture"> The culture. </param>
        /// <returns> The <see cref="object"/>. </returns>
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value == null || string.IsNullOrEmpty(value.ToString())) return Visibility.Collapsed;

            if (value is bool) {
                if ((bool)value) {
                    return Visibility.Visible;
                } else {
                    return Visibility.Collapsed;
                }
            } else if (value is string || value is char) {
                if (value is string && parameter != null && parameter.ToString() == "HideEmptyOrNullStr") { //2017-10-11 HideEmptyOrNullStrConvert合并之后的要加上这个判断
                    return Visibility.Visible;
                }

                switch ((value ?? "").ToString().ToUpperInvariant()) {
                    case "Y":
                        return Visibility.Visible;

                    case "N":
                    default:
                        return Visibility.Collapsed;
                }
            } else {
                return Visibility.Visible;
            }

        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            var _visibility = (Visibility)value;

            if (targetType == typeof(bool)) {
                return _visibility == Visibility.Visible;
            } else if (targetType == typeof(char)) {
                if (_visibility == Visibility.Visible)
                    return 'Y';
                else
                    return 'N';
            } else if (targetType == typeof(string)) {
                if (_visibility == Visibility.Visible)
                    return "Y";
                else
                    return "N";
            } else {
                return DependencyProperty.UnsetValue;
            }
        }
    }
}