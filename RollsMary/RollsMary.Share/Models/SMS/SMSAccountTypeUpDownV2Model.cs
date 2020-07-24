using System;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Share.Models.SMS {
    public class SMSAccountTypeUpDownV2Model {
        public string wAgentCodeIn { get; set; }

        public char? wSex { get; set; }

        public DateTime wToday { get; set; }

        private string __wAgentCName;
        public string wAgentCName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentCName);
            }
            set {
                __wAgentCName = value;
            }
        }

        public string wAgentCode { get; set; }

        public string wAgentCode_Old { get; set; }

        public string wAccountTypeName { get; set; }

        public char? wStatus { get; set; }

        public string wAccountTypeTo { get; set; }

        public char? wIsExistVIPFollow { get; set; }

        public long? wVIPFollowStaffRid { get; set; }

        public string wVIPFollowStaffCName { get; set; }

        public string wVIPFollowStaffTel { get; set; }

        public char? wIsExistMDFollow { get; set; }

        public long? wMDFollowStaffRid { get; set; }

        public string wMDFollowStaffCName { get; set; }

        public string wMDFollowStaffTel { get; set; }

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
