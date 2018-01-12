using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {
    public sealed class CharYOrNToBoolConverter : IValueConverter {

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

            if (value.ToString() == "Y") {
                return true;
            } else {
                return false;
            }
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value == null) return 'N';

            if ((bool)value) {
                return 'Y';
            } else {
                return 'N';
            }
        }
    }
}
