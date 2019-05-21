using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using System;
using System.Globalization;
using System.Linq;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {
    public class ExpCategoryConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            string _expCategoryTitle = "";

            if (value != null && ExpCategoryOptLst.Options != null && ExpCategoryOptLst.Options.Count() > 0) {
                if (ExpCategoryOptLst.Options.SingleOrDefault(x => x.Key == value.ToString()) != null) {
                    _expCategoryTitle = ExpCategoryOptLst.Options.SingleOrDefault(x => x.Key == value.ToString()).Title;
                } else {
                    _expCategoryTitle = value.ToString();
                }
            }

            return _expCategoryTitle;
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value == null) return "";
            return (value is string) ? value : ((Option)value).Key;
        }
    }
}
