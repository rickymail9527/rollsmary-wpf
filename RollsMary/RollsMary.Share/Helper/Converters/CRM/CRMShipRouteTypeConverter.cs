using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class CRMShipRouteTypeConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value != null && value.ToString().Length > 0 && value is string) {
                string status = (string)value;
                switch (status) {
                    //Single Way
                    case "S":
                        return RollsMary.Share.Resources.Lang.txtSingleWay;
                    //Round Trip
                    case "R":
                    default:
                        return RollsMary.Share.Resources.Lang.txtRoundTrip;
                }
            }
            return "";
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value is string && !string.IsNullOrEmpty(value.ToString())) {
                string status = value.ToString();
                if (status.Equals(RollsMary.Share.Resources.Lang.txtSingleWay))
                    return "S";
                else if (status.Equals(RollsMary.Share.Resources.Lang.txtRoundTrip))
                    return "R";
            }
            return "";
        }
    }
}