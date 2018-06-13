using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System;

namespace RollsMary.Share.Models.SMS {

    public class SMSRollingCashModel {
        public System.Nullable<long> RowID { get; set; }

        public System.Nullable<int> wCompNo { get; set; }

        public string wCageCodeIn { get; set; }

        public string wCageCName { get; set; }

        public string wCageEName { get; set; }

        public DateTime wRollDateTime { get; set; }

        public System.Nullable<decimal> wRolling { get; set; }

        public string wRemark { get; set; }

        public System.Nullable<long> wUpdBy { get; set; }

        public System.Nullable<System.DateTime> wUpdDt { get; set; }

        public string wAgentcodeIn { get; set; }

        public string wUsrId { get; set; }

        public string wUsrCName { get; set; }

        public string wAgentLine { get; set; }

        public string wCName { get; set; }

        public string wEName { get; set; }

        public string wAgentCode_Display { get; set; }

        public System.Nullable<decimal> wRollingCashAmt { get; set; }

        public System.Nullable<decimal> wRollingCashRtnAmt { get; set; }

        public string wCurrCode { get; set; }

        public string wBPlayRefNo { get; set; }

        public string wBPlayAgentPortionStr { get; set; }

        public string wBPlayCompAgentPortionStr { get; set; }

        private string _wRollingCashAmtRtnStr { get; set; }

        public string wRollingCashAmtRtnStr {
            get {
                string _rtn = "";
                //_rtn = Func.FormatAmtWithBillionString(Func.GetValueByBase(wRollingCashRtnAmt), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
                _rtn = "-" + Func.FormatAmtWithBillionString(Func.GetValueByBase(wRollingCashRtnAmt), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
                return _rtn;
            }
            set {
                _wRollingCashAmtRtnStr = value;
            }
        }

        private string _wRollingCashAmtStr;

        public string wRollingCashAmtStr {
            get {
                string _rtn = "";
                _rtn = Func.FormatAmtWithBillionString(Func.GetValueByBase(wRollingCashAmt), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
                return _rtn;
            }
            set {
                _wRollingCashAmtStr = value;
            }
        }

        public string wWrittenLang { get; set; }

        public string wTelbCustCName { get; set; }

        public string wHasIOU { get; set; }

        public decimal wOutStandingAmt { get; set; }
    }
}