using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System;

namespace RollsMary.Share.Models.SMS {

    public class SMSOutStoreLimitModel {
        public string wAgentCodeIn { get; set; }

        public string wAgentCode { get; set; }

        public string wAgentCName { get; set; }

        public string wAgentEName { get; set; }

        public string wToAgentCodeIn { get; set; }

        public string wToAgentCode { get; set; }

        public string wToAgentCName { get; set; }

        public string wToAgentEName { get; set; }

        public string wTranType { get; set; }

        public string wResult { get; set; }

        public decimal wStoreAmt { get; set; }

        public Nullable<long> wUpdBy { get; set; }

        public string wUpdByCName { get; set; }

        public Nullable<DateTime> wUpdDt { get; set; }

        public string wUsrId { get; set; }

        public string wAuthByCName { get; set; }

        public string wAuthByUsrId { get; set; }

        public DateTime wCurDateTime { get; set; }

        public string wCurrCode { get; set; }

        public string wRemark { get; set; }

        public string wChipTranAmount {
            get {
                return Func.FormatAmtWithBillionString(Math.Abs(Func.GetValueByBase(wStoreAmt)), "zh-TW", ConstantString.STR_AMT_FORMAT, 'Y');
            }
            set { wChipTranAmount = value; }
        }
    }
}