using System;
using System.Linq;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class CRMContactTranStatusConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value != null && value.ToString().Length > 0) {
                if (!string.IsNullOrWhiteSpace(value.ToString())) {
                    var _q = Global.OptionLst.CRMContactTranStatusOptLst.Options.Where(v => v.Key.Equals(value.ToString()));
                    if (_q.Any())
                        return _q.Single(v => v.Key.Equals(value.ToString())).Title;
                    else
                        return "Missing: " + value;
                }
            }
            return "";
        }
        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (!string.IsNullOrEmpty(value.ToString())) {
                return System.Convert.ToInt32(Share.Global.OptionLst.CRMContactTranStatusOptLst.Options.Single(v => v.Title.Equals(value.ToString())).Key);
            }
            return "";
        }
    }
}