using RollsMary.Share.Resources;
using System;
using System.Globalization;
using System.Linq;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class SumValue10KConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value is CollectionViewGroup) {
                CollectionViewGroup _data = value as CollectionViewGroup;
                if (_data == null)
                    return "0";

                decimal _sum = 0;
                if (_data.ItemCount > 0) {
                    _sum = SumValue(_data, Get_Column(_data, parameter.ToString()));
                }
                else
                    _sum = 0;

                if (_sum == 0.0000M)
                    return string.Format("{0}{1}", "0", Lang.global_txtTenk);

                return string.Format("{0}{1}", string.Format(Global.Constants.ConstantString.STR_NUM_FORMAT, new Amount10kConvertor().Convert(_sum, targetType, null, culture)), Lang.global_txtTenk);
            }
            else {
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
                }
                else {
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
                }
                else {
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