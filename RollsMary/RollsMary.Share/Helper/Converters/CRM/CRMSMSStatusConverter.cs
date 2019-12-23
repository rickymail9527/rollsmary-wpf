using System;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class CRMSMSStatusConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value != null && value.ToString().Length > 0 && (value is string)) {
                string status = value.ToString();
                switch (status) {
                    case "O":
                        return RollsMary.Share.Resources.Lang.txtSMSStatus_O;
                    case "T":
                        return RollsMary.Share.Resources.Lang.txtSMSStatus_T;
                    case "F":
                        return RollsMary.Share.Resources.Lang.txtSMSStatus_F;
                    case "C1":
                        return RollsMary.Share.Resources.Lang.txtSMSStatus_C1;
                    case "A1":
                        return RollsMary.Share.Resources.Lang.txtSMSStatus_A1;
                    case "R":
                        return RollsMary.Share.Resources.Lang.txtRequestNotSend;
                    case "N":
                        return RollsMary.Share.Resources.Lang.txtNotSend;
                }
            }
            return "";
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value is string && !string.IsNullOrEmpty(value.ToString())) {
                string status = value.ToString();
                if (status.Equals(RollsMary.Share.Resources.Lang.txtSMSStatus_O))
                    return "O";
                else if (status.Equals(RollsMary.Share.Resources.Lang.txtSMSStatus_T))
                    return "T";
                else if (status.Equals(RollsMary.Share.Resources.Lang.txtSMSStatus_T))
                    return "F";
                else if (status.Equals(RollsMary.Share.Resources.Lang.txtSMSStatus_F))
                    return "C1";
                else if (status.Equals(RollsMary.Share.Resources.Lang.txtSMSStatus_C1))
                    return "A1";
                else if (status.Equals(RollsMary.Share.Resources.Lang.txtSMSStatus_A1))
                    return "R";
                else if (status.Equals(RollsMary.Share.Resources.Lang.txtRequestNotSend))
                    return "N";
            }
            return ' ';
        }
    }
}