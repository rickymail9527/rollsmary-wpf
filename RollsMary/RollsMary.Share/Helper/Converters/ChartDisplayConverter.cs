using Newtonsoft.Json;
using RollsMary.Share.Models.Chart;
using System;
using System.Globalization;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {
    /// <summary>
    /// 用于Chart的顯示Converter
    /// 因為Chart裡面的Text/Label不方便直接Binding某個屬性
    /// </summary>
    public class ChartDisplayConverter : IValueConverter {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {

            try {
                if (value == null || string.IsNullOrEmpty(value.ToString())) {
                    return string.Empty;
                }
                string _param = (parameter != null) ? parameter.ToString() : "";

                if (_param.StartsWith("ChartPie")) {
                    ChartPieDisplayModel _pieDisplay = JsonConvert.DeserializeObject<ChartPieDisplayModel>(value.ToString());
                    if (_param.EndsWith("wPointName")) {
                        return _pieDisplay.wPointName;
                    } else if (_param.EndsWith("wPointFirstName")) {
                        return _pieDisplay.wPointFirstName;
                    } else if (_param.EndsWith("wPointSecondName")) {
                        return _pieDisplay.wPointSecondName;
                    } else if (_param.EndsWith("wSubDesc")) {
                        return _pieDisplay.wSubDesc;
                    } else if (_param.EndsWith("wLastDesc")) {
                        return _pieDisplay.wLastDesc;
                    }
                } else if (_param.StartsWith("ChartXYBar")) {
                    ChartXYBarDisplayModel _xyBarDisplay = JsonConvert.DeserializeObject<ChartXYBarDisplayModel>(value.ToString());
                    if (_param.EndsWith("wBarDesc")) {
                        return _xyBarDisplay.wBarDesc;
                    } else if (_param.EndsWith("wArgumentDesc")) {
                        return _xyBarDisplay.wArgumentDesc;
                    }
                } else if (_param.StartsWith("ChartXYRankBar")) {
                    ChartXYRankBarDisplayModel _xyBarDisplay = JsonConvert.DeserializeObject<ChartXYRankBarDisplayModel>(value.ToString());
                    if (_param.EndsWith("wRank")) {
                        return _xyBarDisplay.wRank;
                    } else if (_param.EndsWith("wRankDisplay")) {
                        return _xyBarDisplay.wRankDisplay + "    ";
                    } else if (_param.EndsWith("wToolTipLine1")) {
                        return _xyBarDisplay.wToolTipLine1;
                    } else if (_param.EndsWith("wToolTipLine2")) {
                        return _xyBarDisplay.wToolTipLine2;
                    } else if (_param.EndsWith("wShowShare")) {
                        return _xyBarDisplay.wShowShare;
                    } else if (_param.EndsWith("wShowMarketLevelType")) {
                        return _xyBarDisplay.wShowMarketLevelType;
                    }
                } else if (_param.StartsWith("ChartXYExtBar_wBarDesc")) {
                    string _v = value.ToString();
                }


                return string.Empty;

            } catch (Exception ex) {

                return "";
            }
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            return value;
        }
    }

    public class ChartDisplayExtConverter : IMultiValueConverter {
        public object Convert(object[] value, Type targetType, object parameter, CultureInfo culture) {

            try {
                if (value == null) {
                    return string.Empty;
                }
                string _param = (parameter != null) ? parameter.ToString() : "";

                if (_param.StartsWith("ChartXYExtBar_wBarDesc")) {
                    string _v = value.ToString();
                }


                return string.Empty;

            } catch (Exception ex) {

                return "";
            }
        }

        public object[] ConvertBack(object value, Type[] targetTypes, object parameter, CultureInfo culture) {
            string[] splitValues = ((string)value).Split(' ');
            return splitValues;
        }
    }
}
