using System;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class CRMDateTimeConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value != null) {

                DateTime dt = (DateTime)value;
                return dt.ToString(Global.Constants.ConstantString.STR_DATEMINUTE);
            }
            return null;
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            return DateTime.Parse(value.ToString());
        }
    }
}