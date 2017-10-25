using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class CRMTickStatusConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value != null && value.ToString().Length > 0 && value is char) {
                char status = (char)value;
                switch (status) {
                    //Terminate
                    case 'T':
                        return RollsMary.Share.Resources.Lang.txtCRMSuspend;
                    //Settled  = Used
                    case 'S':
                        return RollsMary.Share.Resources.Lang.txtUsed;
                    //Active = not in used
                    case 'A':
                    default:
                        return RollsMary.Share.Resources.Lang.txtShowNotUsed;
                }
            }
            return "";
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value is string && !string.IsNullOrEmpty(value.ToString())) {
                string status = value.ToString();
                if (status.Equals(RollsMary.Share.Resources.Lang.txtCRMSuspend))
                    return 'T';
                else if (status.Equals(RollsMary.Share.Resources.Lang.txtShowNotUsed))
                    return 'A';
                else if (status.Equals(RollsMary.Share.Resources.Lang.txtUsed))
                    return 'S';
            }
            return ' ';
        }
    }
}