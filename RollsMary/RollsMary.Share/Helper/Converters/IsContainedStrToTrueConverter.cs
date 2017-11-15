using System;
using System.Globalization;
using System.Linq;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class IsContainedStrToTrueConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value == null || parameter == null) return false;
            if (parameter.ToString().Split(',').Contains(value.ToString())) return true;
            else return false;
        }

        //IOUPenaltyAdjDtlView -- wDisable_Permanent,wDisable_Current
        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            return ((bool)value) ? 1 : 0;
        }
    }
}