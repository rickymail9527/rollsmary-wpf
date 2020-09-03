using System;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Share.Models.SMS {

    public class SMSOutStoreLimitModel {
        public string wAgentCodeIn { get; set; }

        public string wAgentCode { get; set; }



        private string __wAgentCName;
        public string wAgentCName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentCName);
            }
            set {
                __wAgentCName = value;
            }
        }



        private string __wAgentEName;
        public string wAgentEName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentEName);
            }
            set {
                __wAgentEName = value;
            }
        }

        public string wToAgentCodeIn { get; set; }

        public string wToAgentCode { get; set; }



        private string __wToAgentCName;
        public string wToAgentCName {
            get {
                return Utils.GetSMSMaskClientName(__wToAgentCName);
            }
            set {
                __wToAgentCName = value;
            }
        }


        private string __wToAgentEName;
        public string wToAgentEName {
            get {
                return Utils.GetSMSMaskClientName(__wToAgentEName);
            }
            set {
                __wToAgentEName = value;
            }
        }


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