using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class CRMBookingIsDisableStatusConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value != null && value.ToString().Length > 0 && (value is char || value is string)) {
                string status = value.ToString();
                switch (status) {
                    //Cancelled
                    case "CL":
                    case "RF":
                        return false;
                    case "T":
                        return false;
                    case "U":
                        return false;
                    case "N":
                        return false;
                    case "P":
                        return true;
                    case "A":
                        return true;
                    case "I":
                        return true;

                    default:
                        return false;
                }
            }
            return true;
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            bool _isEnabled = (bool)value;
            if (_isEnabled) {
                return true;
            } else {
                return false;
            }
        }
    }
}