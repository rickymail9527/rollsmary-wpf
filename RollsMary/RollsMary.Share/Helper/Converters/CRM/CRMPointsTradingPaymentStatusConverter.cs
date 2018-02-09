using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Windows.Data;
using System.Linq;

namespace RollsMary.Share.Helper.Converters {

    public class CRMPointsTradingPaymentStatusConverter: IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value != null && value.ToString().Length > 0 && value is string) {
                    return Share.Global.OptionLst.CRMPointsTradingPaymentStatusOptLst.OptionsAll.Single(v => v.Key.Equals(value.ToString())).Title;
            }
            return "";
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value is string && !string.IsNullOrEmpty(value.ToString())) {
                return System.Convert.ToInt32(Share.Global.OptionLst.CRMPointsTradingPaymentStatusOptLst.OptionsAll.Single(v => v.Title.Equals(value.ToString())).Key);
            }
            return -1;
        }
    }
}