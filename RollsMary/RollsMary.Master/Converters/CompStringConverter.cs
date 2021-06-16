using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using System;
using System.Linq;
using System.Text;
using System.Windows.Data;

namespace RollsMary.Master.Converters {
    public sealed class CompStringConverter : IValueConverter {
        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (string.IsNullOrEmpty(value?.ToString())) return null;
            else {
                string[] comps = (value.ToString()).Split(',');
                StringBuilder sb = new StringBuilder();
                foreach (var comp in comps) {
                    Option opt = CompanyLst.Options.Where(e => e.Key == comp).FirstOrDefault();
                    if (opt != null) {
                        sb.Append(",");
                        sb.Append(opt.Title);
                    }
                }
                return sb.ToString().Trim(',');
            }
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            return value;
        }
    }
}
