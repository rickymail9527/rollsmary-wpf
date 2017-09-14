using System;
using System.Globalization;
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
            if (!(bool)value) {
                return true;
            }
            else
                return false;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            if (!(bool)value) {
                return true;
            }
            else
                return false;
        }
    }
}