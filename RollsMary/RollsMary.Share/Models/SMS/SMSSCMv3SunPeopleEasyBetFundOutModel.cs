using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System;

namespace RollsMary.Share.Models.SMS {
    //R#56404, OP#25066, [SCM V3]SunPeople好E投訊息(退點)
    public class SMSSCMv3SunPeopleEasyBetFundOutModel {
        public long RowID { get; set; }

        public string wAgentCodeIn { get; set; }

        public string wLineGrpCompCName { get; set; }

        public string wAgentCode_Display { get; set; }

        public string wAgentCName { get; set; }

        public string wAgentNickName { get; set; }

        public string wAccountType { get; set; }

        public string wCRMAgentIdentity { get; set; }

        public string wAgentIdentityLstStr { get; set; }

        public decimal wFundOutAmount { get; set; }

        public string wFundOutCurrCode { get; set; }

        public decimal wFundOutPoint { get; set; }

        public string wWalletTotalBalStr { get; set; }

        public DateTime? wStartDt { get; set; }

        public string wStartDtStr {
            get {
                if (wStartDt == null)
                    return "";
                return Func.ConvertDateFormat(((DateTime)wStartDt), ConstantString.STR_DATEMINUTE, "Y");
            }
        }

        public DateTime? wPlayExitDt { get; set; }

        public string wPlayExitDtStr {
            get {
                if (wPlayExitDt == null)
                    return "";
                return Func.ConvertDateFormat(((DateTime)wPlayExitDt), ConstantString.STR_DATEMINUTE, "Y");
            }
        }

        public string wAgentFollowStr { get; set; }
    }
}
