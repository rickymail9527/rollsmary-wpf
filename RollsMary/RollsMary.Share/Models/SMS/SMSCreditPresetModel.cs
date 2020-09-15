using System;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;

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

        private string __wCName;
        public string wCName {
            get {
                return Utils.GetSMSMaskClientName(__wCName);
            }
            set {
                __wCName = value;
            }
        }

        private string __wEName;
        public string wEName {
            get {
                return Utils.GetSMSMaskClientName(__wEName);
            }
            set {
                __wEName = value;
            }
        }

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

                _rtn = Func.ConvertSMSDataAmt(_fromCreditAmt, _toCreditAmt, "wCreditAmt", "", "", wWrittenLang) + " " + wCurrCode;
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

        public string wCurrCode { get; set; }
        public string wWrittenLang { get; set; }
        public string wAgentLine { get; set; }
        public string wAuthByUsrId { get; set; }
        public string wAuthByCName { get; set; }

        public DateTime wCreditStartDate { get; set; }
        public DateTime wCreditEndDate { get; set; }

        private string __wDateRangeStr = "";
        public string wDateRangeStr {
            get {
                string _rtn = "";
                _rtn = wCreditStartDate.ToString(ConstantString.STR_DATE) + " <wtxtTo> " + wCreditEndDate.ToString(ConstantString.STR_DATE);
                return _rtn;
            }
            set { __wDateRangeStr = value; }
        }
    }
}