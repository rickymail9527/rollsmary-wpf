using System;
using System.Globalization;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {
    /// <summary>
    /// 合併Amount10kConvertor,Amount10kConvertorNoShowZero,Amount100MConvertor
    /// </summary>
    public sealed class AmountConvertor : IValueConverter {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value == null) return "";
            int amt = 10000;
            bool isHideZero = false;
            int decimalPlace = 0;
            if (parameter != null) {
                switch (parameter.ToString().ToUpperInvariant()) {
                    case "K":
                        amt = 10000;
                        isHideZero = false;
                        break;
                    case "M":
                        amt = 100000000;
                        isHideZero = false;
                        break;
                    case "K0":
                        amt = 10000;
                        isHideZero = true;
                        break;
                    case "M4":
                        amt = 100000000;
                        isHideZero = false;
                        decimalPlace = 4;
                        break;
                    default:
                        amt = 10000;
                        isHideZero = false;
                        break;
                }
            }
            try {
                if (value is decimal) {
                    if (isHideZero && (decimal)value == 0) {
                        return "";
                    }
                    if (decimalPlace <= 0) {
                        return ((decimal)value) / amt;
                    } else {
                        return Math.Round((decimal)value / amt, decimalPlace);
                    }

                } else {
                    if (isHideZero && (decimal)value == 0) {
                        return "";
                    }
                    return (double)value / ((double)amt);
                }

            } catch (Exception) {
                return "";
            }
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            int amt = 10000;
            if (parameter != null) {
                switch (parameter.ToString().ToUpperInvariant()) {
                    case "K":
                        amt = 10000;
                        break;
                    case "M":
                        amt = 100000000;
                        break;
                    default:
                        amt = 10000;
                        break;
                }
            }
            if (value == null) return (decimal)0;
            try {
                return decimal.Parse(value.ToString()) * amt;
            } catch (Exception) {
                return "";
            }
        }
    }
}