using System;
using System.Collections.Generic;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class CRMMultiLookupConverter : IValueConverter {
        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value == null || parameter == null) return string.Empty;

            string _value = value.ToString().Trim();
            List<string> _valLst = new List<string>();
            string _parameter = parameter.ToString().Trim();

            foreach (string _item in _value.Split(',')) {
                Models.mCRMLookupModel result = Global.SysInfo.mCRMDBLookup.Find(v => v.wCode.Equals(_item) && v.wType.Equals(_parameter));

                if (result != null)
                    _valLst.Add(result.wTitle);
            }

            if (_valLst != null)
                return string.Join(", ", _valLst);
            else
                return string.Empty;
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value is string && !string.IsNullOrEmpty(value.ToString()) && parameter is string && !string.IsNullOrEmpty(parameter.ToString())) {

                string _value = value.ToString().Trim();
                List<string> _valLst = new List<string>();
                string _parameter = parameter.ToString().Trim();

                foreach (string _item in _value.Split(',')) {
                    Models.mCRMLookupModel result = Share.Global.SysInfo.mCRMDBLookup.Find(v => v.wTitle.Equals(_item) && v.wType.Equals(_parameter));

                    if (result != null)
                        _valLst.Add(result.wCode);
                }

                if (_valLst != null)
                    return string.Join(", ", _valLst);
                else
                    return string.Empty;
            }
            return string.Empty;
        }
    }
}