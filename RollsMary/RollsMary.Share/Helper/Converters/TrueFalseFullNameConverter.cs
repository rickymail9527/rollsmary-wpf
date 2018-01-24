using System;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    /// <summary>
    /// True/False to FullName converter
    /// </summary>
    public sealed class TrueFalseFullNameConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            string retValue = "";
            string _value = string.Empty;
            if (value != null) {
                _value = (value is char) ? value.ToString() : (string)value;
            }
            switch (_value) {
                case "Y":
                    retValue = "True";
                    break;

                case "N":
                default:
                    retValue = "False";
                    break;
            }
            return retValue;
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            string retValue = "";
            switch ((string)value) {
                case "True":
                    retValue = "Y";
                    break;

                case "False":
                default:
                    retValue = "N";
                    break;
            }
            return retValue;

            //bool _yes = (bool)value;
            //return (_yes) ? "Y" : "N";
        }
    }
}