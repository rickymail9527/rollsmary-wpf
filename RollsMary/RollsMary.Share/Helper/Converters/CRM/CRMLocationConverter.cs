using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Windows.Data;
using System.Linq;

namespace RollsMary.Share.Helper.Converters {

    public class CRMLocationConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value != null && value.ToString().Trim().Length > 0 && value is string) {
                return Share.Global.OptionLst.CRMCountryLst.Countries.Single(v => v.wCountryCode.Equals(value.ToString())).wCName;
            }
            return string.Empty;
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value is string && !string.IsNullOrEmpty(value.ToString())) {
                return Share.Global.OptionLst.CRMCountryLst.Countries.Single(v => v.wCName.Equals(value.ToString())).wCountryCode;
            }
            return string.Empty;
        }
    }
}