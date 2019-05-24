using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class CRMFerryClassConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value != null && value.ToString().Length > 0 && (value is char || value is string)) {
                string status = System.Convert.ToString(value);
                switch (status) {
                    case "01": // Economy
                        return RollsMary.Share.Resources.Lang.txtEconomy;
                    case "02": // Super
                        return RollsMary.Share.Resources.Lang.txtSuper;
                    case "03": //Premier Grand Class
                        return RollsMary.Share.Resources.Lang.txtPremierGrandClass;
                    case "04": //VIP Cabin (4 seats)
                        return RollsMary.Share.Resources.Lang.txtVIPCabin4Seats;
                    case "05": //VIP Cabin (6 seats)
                        return RollsMary.Share.Resources.Lang.txtVIPCabin6Seats;
                    case "06": //VIP Cabin (8/10 seats)
                        return RollsMary.Share.Resources.Lang.txtVIPCabin8Or10Seats;
                    case "07": //VIP Cabin (16 seats)
                        return RollsMary.Share.Resources.Lang.txtVIPCabin16Seats;
                    case "08": //Premier VIP Cabin (4 seats)
                        return RollsMary.Share.Resources.Lang.txtPremierVIPCabin4Seats;
                }
            }
            return "";
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value is string && !string.IsNullOrEmpty(value.ToString())) {
                string status = value.ToString();
                if (status.Equals(RollsMary.Share.Resources.Lang.txtEconomy))
                    return "01";
                else if (status.Equals(RollsMary.Share.Resources.Lang.txtSuper))
                    return "02";
                else if (status.Equals(RollsMary.Share.Resources.Lang.txtPremierGrandClass))
                    return "03";
                else if (status.Equals(RollsMary.Share.Resources.Lang.txtVIPCabin4Seats))
                    return "04";
                else if (status.Equals(RollsMary.Share.Resources.Lang.txtVIPCabin6Seats))
                    return "05";
                else if (status.Equals(RollsMary.Share.Resources.Lang.txtVIPCabin8Or10Seats))
                    return "06";
                else if (status.Equals(RollsMary.Share.Resources.Lang.txtVIPCabin16Seats))
                    return "07";
                else if (status.Equals(RollsMary.Share.Resources.Lang.txtPremierVIPCabin4Seats))
                    return "08";

            }
            return ' ';
        }
    }
}