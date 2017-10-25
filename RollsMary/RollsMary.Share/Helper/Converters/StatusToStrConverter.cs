using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class StatusToStrConverter : IValueConverter {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            List<Option> _optionLst = parameter as List<Option>;
            if (_optionLst != null && value != null) {
                if (value is long?)
                    return _optionLst.Where(p => p.KeyID == (long?)value).Select(p => p.Title).FirstOrDefault() ?? string.Empty;
                else
                    return _optionLst.Where(p => p.Key == value.ToString()).Select(p => p.Title).FirstOrDefault() ?? string.Empty;
            }
            return string.Empty;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value == null) {
                return Binding.DoNothing;
            }
            return (value is string) ? value : ((Option)value).Key;
        }
    }

    public class GroupStatusToStrConverter : IValueConverter {
        public object GroupParameter { get; set; }

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            string _statusStr = "";
            List<Option> _optionLst = GroupParameter as List<Option> ?? parameter as List<Option>;
            if (_optionLst != null && value != null) {
                _statusStr = value.ToString();
                return _optionLst.Where(p => p.Key == _statusStr).Select(p => p.Title).FirstOrDefault() ?? string.Empty;
            }
            return "";
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            return (value is string) ? value : ((Option)value).Key;
        }
    }

    //public class StatusIDToStrConverter : IValueConverter {

    //    public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
    //        long? _statusID = null;


    //        List<Option> _optionLst = parameter as List<Option>;
    //        if (_optionLst != null && value != null) {
    //            _statusID = null;

    //            if (value != null) {
    //                _statusID = long.Parse(value.ToString());
    //            }
    //            return _optionLst.Where(p => p.KeyID == _statusID).Select(p => p.Title).FirstOrDefault() ?? string.Empty;
    //        }
    //        return "";
    //    }

    //    public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
    //        if (value == null) {
    //            return Binding.DoNothing;
    //        }
    //        return (value is string) ? value : ((Option)value).KeyID;
    //    }
    //}
}