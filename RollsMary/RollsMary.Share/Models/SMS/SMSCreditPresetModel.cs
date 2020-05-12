using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System;

namespace RollsMary.Share.Models.SMS {

    public class SMSCreditPresetModel {
        public long RowID { get; set; }

        public string wAgentCodeIn { get; set; }
        public string wAgentCode { get; set; }
        public string wAgentCode_Display { get; set; }

        private string __wAgentCName = "";

        public string wAgentCName {
            get {
                return wAgentCode + " " + ((wWrittenLang == "HKG" || wEName == "") ? wCName : wEName);
            }
        }

        public string wCName { get; set; }

        public string wEName { get; set; }

        public string wCageCName { get; set; }

        public System.Nullable<decimal> wCreditCapitalAmt { get; set; }

        public System.Nullable<decimal> wCreditCapitalAmt_Org { get; set; }

        private string __wCreditAmtStr = "";

        public string wCreditAmtStr {
            get {
                string _rtn = "";
                decimal _fromCreditAmt = decimal.Zero;
                decimal _toCreditAmt = decimal.Zero;
                if (wStatus == "C") {
                    _fromCreditAmt = wCreditCapitalAmt ?? 0;
                    _toCreditAmt = 0;
                } else {
                    _fromCreditAmt = 0;
                    _toCreditAmt = wCreditCapitalAmt ?? 0;
                }

                _rtn = Func.ConvertSMSDataAmt(_fromCreditAmt, _toCreditAmt, "wCreditAmt", "", "", wWrittenLang) + " " + wCurrCodeDisplay;
                return _rtn;
            }
            set { __wCreditAmtStr = value; }
        }

        public string wRemark { get; set; }

        public string wStatus { get; set; }

        public DateTime wUpdDt { get; set; }

        public string wUpdByCName { get; set; }

        public string wUsrID { get; set; }

        public string wCurrCodeCName { get; set; }

        public string wCurrCodeDisplay { get; private set; }

        public string _wCurrCode { get; set; }
        public string wCurrCode { get { return _wCurrCode; } set { _wCurrCode = value; wCurrCodeDisplay = _wCurrCode?.ToSMSLvl3Tag(); } }
        public string wWrittenLang { get; set; }
        public string wAgentLine { get; set; }
        public string wAuthByUsrId { get; set; }
        public string wAuthByCName { get; set; }

        public DateTime wCreditStartDate { get; set; }
        public DateTime wCreditEndDate { get; set; }

        private string __wDateRangeStr = "";
        public string wDateRangeStr {
            get {
                string _rtn;

                if (wWrittenLang.Equals(LangList.jp_JP.ToString()))
                    _rtn = wCreditStartDate.ToString(ConstantString.STR_DATE) + " <wtxtFr> " + wCreditEndDate.ToString(ConstantString.STR_DATE) + " <wtxtTo>";
                else
                    _rtn = wCreditStartDate.ToString(ConstantString.STR_DATE) + " <wtxtTo> " + wCreditEndDate.ToString(ConstantString.STR_DATE);
                return _rtn;
            }
            set { __wDateRangeStr = value; }
        }
    }
}