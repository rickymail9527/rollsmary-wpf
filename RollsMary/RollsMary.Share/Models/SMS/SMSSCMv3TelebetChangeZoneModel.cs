using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System;

namespace RollsMary.Share.Models.SMS {
    //R#55695, OP#23490, 轉場的入場/離場SMS
    public class SMSSCMv3TelebetChangeZoneModel {
        public long RowID { get; set; }

        public char? wStatus { get; set; }

        public string wLineGrpCompCName { get; set; }

        public string wAgentCodeIn { get; set; }

        public string wAgentCode_Old { get; set; }

        public string wAgentCName { get; set; }

        public string wCustName { get; set; }

        public int wThisDateCageCount { get; set; }

        public string wCapitalRemarkStr { get; set; }

        public string wLastCageCapitalRemarkStr { get; set; }

        public string wCurrCode { get; set; }

        public string wLeaveRemarkStr { get; set; }

        public decimal wWinLoss { get; set; }

        public string wWinLossStr {
            get {
                if (wStartTime == null)
                    return "";
                string _upDown = "";
                if (wWinLoss > 0)
                    _upDown = "<wtxtWin>";
                else if (wWinLoss == 0)
                    _upDown = "<wtxtDraw>";
                else
                    _upDown = "<wtxtLoss>";

                return _upDown + Func.FormatAmtWithBillionString(Func.GetValueByBase(wWinLoss), "HKG", ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "") + " " + wCurrCode;
            }
        }


        public decimal wRolling { get; set; }

        public string wRollingStr {
            get {
                return Func.FormatAmtWithBillionString(Func.GetValueByBase(wRolling), "HKG", ConstantString.STR_AMT_FORMAT, 'Y') + " " + wCurrCode;
            }
        }

        public DateTime? wStartTime { get; set; }

        public string wStartTimeStr {
            get {
                if (wStartTime == null)
                    return "";
                return Func.ConvertDateFormat(((DateTime)wStartTime), ConstantString.STR_DATEMINUTE, "N");
            }
        }

        public DateTime? wEndTime { get; set; }

        public string wEndTimeStr {
            get {
                if (wEndTime == null)
                    return "";
                return Func.ConvertDateFormat(((DateTime)wEndTime), ConstantString.STR_DATEMINUTE, "N");
            }
        }

        public string wTelbCustomerNumID { get; set; }

        public int wCompNo { get; set; }
    }
}
