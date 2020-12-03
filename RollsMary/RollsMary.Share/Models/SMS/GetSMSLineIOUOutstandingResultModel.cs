namespace RollsMary.Share.Models.SMS {

    public class GetSMSLineIOUOutstandingResultModel {
        public string wAgentCode { get; set; }

        public string wGroupNo { get; set; }

        public string wAgentNo { get; set; }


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


        public System.Nullable<char> wIsShareGrp { get; set; }

        public System.Nullable<char> wSmsSingleRoom { get; set; }

        public string wLineGrp { get; set; }

        public string wAgentCodeIn { get; set; }

        public string wGroupType { get; set; }

        public System.Nullable<int> wAgentLevel { get; set; }

        public string wAgentCode_Display { get; set; }

        public char wRollSMSUnderAgent { get; set; }

        public string wWrittenLang { get; set; }

        public string wCurrCode { get; set; }

        public string wLocationGrp { get; set; }

        public string wLocationCName { get; set; }

        public string wLocationEName { get; set; }

        public string wIOUType { get; set; }

        public string wType { get; set; }

        public decimal wIOUPenalty { get; set; }

        public decimal wIOULocalOutstandingSole { get; set; }

        public decimal wIOULocalOutstandingSoleLine { get; set; }

        public decimal wIOULocalOutstandingAgent { get; set; }

        public decimal wIOUGlobalOutstandingHKDSole { get; set; }

        public decimal wIOUMacauOutstandingHKDSole { get; set; }

        public decimal wIOUMacauOutstandingHKDSoleLine { get; set; }

        public decimal wIOUMacauOutstandingHKDAgent { get; set; }

        public decimal wIOUForeignOutstandingHKDSole { get; set; }

        public System.Nullable<decimal> wIOUForeignOutstandingHKDSoleLine { get; set; }

        public decimal wIOUForeignOutstandingHKDAgent { get; set; }

        public decimal wIOULocalOutstanding { get; set; }

        public decimal wIOUGlobalOutstandingHKD { get; set; }

        public decimal wIOUMacauOutstandingHKD { get; set; }

        public decimal wIOUForeignOutstandingHKD { get; set; }

        public decimal wIOULocalOutstandingCashSole { get; set; }

        public decimal wIOUGlobalOutstandingCashHKDSole { get; set; }

        public System.Nullable<decimal> wIOUGlobalOutstandingCashHKDSoleLine { get; set; }

        public decimal wIOUGlobalOutstandingCashHKDAgent { get; set; }

        public decimal wIOULocalOutstandingCash { get; set; }

        public decimal wIOUGlobalOutstandingCashHKD { get; set; }

        public decimal wSIOULocalOutstandingYellowSole { get; set; }

        public decimal wSIOUGlobalOutstandingYellowHKDSole { get; set; }

        public System.Nullable<decimal> wSIOUGlobalOutstandingYellowHKDSoleLine { get; set; }

        public decimal wSIOUGlobalOutstandingYellowHKDAgent { get; set; }

        public decimal wSIOULocalOutstandingYellow { get; set; }

        public decimal wSIOUGlobalOutstandingYellowHKD { get; set; }

        public decimal wSIOULocalOutstandingForeignSole { get; set; }

        public decimal wSIOUGlobalOutstandingForeignHKDSole { get; set; }

        public System.Nullable<decimal> wSIOUGlobalOutstandingForeignHKDSoleLine { get; set; }

        public decimal wSIOUGlobalOutstandingForeignHKDAgent { get; set; }

        public decimal wSIOULocalOutstandingForeign { get; set; }

        public decimal wSIOUGlobalOutstandingForeignHKD { get; set; }

        public decimal wFreezeAmtSole { get; set; }

        public decimal wFreezeGlobalAmtSole { get; set; }

        public decimal wFreezeAmtHKDSole { get; set; }

        public decimal wFreezeGlobalAmtHKDSole { get; set; }

        public decimal wFreezeAmt { get; set; }

        public decimal wFreezeGlobalAmt { get; set; }

        public decimal wFreezeAmtHKD { get; set; }

        public decimal wFreezeGlobalAmtHKD { get; set; }

        public decimal wFreezeAmtAgent { get; set; }

        public decimal wFreezeGlobalAmtAgent { get; set; }

        public decimal wFreezeAmtHKDAgent { get; set; }

        public decimal wFreezeGlobalAmtHKDAgent { get; set; }

        public decimal wFreezeAmtSoleLine { get; set; }

        public decimal wFreezeGlobalAmtSoleLine { get; set; }

        public decimal wFreezeAmtHKDSoleLine { get; set; }

        public decimal wFreezeGlobalAmtHKDSoleLine { get; set; }

        public string wIOULocalOutstandingSoleStr { get; set; }

        public string wIOULocalOutstandingAgentStr { get; set; }

        public string wIOULocalOutstandingStr { get; set; }

        public string wBPlayRefNo { get; set; }

        public string wBPlayAgentPortionStr { get; set; }

        public string wBPlayCompAgentPortionStr { get; set; }

        public string wBPlayIsSecretPlay { get; set; }

        public string wRemark { get; set; }
    }
}