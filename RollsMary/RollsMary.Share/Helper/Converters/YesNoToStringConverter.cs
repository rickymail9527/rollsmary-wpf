using RollsMary.Share.Resources;
using System;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public sealed class YesNoToStringConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            string retValue = "";
            switch ((value ?? "").ToString()) {
                case "Y":
                    retValue = Lang.global_txtYes;
                    break;

                case "N":
                    retValue = Lang.global_txtNo;
                    break;
                default:
                    retValue = "";
                    break;
            }
            return retValue;
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            return value;
        }
    }
}