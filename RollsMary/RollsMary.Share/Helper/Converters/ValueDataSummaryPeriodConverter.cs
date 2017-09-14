using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Share.Helper.Converters {
    /// <summary>
    /// UcDataSummaryByPeriodView專用
    /// </summary>
    public class ValueDataSummaryPeriodConverter :System.Windows.Data.IValueConverter {
        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {

            if(value is List<AgentSummaryMonthModel>) {
                List<AgentSummaryMonthModel> _value = value as List<AgentSummaryMonthModel>;
                if(_value != null && _value.Count > 0) {
                    if(_value.First().type == "IOU") {
                        AgentSummaryMonthModel _result = _value.Where(s => s.wMonth == parameter.ToString()).FirstOrDefault();
                        if(_result == null) {
                            return "-";
                        } else {
                           return _result.wCnt.ToString();
                        }
                    } else if(_value.First().type == "ROLLING") {
                        return "-";
                    }

                }
            }
            return "-";

        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            return value;
        }
    }
}
