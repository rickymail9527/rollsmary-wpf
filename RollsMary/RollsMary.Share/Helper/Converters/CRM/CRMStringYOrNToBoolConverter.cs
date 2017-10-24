using System;
using System.Globalization;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {
    public sealed class CRMStringYOrNToBoolConverter : IValueConverter {
        /// <summary>
        /// Convert function
        /// </summary>
        /// <param name="value">The value produced by the binding source.</param>
        /// <param name="targetType">The type of the binding target property</param>
        /// <param name="parameter">The converter parameter to use</param>
        /// <param name="culture">The culture to use in the converter</param>
        /// <returns></returns>
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            if (((string)(parameter ?? "").ToString() == "GeneralRadioButtonItem" || (string)(parameter ?? "").ToString() == "GeneralCheckBoxItem") 
                && ((string)(value ?? "").ToString() == "Y")) {
                return true;
            } else if (((string)(parameter ?? "").ToString() == "RadioButtonwithTextBlockItem" || (string)(parameter ?? "").ToString() == "CheckBoxwithTextBlockTemplate") 
                && (value != null) && ((string)(value ?? "").ToString() != "")) {
                return true;
            }

            return false;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            try {
                // In order to hide the value of RadioButtonwithTextBlockItem, the value will be passed in one byte of character space which represents 'Y'
                if (((string)(parameter ?? "").ToString() == "GeneralRadioButtonItem" || (string)(parameter ?? "").ToString() == "GeneralCheckBoxItem") 
                    && ((bool)(value))) {
                    return "Y";                                   
                } else if (((string)(parameter ?? "").ToString() == "RadioButtonwithTextBlockItem" || (string)(parameter ?? "").ToString() == "CheckBoxwithTextBlockTemplate")
                    && (value != null) && ((bool)(value))) {
                    return "　";
                }
            } catch (Exception ex) {
                throw ex;
            }

            return "";
        }
    }
}
