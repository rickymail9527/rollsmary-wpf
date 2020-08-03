using System;

namespace RollsMary.Share.Models.SMS {
    /// <summary>
    /// 2018-07-09 OP#20113 好E投錢包SMS  -> 電投戶口錢包
    /// </summary>
    public class SMSTelebetWalletCustFundOutModel {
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


        public string wTelbCust_Display { get; set; }



        private string __wTelbCustCName;
        public string wTelbCustCName {
            get {
                return Utils.GetSMSMaskClientName(__wTelbCustCName, true);
            }
            set {
                __wTelbCustCName = value;
            }
        }

        public decimal wFundOutAmount { get; set; }
        public string wFundOutCurrCode { get; set; }

        public decimal wPoint { get; set; }

        public string wWalletTotalBalStr { get; set; }

        public string wUpdByCName { get; set; }

        public string wAuthByCName { get; set; }

        public DateTime wUpdDt { get; set; }

        public string wRatioStr { get; set; }

    }


}
