using System;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class CRMIssuedLocationConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value != null && value.ToString().Length > 0 && (value is char || value is string)) {
                char status = System.Convert.ToChar(value);
                switch (status) {
                    case '1': // Local
                        return RollsMary.Share.Resources.Lang.txtLocal;
                    //Activate
                    case '2': //Hong Kong Service Department                    
                        return RollsMary.Share.Resources.Lang.txtHongKongServiceDpt;
                }
            }
            return "";
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value is string && !string.IsNullOrEmpty(value.ToString())) {
                string status = value.ToString();
                if (status.Equals(RollsMary.Share.Resources.Lang.txtLocal))
                    return '1';
                else if (status.Equals(RollsMary.Share.Resources.Lang.txtHongKongServiceDpt))
                    return '2';
            }
            return ' ';
        }
    }
}