using System;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class CRMStatusIsDisable : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value != null && value.ToString().Length > 0 && (value is char || value is string)) {
                string status = value.ToString();
                switch (status) {
                    //Activate
                    case "A":
                    case "P":
                    case "C":
                        return true;
                    //Terminate
                    case "T":
                    case "DL":
                    default:
                        return false;
                }
            }
            return false;
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            bool _isEnabled = (bool)value;
            if (_isEnabled){
                return "A";
            }else {
                return "T";
            }
        }
    }
}