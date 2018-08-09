using System;
using System.Globalization;
using System.Linq;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {
    [ValueConversion(typeof(bool[]), typeof(bool))]
    public class MultiBooleanConverter : IMultiValueConverter {
        public object Convert(object[] values, Type targetType, object parameter, CultureInfo culture) {
            bool result = false;
            if (values?.Any() == true && values.All(item => item.GetType().Equals(typeof(bool)))) {
                switch (parameter?.ToString()) {
                    case "OR":
                        result = values.Any(item => (bool)item);
                        break;
                    case "AND":
                        result = values.All(item => (bool)item);
                        break;
                    default:
                        result = false;
                        break;
                }
            }
            return result;
        }

        public object[] ConvertBack(object value, Type[] targetTypes, object parameter, CultureInfo culture) {
            throw new NotSupportedException();
        }
    }
}
