using System;

namespace RollsMary.Share.Models.SMS {
    public class SMSTelebetAgentWalletModel {
        public long RowID { get; set; }

        public string wAgentCodeIn { get; set; }

        public string wLineGrpCompCName { get; set; }

        public string wAgentCode_Display { get; set; }



        private string __wAgentCName;
        public string wAgentCName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentCName);
            }
            set {
                __wAgentCName = value;
            }
        }

        public string wTranType { get; set; }

        public decimal wAmount { get; set; }

        public string wCurrCode { get; set; }

        public string wRemark { get; set; }

        public string wWalletBalStr { get; set; }

        public string wUpdByCName { get; set; }

        public string wAuthByCName { get; set; }
        public string wUpdByUsrId { get; set; }
        public string wAuthByUsrId { get; set; }

        public DateTime wUpdDt { get; set; }

        public decimal wRealAmount { get; set; }

        public string wWalletTotalBalStr { get; set; }
        public string wRatioStr { get; set; }
    }
}
