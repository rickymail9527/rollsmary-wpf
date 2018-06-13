using System;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class LookupConverter : IValueConverter {
        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value == null || parameter == null) return string.Empty;

            string _value = value.ToString().Trim();
            string _parameter = parameter.ToString().Trim();

            Models.mLookupModel result = Global.SysInfo.mLookup.Find(v => v.wCode.Equals(_value) && v.wType.Equals(_parameter));

            if (result != null)
                return result.wTitle;

            return string.Empty;
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value is string && !string.IsNullOrEmpty(value.ToString()) && parameter is string && !string.IsNullOrEmpty(parameter.ToString())) {
                Models.mLookupModel result = Share.Global.SysInfo.mLookup.Find(v => v.wTitle.Equals(value.ToString().Trim()) && v.wType.Equals(parameter));
                if (result != null)
                    return result.wCode;

            }
            return string.Empty;
        }
    }
}