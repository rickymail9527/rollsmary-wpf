using RollsMary.Share.Resources;
using System;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public sealed class ZeroOneToBoolConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            bool retValue;
            switch ((value ?? "").ToString()) {
                case "1":
                    retValue = true;
                    break;

                case "0":
                default:
                    retValue = false;
                    break;
            }
            return retValue;
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            return value;
        }
    }
}