using Newtonsoft.Json;
using RollsMary.Share.Models.Chart;
using System;
using System.Globalization;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class MultiValueBindingConverter : IMultiValueConverter {

        public object Convert(object[] values, Type targetType, object parameter, CultureInfo culture) {
            if (values == null || values.Length <= 0) {
                return string.Empty;
            }
            if (parameter != null) {
                if (parameter.ToString() == "ChartXYBarLable_wWidth") {
                    ChartXYBarDisplayModel _xyBarDisplay = JsonConvert.DeserializeObject<ChartXYBarDisplayModel>(values[0].ToString());
                    int _wBarValue = 0;
                    int _wBar2Value = 0;
                    int _wLength = 0;
                    if (_xyBarDisplay != null) {
                        //_wBarValue = _xyBarDisplay.wBarValue > _xyBarDisplay.wBar2Value ? _xyBarDisplay.wBar2Value : _xyBarDisplay.wBarValue;
                        //_wBar2Value = _xyBarDisplay.wBarValue < _xyBarDisplay.wBar2Value ? _xyBarDisplay.wBar2Value : _xyBarDisplay.wBarValue;
                        _wLength = _xyBarDisplay.wBarDesc.Length;
                    }

                    int _wFontSize = 0;
                    int.TryParse(values[1].ToString(), out _wFontSize);

                    int _wTotalWidth = 0;
                    int.TryParse(values[2].ToString(), out _wTotalWidth);

                    int _wRangeMaxValue = 0;
                    int.TryParse(values[3].ToString(), out _wRangeMaxValue);

                    if (_wFontSize > 0 && _wTotalWidth > 0) {
                        return (int)((_wRangeMaxValue - _wBarValue) == 0 ? (_wTotalWidth - _wFontSize * _wLength) : ((_wTotalWidth / (_wRangeMaxValue - _wBarValue)) * _wBar2Value - _wFontSize * _wLength));
                    }




                }
            }
            return values.Clone();
        }

        public object[] ConvertBack(object value, Type[] targetTypes, object parameter, CultureInfo culture) {
            string[] splitValues = ((string)value).Split(' ');
            return splitValues;
        }
    }
}