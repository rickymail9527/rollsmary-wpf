using System;

namespace RollsMary.Share.Models.SMS {

    public class SMSExpenseModel {
        public string wAccountType { get; set; }

        public int wAgentCardType { get; set; }

        public string wLastNumber { get; set; }

        public DateTime wSaveDateTime { get; set; }

        public string wCurrCode { get; set; }

        public decimal wAmtValue { get; set; }

        public string wShopName { get; set; }

        /*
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
        }*/
    }
}