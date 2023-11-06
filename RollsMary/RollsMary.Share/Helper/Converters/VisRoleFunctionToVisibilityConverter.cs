using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {
    /// <summary>
    /// 查數易->有些Button會根據Agent Type來決定是否顯示，並且還要判斷權限.
    /// 即 (value = Visibility.Visible) && Has Role 才顯示
    /// </summary>
    public sealed class VisRoleFunctionToVisibilityConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value is Visibility) {
                Visibility _vis = (Visibility)value;
                if (_vis != Visibility.Visible) {
                    return _vis;
                }
                List<RoleFunctionModel> _roleList = LoginInfo.RoleFunctionList;

                if (parameter == null)
                    return Visibility.Collapsed;

                string[] _typeArr = parameter.ToString().Split('|');

                if (_typeArr.Count() == 0)
                    return Visibility.Collapsed;

                //Default ActionType Checking, ie. Any ActionType except "MENU"
                if (_typeArr.Count() == 1) {
                    if (_roleList.Where(q => q.wFunctionCd == parameter.ToString() && q.wActionType != "MENU").Any())
                        return Visibility.Visible;
                    else
                        return Visibility.Collapsed;
                }

                //Custom ActionType Checking
                if (_roleList.Where(q => q.wFunctionCd == _typeArr[0] && _typeArr.Contains(q.wActionType)).Any())
                    return Visibility.Visible;
                else
                    return Visibility.Collapsed;
            } else
                return Visibility.Collapsed;
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            return value;
        }
    }
}