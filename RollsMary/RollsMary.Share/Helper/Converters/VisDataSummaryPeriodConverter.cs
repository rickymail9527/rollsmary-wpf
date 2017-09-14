using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows;

namespace RollsMary.Share.Helper.Converters {
    /// <summary>
    /// UcDataSummaryByPeriodView專用，控制控件的顯示
    /// </summary>
    public sealed class VisDataSummaryPeriodConverter :System.Windows.Data.IValueConverter {
        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {

            if(value is List<AgentSummaryMonthModel>) {
                List<AgentSummaryMonthModel> _value = value as List<AgentSummaryMonthModel>;
                if(_value != null && _value.Count > 0) {
                    if(_value.First().type == "IOU") {
                        if(parameter.ToString().Contains("C")) {
                            return Visibility.Collapsed;
                        } else if(parameter.ToString().Contains("T")) {
                            return Visibility.Visible;
                        }
                    } else if(_value.First().type == "ROLLING") {
                        if(parameter.ToString().Contains("C")) {
                            if(_value.Where(s => s.wMonth == parameter.ToString().Substring(1)).ToList().Count == 0) {
                                return Visibility.Collapsed;
                            } else {
                                return Visibility.Visible;
                            }
                        } else if(parameter.ToString().Contains("T")) {
                            if(_value.Where(s => s.wMonth == parameter.ToString().Substring(1)).ToList().Count == 0) {
                                return Visibility.Visible;
                            } else {
                                return Visibility.Collapsed;
                            }
                        }
                    }

                }
            }
            if(parameter.ToString().Contains("C")) {
                return Visibility.Collapsed;
            } else {
                return Visibility.Visible;
            }
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            return value;
        }
    }
}
