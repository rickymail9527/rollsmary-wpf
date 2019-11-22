using System;
using System.Globalization;
using System.Windows;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    /// <summary>
    /// Inverse Boolean to visibility converter.
    /// </summary>
    public sealed class InverseVisibilityConverter : IValueConverter {

        /// <summary>
        /// Convert function
        /// </summary>
        /// <param name="value"> The value. </param>
        /// <param name="targetType"> The target type. </param>
        /// <param name="parameter"> The parameter. </param>
        /// <param name="culture"> The culture. </param>
        /// <returns> The <see cref="object"/>. </returns>
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            if (((Visibility)value) == Visibility.Collapsed) {
                return Visibility.Visible;
            }

            return Visibility.Collapsed;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            Visibility visibility = (Visibility)value;

            if (visibility == Visibility.Collapsed) {
                return Visibility.Visible;
            }

            return Visibility.Collapsed;
        }
    }
}