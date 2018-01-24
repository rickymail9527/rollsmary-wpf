using System;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class CRMFerryTicketTypeConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value != null && value.ToString().Length > 0 && (value is char || value is string)) {
                char status = System.Convert.ToChar(value);
                switch (status) {
                    case '1': // Tickets from Suncity (with time marked)
                        return RollsMary.Share.Resources.Lang.txtTicketFromSuncity;
                    //Activate
                    case '2': //Tickets (with time marked)
                        return RollsMary.Share.Resources.Lang.txtTicketsWithMarked;
                    case '3': //Suncity Coupons
                        return RollsMary.Share.Resources.Lang.txtSuncityCoupons;
                    case '4': //Tickets from Lisboa
                        return RollsMary.Share.Resources.Lang.txtLisboba;
                }
            }
            return "";
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value is string && !string.IsNullOrEmpty(value.ToString())) {
                string status = value.ToString();
                if (status.Equals(RollsMary.Share.Resources.Lang.txtTicketFromSuncity))
                    return '1';
                else if (status.Equals(RollsMary.Share.Resources.Lang.txtTicketsWithMarked))
                    return '2';
                else if (status.Equals(RollsMary.Share.Resources.Lang.txtSuncityCoupons))
                    return '3';
                else if (status.Equals(RollsMary.Share.Resources.Lang.txtLisboba))
                    return '4';
            }
            return ' ';
        }
    }
}