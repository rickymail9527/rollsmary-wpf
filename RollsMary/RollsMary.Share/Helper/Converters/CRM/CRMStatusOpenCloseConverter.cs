using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class CRMStatusOpenCloseConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value != null && value.ToString().Length > 0 && value is char) {
                char status = (char)value;
                switch (status) {
                    //Close
                    case 'C':
                        return RollsMary.Share.Resources.Lang.txtCRMClosed;
                    //Open
                    case 'O':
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
                    return 'C';
                else if (status.Equals(RollsMary.Share.Resources.Lang.txtCRMActivate))
                    return 'O';
            }
            return ' ';
        }
    }
}