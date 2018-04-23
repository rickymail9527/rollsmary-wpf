using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Globalization;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class AmountWordPartialConvertor : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value == null) return "";
            if (parameter == null) return "";

            double _value = 0;
            double _getValue = 0;

            if (!Double.TryParse(value.ToString(), out _value))
                return "";
            if (!Double.TryParse(parameter.ToString(), out _getValue))
                return "";

            string _rtn = "";

            try {
                if (_getValue == 1) {
                    _value = _value % 100;
                    if (_value == 0)
                        return "";
                    _rtn = Func.ConvertSum(((decimal)((double)_value % 100)).ToString(ConstantString.STR_AMT_ZEROFOUR_FORMAT));
                }
                else if (_getValue == 100) {
                    _value = _value - (((int)_value / 1000) * 1000) - (_value % 100);
                    if (_value == 0)
                        return "";
                    _rtn = Func.ConvertSum(((decimal)((double)_value)).ToString(ConstantString.STR_AMT_ZEROFOUR_FORMAT));
                }
                else if (_getValue == 1000) {
                    _value = _value - (((int)_value / 10000) * 10000) - (_value % 1000);
                    if (_value == 0)
                        return "";
                    _rtn = Func.ConvertSum(((decimal)((double)_value)).ToString(ConstantString.STR_AMT_ZEROFOUR_FORMAT));
                }
                else if (_getValue == 10000) {
                    _value = _value - (_value % 10000);
                    if (_value == 0)
                        return "";
                    _rtn = Func.ConvertSum(((decimal)((double)_value)).ToString(ConstantString.STR_AMT_ZEROFOUR_FORMAT));
                }

                if (_getValue == 10000)
                    return _rtn.Replace(Lang.tenk, "").Replace(Lang.dollarWhole, "").Replace(Lang.dollar, "").Replace(Lang.whole, "");

                return _rtn.Replace(Lang.tenk, "").Replace(Lang.thousand, "").Replace(Lang.hundred, "").Replace(Lang.ten, "").Replace(Lang.zero, "").Replace(Lang.dollarWhole, "").Replace(Lang.dollar, "").Replace(Lang.whole, "");
            }
            catch { return ""; }
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            return value;
        }
    }
}