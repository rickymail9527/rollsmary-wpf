using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;

namespace RollsMary.Share.Models.SMS {

    public class SMSEasyBetAgentDailyModel {
        public string wAgentCodeIn { get; set; }
        public string wTotFundInOutAmt_Date_Str { get; set; }
        public string wTotFundInOutAmt_Mth_Str { get; set; }
        public int wTotCustBetCnt { get; set; }
        public int wTotCustFundInCnt { get; set; }
        public string wWrittenLang { get; set; }
        public DateTime wDate { get; set; }
        public string wCurrCode {
            get { return "CNY"; }
        }
        public List<SMSEasyBetAgentDaily_CustModel> wCustLst { get; set; }
        public string wCustDetailStr {
            get {
                string _rtn = "";

                if (wCustLst == null)
                    return _rtn;

                int _i = 1;
                foreach (var _cust in wCustLst) {
                    _rtn = _rtn + Environment.NewLine + "客人：" + _cust.wTelbCustomerID + " " + _cust.wCustCName + Environment.NewLine +
                    "本日上下數： " + ((_cust.wTotWinLoss_Date > 0) ? "上" : ((_cust.wTotWinLoss_Date < 0) ? "下" : "")) + (Func.FormatAmtWithBillionString(Func.GetValueByBase(_cust.wTotWinLoss_Date), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "") + " " + _cust.wCurrCode) + Environment.NewLine +
                    "本月上下數： " + ((_cust.wTotWinLoss_Mth > 0) ? "上" : ((_cust.wTotWinLoss_Mth < 0) ? "下" : "")) + (Func.FormatAmtWithBillionString(Func.GetValueByBase(_cust.wTotWinLoss_Mth), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "") + " " + _cust.wCurrCode) + Environment.NewLine +
                    "本日轉碼數： " + (Func.FormatAmtWithBillionString(Func.GetValueByBase(_cust.wTotRolling_Date), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "") + " " + _cust.wCurrCode) + Environment.NewLine +
                    "本月轉碼數： " + (Func.FormatAmtWithBillionString(Func.GetValueByBase(_cust.wTotRolling_Mth), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "") + " " + _cust.wCurrCode) + Environment.NewLine;
                }

                return _rtn;
            }
            set { wCustDetailStr = value; }
        }
    }
}