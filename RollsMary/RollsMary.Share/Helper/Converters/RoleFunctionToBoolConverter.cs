using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public sealed class RoleFunctionToBoolConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value is List<RoleFunctionModel>) {
                List<RoleFunctionModel> _roleList = value as List<RoleFunctionModel>;

                if (parameter == null)
                    return false;

                string[] _typeArr = parameter.ToString().Split('|');

                if (_typeArr.Count() == 0)
                    return false;

                //Default ActionType Checking, ie. Any ActionType except "MENU"
                if(_typeArr.Count() == 1) {
                    if (_roleList.Where(q => q.wFunctionCd == parameter.ToString() && q.wActionType != "MENU").Any())
                        return true;
                    else
                        return false;
                }

                //Custom ActionType Checking
                if (_roleList.Where(q => q.wFunctionCd == _typeArr[0] && _typeArr.Contains(q.wActionType)).Any())
                    return true;
                else
                    return false;
            }
            else
                return false;
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            return value;
        }
    }
}