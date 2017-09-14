using System;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {
    /**此converter 已经修改为 StatusToStrConverter**/


    //public class StatusStrConverter : IValueConverter {
    //    public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
    //        string _statusStr = "";
    //        if (value is Option) _statusStr = ((Option)value).Key;
    //        else if (value != null) _statusStr = value.ToString();

    //        if (_statusStr == null || value == null) return "[ignore]";

    //        List<Option> _statusLst = parameter as List<Option>;
    //        if (_statusLst != null) {
    //            foreach (Option _status in _statusLst) {
    //                if (_status.Key == _statusStr)
    //                    return (value is Option) ? _statusStr : (object)_status.Title;
    //            }
    //        }
    //        return (value is string) ? (object)_statusLst[0].Title : _statusStr;
    //    }

    //    public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
    //        if (value == null) return "";
    //        return (value is string) ? value : ((Option)value).Key;
    //    }
    //}
}
