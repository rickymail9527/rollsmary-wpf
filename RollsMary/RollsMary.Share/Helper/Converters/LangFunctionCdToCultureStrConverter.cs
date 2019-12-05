using RollsMary.Share.Global;
using System;
using System.Globalization;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class LangFunctionCdToCultureStrConverter : IValueConverter {

        /// <summary>
        /// Convert function
        /// </summary>
        /// <param name="value"> The value. </param>
        /// <param name="targetType"> The target type. </param>
        /// <param name="parameter"> The parameter. </param>
        /// <param name="culture"> The culture. </param>
        /// <returns> The <see cref="object"/>. </returns>
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            if (string.IsNullOrEmpty(value as string)) return value;
            string _langStr = Func.GetFunctionCodeLang(value.ToString());
            return _langStr;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            throw new NotImplementedException();
        }
    }
}