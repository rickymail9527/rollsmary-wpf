using System;
using System.Globalization;
using System.Windows;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public sealed class CRMVoucherStatusIsDisableConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value != null && value.ToString().Length > 0 && (value is char || value is string)) {
                char status = System.Convert.ToChar(value);
                switch (status) {
                    case 'N': //Not Used
                        return true;
                    case 'C': //Cancelled                   
                        return false;
                    case 'I': //Used
                        return false;
                    
                    case 'U': //Used
                    case 'T': //Terminated
                        return false;                                            
                }
            }
            return false;
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            bool _isEnabled = (bool)value;
            if (_isEnabled) {
                return "A";
            } else {
                return "U";
            }
        }
    }
}