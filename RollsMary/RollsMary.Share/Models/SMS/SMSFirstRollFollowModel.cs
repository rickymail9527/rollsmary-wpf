using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System;

namespace RollsMary.Share.Models.SMS {

    public class SMSFirstRollFollowModel {
        public string wAgentCode_Display { get; set; }

        public string wCompCName { get; set; }

        public string wCurrCode { get; set; }

        public decimal wRollingKey { get; set; }

        public DateTime wInDateTime { get; set; }

        public string wStatus { get; set; }

        private string _wRollingKeyStr;

        public string wRollingKeyStr {
            get {
                string _rtn = "";
                _rtn = Func.FormatAmtWithBillionString(Func.GetValueByBase(wRollingKey), "zh-TW", ConstantString.STR_AMT_FORMAT, 'Y');
                return _rtn;
            }
            set {
                _wRollingKeyStr = value;
            }
        }
    }
}