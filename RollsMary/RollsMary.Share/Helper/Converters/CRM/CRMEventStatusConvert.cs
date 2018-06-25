using System;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters.CRM {
    public class CRMEventStatusConvert : IValueConverter {
        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value != null && value.ToString().Length > 0 && (value is char || value is string)) {
                char status = System.Convert.ToChar(value);
                switch (status) {
                    case 'Y':
                        return RollsMary.Share.Resources.Lang.txtHandled;
                    case 'N':
                    default:
                        return RollsMary.Share.Resources.Lang.txtFollowCase;
                }
            }
            return RollsMary.Share.Resources.Lang.txtFollowCase;
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value is string && !string.IsNullOrEmpty(value.ToString())) {
                string status = value.ToString();
                if (status.Equals(RollsMary.Share.Resources.Lang.txtHandled))
                    return 'Y';
                else if (status.Equals(RollsMary.Share.Resources.Lang.txtFollowCase))
                    return 'N';
                return 'N';
            }
            return 'N';
        }
    }
}
