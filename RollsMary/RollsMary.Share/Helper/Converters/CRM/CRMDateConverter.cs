using System;
using System.Globalization;
using System.Threading;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class CRMDateConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            CultureInfo ci = CultureInfo.CreateSpecificCulture(CultureInfo.CurrentCulture.Name);
            ci.DateTimeFormat.ShortDatePattern = RollsMary.Share.Global.Constants.ConstantString.STR_DATE;
            Thread.CurrentThread.CurrentCulture = ci;
            DateTime dt;

            if (!DateTime.TryParse((value ?? "").ToString(), out dt)) { return string.Empty; }

            ///DateTime dt = (DateTime)value;
            // Show empty string if date is min and max date of the DateTime data type.
            if (dt == System.Data.SqlTypes.SqlDateTime.MaxValue.Value.Date || dt == System.Data.SqlTypes.SqlDateTime.MinValue.Value.Date || dt == DateTime.MaxValue || dt == DateTime.MinValue) {
                return string.Empty;
            }

            if (parameter != null) {
                return dt.ToString(parameter.ToString());
            } else {
                return dt.ToString("yyyy/MM/dd");
            }
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value != null)
                return DateTime.Parse(value.ToString());
            return DateTime.MinValue;
        }
    }
}