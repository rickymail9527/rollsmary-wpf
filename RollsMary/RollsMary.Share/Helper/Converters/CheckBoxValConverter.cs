using RollsMary.Share.Global.OptionLst;
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public sealed class CheckBoxValConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value == null) return false;
            if (string.IsNullOrEmpty(value.ToString())) return false;
            else {
                List<Models.Option> _Lst = parameter == null ? CheckBoxValLst.Options : ((List<Models.Option>)parameter);
                var _qry = _Lst.Where(q => q.Key == value.ToString().ToUpper().Trim());
                if (_qry.Count() > 0) {
                    Models.Option _status = _qry.First();
                    return Boolean.Parse(_status.Title);
                }
                else return false;
            }
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value is bool) {
                List<Models.Option> _Lst = parameter == null ? CheckBoxValLst.Options : ((List<Models.Option>)parameter);
                var _qry = _Lst.Where(q => q.Title.ToUpper() == value.ToString().ToUpper());
                if (_qry.Count() > 0) {
                    Models.Option _status = _qry.First();
                    return _status.Key;
                }
                else return false;
            }
            return value;
        }
    }
}