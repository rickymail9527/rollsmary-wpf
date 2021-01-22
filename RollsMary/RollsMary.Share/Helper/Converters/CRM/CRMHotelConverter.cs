using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Windows.Data;
using System.Linq;

namespace RollsMary.Share.Helper.Converters {

    public class CRMHotelConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value != null && value.ToString().Length > 0 && value is long) {
                long RowID = System.Convert.ToInt64(value);
                if (RowID > 0 && Global.OptionLst.HotelLst.Options.Count>0 && Global.OptionLst.HotelLst.Options.Where(x=>x.Key.Equals(RowID.ToString())).Count()>0)
                    return Share.Global.OptionLst.HotelLst.Options.Single(v => v.Key.Equals(RowID.ToString())).Title;
            }
            return "";
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value is string && !string.IsNullOrEmpty(value.ToString())) {
                string HotelName = value.ToString();
                return System.Convert.ToInt64(Share.Global.OptionLst.HotelLst.Options.Single(v => v.Title.Equals(HotelName)).Key);
            }
            return ' ';
        }
    }
}