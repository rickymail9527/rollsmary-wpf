using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Share.Models {
  public  class SysPeriodModel {
        public int RowID { get; set; }

        public string wPeriodCode { get; set; }

        public DateTime? wDateStart { get; set; }

        public DateTime? wDateEnd { get; set; }

        private string _DisplayCurrCode;
        public string DisplayCurrCode {
            get {
                return _DisplayCurrCode;
            }
            set {
                _DisplayCurrCode = value;
            }
        }

        public int wSysPeriod {
            get {
                int _sysPeriod = -1;
                if (!Int32.TryParse(wPeriodCode.Replace("curPeriod", ""), out _sysPeriod))
                    _sysPeriod = -1;
                return _sysPeriod;
            }
        }

        public PERIOD_TYPE wPeriodType {
            get {
                if (wSysPeriod > 0)
                    return PERIOD_TYPE.NUMBER;
                else if (wPeriodCode.Replace("curPeriod", "").ToUpper() == "MTH")
                    return PERIOD_TYPE.MTH;
                else if (wPeriodCode.Replace("curPeriod", "").ToUpper() == "YEAR")
                    return PERIOD_TYPE.YEAR;
                else
                    return PERIOD_TYPE.INVALID;
            }
        }

        public string wSysPeriodDesc {
            get {
                return (wPeriodCode ?? "").Replace("curPeriod", "")
                        + " ("
                        + ((wDateStart == null) ? "" : ((DateTime)wDateStart).ToString(ConstantString.STR_DATE_MONTH_AND_DAY))
                        + "-"
                        + ((wDateEnd == null) ? "" : ((DateTime)wDateEnd).ToString(ConstantString.STR_DATE_MONTH_AND_DAY))
                        + ")";
            }
        }
    }
}
