using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class CRMSMSOptionConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value != null) {
                string _option = value.ToString().Trim();
                switch (_option) {
                    //Push SMS
                    case "P": return "Push SMS";
                    //SMS
                    default:
                    case "S": return "SMS";
                }
            }
            return "";
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value != null) {
                string _option = value.ToString().Trim();
                switch (_option) {
                    //Push SMS
                    case "Push SMS": return "P";
                    //SMS
                    default:
                    case "SMS": return "S";
                }

            }
            return "";
        }
    }
}