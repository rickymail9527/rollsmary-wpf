using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class CRMVoucherStatusConverter : IValueConverter {
        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value != null && value.ToString().Length > 0 && (value is char || value is string)) {
                char status = System.Convert.ToChar(value);
                switch (status) {
                    case 'N':
                        return RollsMary.Share.Resources.Lang.txtNotUsed;
                    case 'I':
                        return RollsMary.Share.Resources.Lang.txtUsed;
                    case 'C':
                        return RollsMary.Share.Resources.Lang.txtCancelled;
                }
            }
            return "";
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value is string && !string.IsNullOrEmpty(value.ToString())) {
                char status = System.Convert.ToChar(value);
                if (status.Equals(RollsMary.Share.Resources.Lang.txtNotUsed))
                    return 'N';
                else if (status.Equals(RollsMary.Share.Resources.Lang.txtUsed))
                    return 'I';
                else if (status.Equals(RollsMary.Share.Resources.Lang.txtCancelled))
                    return 'C';
            }
            return ' ';
        }
    }
}