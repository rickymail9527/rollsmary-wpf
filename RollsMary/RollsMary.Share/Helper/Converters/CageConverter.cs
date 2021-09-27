using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {
    public sealed class CageConverter : IValueConverter {
        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            string _str = "";
            List<CageOption> _optionLst = parameter as List<CageOption>;
            if (_optionLst != null && value != null) {
                _str = value.ToString();
                foreach (Option _opt in _optionLst) {
                    if (_opt.Key == _str) return _opt.Title;
                }
            }
            return "";
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            return value;
        }
    }
}
