using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System;
using System.Globalization;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class AmountWordConvertor : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value == null) return "";
            try {
                if (value is double) {
                    return Func.ConvertSum(((double)value).ToString(ConstantString.STR_AMT_ZEROFOUR_FORMAT));
                }
                else if (value is decimal) {
                    return Func.ConvertSum(((decimal)value).ToString(ConstantString.STR_AMT_ZEROFOUR_FORMAT));
                }
                else return "";
                //return AcsUtils.ConvertSum(((decimal)((double)value)).ToString(ConstantString.STR_AMT_ZEROFOUR_FORMAT));
            }
            catch { return ""; }
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            return value;
        }
    }
}