using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class CRMBookingStatusConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value != null && value.ToString().Length > 0 && value is string) {
                string status = (string)value;
                switch (status) {
                    //Cancelled
                    case "CL":
                        return RollsMary.Share.Resources.Lang.wCancelled;
                    //Refunded
                    case "RF":
                        return RollsMary.Share.Resources.Lang.wRefunded;
                    //Unqualified                  
                    case "U":
                    case "UQ":
                        return RollsMary.Share.Resources.Lang.wUnqualified;
                    //InProgress            
                    case "P":
                        return RollsMary.Share.Resources.Lang.wInProgress;
                    //Completed        
                    case "C":
                        return RollsMary.Share.Resources.Lang.wCompleted;
                    default:
                        return RollsMary.Share.Resources.Lang.wInProgress;
                }
            }
            return "";
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value is string && !string.IsNullOrEmpty(value.ToString())) {
                string status = value.ToString();
                if (status.Equals(RollsMary.Share.Resources.Lang.wInProgress))
                    return "P";
                else if (status.Equals(RollsMary.Share.Resources.Lang.wCompleted))
                    return "C";
                else if (status.Equals(RollsMary.Share.Resources.Lang.wUnqualified))
                    return "U";
                else if (status.Equals(RollsMary.Share.Resources.Lang.wRefunded))
                    return "R";
                else if (status.Equals(RollsMary.Share.Resources.Lang.wCancelled))
                    return "CL";              
            }
            return ' ';
        }
    }
}