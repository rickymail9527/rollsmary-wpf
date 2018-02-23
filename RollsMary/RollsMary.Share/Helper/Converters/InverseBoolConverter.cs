using System;
using System.Globalization;
using System.Windows;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    /// <summary>
    /// Inverse Boolean to visibility converter.
    /// </summary>
    public sealed class InverseBoolConverter : IValueConverter {

        /// <summary>
        /// Convert function
        /// </summary>
        /// <param name="value"> The value. </param>
        /// <param name="targetType"> The target type. </param>
        /// <param name="parameter"> The parameter. </param>
        /// <param name="culture"> The culture. </param>
        /// <returns> The <see cref="object"/>. </returns>
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value == null) return false;

            if (value is bool) {
                if (!(bool)value) {
                    return true;
                } else {
                    return false;
                }
            } else if (value is string || value is char) {
                switch ((value ?? "").ToString().ToUpperInvariant()) {
                    case "N":
                        return true;
                    default:
                        return false;
                }
            } else {
                return false;
            }
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {

            if (targetType == typeof(bool)) {
                if (!(bool)value) {
                    return true;
                } else
                    return false;
            } else if (targetType == typeof(char)) {
                if (value == null) return 'Y';

                if ((bool)value) {
                    return 'N';
                } else {
                    return 'Y';
                }
            } else {
                return DependencyProperty.UnsetValue;
            }
        }
    }
}