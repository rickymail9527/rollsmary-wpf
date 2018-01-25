using RollsMary.Share.Global.Constants;
using System;
using System.Globalization;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class AmountWordConvertorDec : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value == null) return "";
            try {
                //return AcsUtils.ConvertSum(((decimal)((double)value)).ToString(ConstantString.STR_AMT_ZEROFOUR_FORMAT));
                return RollsMary.Share.Global.Func.ConvertSum(((decimal)value).ToString(ConstantString.STR_AMT_ZEROFOUR_FORMAT));
            }
            catch { return ""; }
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            return value;
        }
    }
}