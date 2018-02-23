using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class CRMFerryTicketStatusConverter : IValueConverter
    {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value != null && value.ToString().Length > 0 && (value is char || value is string)) {
                string status = System.Convert.ToString(value);
                switch (status) {
                    case "01": // Economy
                        return RollsMary.Share.Resources.Lang.txtAvailable;
                    case "02": // Super
                        return RollsMary.Share.Resources.Lang.txtDisabled;
                    case "03": //Premier Grand Class
                        return RollsMary.Share.Resources.Lang.txtCancelled;                   
                }
            }
            return "";
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value is string && !string.IsNullOrEmpty(value.ToString())) {
                string status = value.ToString();
                if (status.Equals(RollsMary.Share.Resources.Lang.txtAvailable))
                    return "01";
                else if (status.Equals(RollsMary.Share.Resources.Lang.txtDisabled))
                    return "02";
                else if (status.Equals(RollsMary.Share.Resources.Lang.txtCancelled))
                    return "03";                          
            }
            return ' ';
        }
    }
}