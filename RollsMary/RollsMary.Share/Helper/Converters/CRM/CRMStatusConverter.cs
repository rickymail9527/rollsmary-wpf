using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class CRMStatusConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value != null && value.ToString().Length > 0 && (value is char || value is string)) {
                char status = System.Convert.ToChar(value);
                switch (status) {
                    //Suspend
                    case 'S':
                    case 'T':
                        return RollsMary.Share.Resources.Lang.txtCRMSuspend;
                    //Activate
                    case 'A':
                    default:
                        return RollsMary.Share.Resources.Lang.txtCRMActivate;
                }
            }
            return "";
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value is string && !string.IsNullOrEmpty(value.ToString())) {
                string status = value.ToString();
                if (status.Equals(RollsMary.Share.Resources.Lang.txtCRMSuspend))
                    return 'S';
                else if (status.Equals(RollsMary.Share.Resources.Lang.txtCRMActivate))
                    return 'A';
                return 'T';
            }
            return ' ';
        }
    }
}