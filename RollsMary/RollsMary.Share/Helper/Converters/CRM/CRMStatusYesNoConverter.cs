using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class CRMStatusYesNoConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value != null && value.ToString().Length > 0 && value is char) {
                char status = (char)value;
                switch (status) {
                    //No
                    case 'N':
                        return RollsMary.Share.Resources.Lang.txtStatusNo;
                    //Yes
                    case 'Y':
                    default:
                        return RollsMary.Share.Resources.Lang.txtStatusYes;
                }
            }
            return "";
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value is string && !string.IsNullOrEmpty(value.ToString())) {
                string status = value.ToString();
                if (status.Equals(RollsMary.Share.Resources.Lang.txtStatusNo))
                    return 'N';
                else if (status.Equals(RollsMary.Share.Resources.Lang.txtStatusYes))
                    return 'Y';
            }
            return ' ';
        }
    }
}