using System;
using System.Globalization;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {
    public class CRMDateTimeOperationConverter : IValueConverter {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            DateTime? dt = (DateTime?)value;

            int offset = 0;
            int.TryParse(parameter?.ToString(), out offset);
            return dt == null ? default(DateTime?) : dt.GetValueOrDefault().AddDays(offset);
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            throw new NotSupportedException();
        }
    }
}
