using RollsMary.Share.Resources;
using System;
using System.Globalization;
using System.Linq;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {
    public class AverageValue10KNoLangConverter : IValueConverter {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value is CollectionViewGroup) {
                CollectionViewGroup _data = value as CollectionViewGroup;
                if (_data == null)
                    return "0";

                decimal _verage = 0;
                if (_data.ItemCount > 0) {
                    _verage = SumValue(_data, Get_Column(_data, parameter.ToString())) / _data.ItemCount;
                } else
                    _verage = 0;

                if (_verage == 0.0000M)
                    return string.Format("{0}", "0");

                return string.Format("{0}", string.Format(Global.Constants.ConstantString.STR_AMT_FORMAT_SMS, new Amount10kConvertor().Convert(_verage, targetType, null, culture)));
            } else {
                return "0";
            }
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            throw new System.NotImplementedException();
        }

        #region Function

        private System.Reflection.PropertyInfo Get_Column(CollectionViewGroup pdata, string pColumnName) {
            foreach (var item in pdata.Items) {
                if (item is CollectionViewGroup) {
                    return Get_Column(item as CollectionViewGroup, pColumnName);
                } else {
                    var _tp = from ps in pdata.Items[0].GetType().GetProperties()
                              where ps.Name == pColumnName
                              select ps;
                    return _tp.FirstOrDefault();
                }
            }
            return null;
        }

        private decimal SumValue(CollectionViewGroup pdata, System.Reflection.PropertyInfo pCol) {
            decimal sum = 0;

            foreach (var _item in pdata.Items) {
                if (_item is CollectionViewGroup) {
                    sum += SumValue(_item as CollectionViewGroup, pCol);
                } else {
                    if (pCol.GetValue(_item, null) != null) {
                        if (pCol.GetValue(_item, null) != null) {
                            sum += (decimal)pCol.GetValue(_item, null);
                        }
                    }
                }
            }
            return sum;
        }

        #endregion Function
    }
}
