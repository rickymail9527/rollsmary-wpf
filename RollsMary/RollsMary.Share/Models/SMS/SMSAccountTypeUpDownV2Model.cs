using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System;

namespace RollsMary.Share.Models.SMS {
    public class SMSAccountTypeUpDownV2Model {
        public string wAgentCodeIn { get; set; }

        public char? wSex { get; set; }

        public DateTime wToday { get; set; }

        public string wAgentCName { get; set; }

        public string wAgentCode { get; set; }

        public string wAgentCode_Old { get; set; }

        public string wAccountTypeName { get; set; }

        public char? wStatus { get; set; }

        public string wAccountTypeTo { get; set; }

        public string wFollowStaffCName { get; set; }

        public string wFollowStaffTel { get; set; }

        public string wWrittenLang { get; set; }

        public decimal wRolling { get; set; }

        public string wRollingStr {
            get {
                return Func.FormatAmtWithBillionString(Func.GetValueByBase(wRolling), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
            }
            set { wRollingStr = value; }
        }

        public decimal wRollingLeft { get; set; }

        public string wRollingLeftStr {
            get {
                return Func.FormatAmtWithBillionString(Func.GetValueByBase(wRollingLeft), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
            }
            set { wRollingLeftStr = value; }
        }

        public DateTime? wActionDt { get; set; }
    }
}
