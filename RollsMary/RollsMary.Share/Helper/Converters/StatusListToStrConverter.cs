using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Windows.Data;
using System.Linq;

namespace RollsMary.Share.Helper.Converters {
    /// <summary>
    /// 以逗號間隔開的Status轉爲Title
    /// e.g. B,COMM,CREDIT ->  B數，***,***
    /// </summary>
    public class StatusListToStrConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            string _statusStr = string.Empty;
            string[] _statusList = null;
            List<Option> _optionLst = parameter as List<Option>;
            if (_optionLst != null && value != null) {
                _statusList = value.ToString().Split(',');
                foreach (var _item in _statusList) {
                    string _str = _optionLst.Where(s => s.Key == _item).Select(s => s.Title).FirstOrDefault();
                    if (!string.IsNullOrEmpty(_str)) {
                        if (!string.IsNullOrEmpty(_statusStr)) {
                            _statusStr += ",";
                        }
                        _statusStr += _str;
                    }
                }            
            }
            return _statusStr;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            throw new Exception();
        }
    }
}
