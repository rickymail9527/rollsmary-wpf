using System.Globalization;
using System.Windows.Data;

namespace System.Windows.Controls {
    class IndentConverter : IMultiValueConverter {
        public object Convert(object[] values, Type targetType, object parameter, CultureInfo culture) {
            if ((values?.Length ?? 0) == 2) {
                return (double)values[0] * (int)values[1];
            }

            return 0;
        }

        public object[] ConvertBack(object value, Type[] targetTypes, object parameter, CultureInfo culture) {
            throw new NotSupportedException();
        }
    }
}
