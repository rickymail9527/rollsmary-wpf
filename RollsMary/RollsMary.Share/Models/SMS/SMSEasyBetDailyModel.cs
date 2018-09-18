using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Models.SMS {
    public class SMSEasyBetDailyModel {
        public DateTime wDate { get; set; }

        public List<SMSEasyBetDaily_TypeModel> wResultLst { get; set; }

        public string wDetailStr {
            get {
                string _rtn = "";

                if (wResultLst.Count == 0)
                    return _rtn;

                foreach (var r in wResultLst.OrderByDescending(r => r.wType)) {
                    if (r.wType != "ALL") {
                        _rtn = _rtn + Environment.NewLine + ((r.wType == "ZeroRatio") ? "零佔" : (r.wType == "HalfRatio") ? "半佔" : (r.wType == "FullRatio") ? "全佔" : (r.wType == "HasSeat") ? "夾注" : "");
                    }

                    if (r.wType != "HasSeat") {
                        _rtn = _rtn + Environment.NewLine + ((r.wType == "ALL") ? "全日累計上下數" : "本日上下數") + "： " + ((r.wTotWinLoss_Date > 0) ? "上" : ((r.wTotWinLoss_Date < 0) ? "下" : "")) + Math.Abs(r.wTotWinLoss_Date).ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtTenK>" + Environment.NewLine +
                        ((r.wType == "ALL") ? "全月累計上下數" : "本月累上下數") + "： " + ((r.wTotWinLoss_Month > 0) ? "上" : ((r.wTotWinLoss_Month < 0) ? "下" : "")) + Math.Abs(r.wTotWinLoss_Month).ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtTenK>" + Environment.NewLine +
                        ((r.wType == "ALL") ? "全日轉碼" : "本日累轉碼") + "： " + r.wTotRolling_Date.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtTenK>" + Environment.NewLine +
                        ((r.wType == "ALL") ? "全月累轉碼" : "本月累轉碼") + "： " + r.wTotRolling_Month.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtTenK>" + Environment.NewLine +
                        ((r.wType == "ALL") ? "全日總投注人數" : "本日投注戶口數") + "： " + r.wBetCnt + Environment.NewLine +
                        ((r.wType == "ALL") ? "全日買點人數" : "本日買點人數") + "： " + r.wFundInCnt + Environment.NewLine +
                        ((r.wType == "ALL") ? "全日客人買賣點金額" : "本日客人買賣點金額") + "： " + r.wTotFundInOutAmt_Date.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtTenK>" + Environment.NewLine +
                        "本月累計買賣點金額： " + r.wTotFundInOutAmt_Month.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtTenK>" + Environment.NewLine +
                        "籌碼點數餘額： " + r.wTotTableCheckOutAmt.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtTenK>" + Environment.NewLine;
                    }
                    else {
                        _rtn = _rtn + Environment.NewLine + "全日累計上下數：" + ((r.wTotWinLoss_Date > 0) ? "上" : ((r.wTotWinLoss_Date < 0) ? "下" : "")) + Math.Abs(r.wTotWinLoss_Date).ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtTenK>" + Environment.NewLine +
                        "全月累計上下數：" + ((r.wTotWinLoss_Month > 0) ? "上" : ((r.wTotWinLoss_Month < 0) ? "下" : "")) + Math.Abs(r.wTotWinLoss_Month).ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtTenK>" + Environment.NewLine +
                        "全日累計投注額：" + r.wTotRolling_Date.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtTenK>" + Environment.NewLine +
                        "全月累計投注額：" + r.wTotRolling_Month.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtTenK>" + Environment.NewLine +
                        "全日總投注次數：" + r.wBetCnt + Environment.NewLine +
                        "全日總人數：" + r.wFundInCnt + Environment.NewLine;
                    }
                    
                }

                return _rtn;
            }
            set { wDetailStr = value; }
        }
    }
}
