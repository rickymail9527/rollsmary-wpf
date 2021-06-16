using RollsMary.Share.Resources;
using System;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public sealed class CRMZeroOneToYesNoConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            string retValue = "";
            switch ((value ?? "").ToString()) {
                case "1":
                    retValue = Lang.global_txtYes;
                    break;

                case "0":
                default:
                    retValue = Lang.global_txtNo;
                    break;
            }
            return retValue;
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            return value;
        }
    }
}