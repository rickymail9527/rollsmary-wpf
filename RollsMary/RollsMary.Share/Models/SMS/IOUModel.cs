namespace RollsMary.Share.Models.SMS {

    public class IOUModel {
        public long RowID { get; set; }

        public string wCompLocation { get; set; }

        public string wCompLocationGrp { get; set; }

        public int wCompNo { get; set; }

        public string wCageCodeIn { get; set; }

        public System.DateTime wDate { get; set; }

        public System.DateTime wCurDateTime { get; set; }

        public char wShift { get; set; }

        public char wCounter { get; set; }

        public string wTranType { get; set; }

        public string wIOUType { get; set; }

        public string wAgentCodeIn { get; set; }

        public string wAgentCodeInRoll { get; set; }

        public string wAgentStaff { get; set; }

         private string __wBorrower;

        public string wBorrower {
            get {
                return Utils.GetSMSMaskClientName(__wBorrower);
            }
            set {
                __wBorrower = value;
            }
        }

        public System.Nullable<System.DateTime> wOrgDate { get; set; }

        public string wRefNo { get; set; }

        public string wCurrCode { get; set; }

        public System.Nullable<decimal> wFxRate { get; set; }

        public System.Nullable<decimal> wAmount { get; set; }

        public System.Nullable<decimal> wAmountHKD { get; set; }

        public int wCreditDay { get; set; }

        public System.Nullable<decimal> wPenaltyRate { get; set; }

        public string wRemark { get; set; }

        public string wGuarantorCodeIn { get; set; }

        public string wChqCodeIn { get; set; }

        public char wStatus { get; set; }

        public System.Nullable<System.DateTime> wLastSettleDate { get; set; }

        public string wReturnType { get; set; }

        public System.Nullable<decimal> wTotSetAmt { get; set; }

        public System.Nullable<decimal> wTotSetAmtHKD { get; set; }

        public string wReferRID { get; set; }

        public string wPeriodCodeIn { get; set; }

        public System.Nullable<long> wUpdBy { get; set; }

        public System.Nullable<System.DateTime> wUpdDt { get; set; }

        public System.Nullable<long> wAuthBy { get; set; }

        public string wConditionType { get; set; }

        public System.Nullable<long> wVoidRid { get; set; }

        public char wIsVoid { get; set; }

        public System.Nullable<decimal> wCageTotal { get; set; }

        public System.Nullable<decimal> wGroupTotal { get; set; }

        public System.Nullable<decimal> wGroupAllTotal { get; set; }

        public System.Nullable<int> wSettleCompNo { get; set; }

        public string wSPIOURefNo { get; set; }

        public string wToken { get; set; }

        public System.Nullable<System.DateTime> wCheckOutDateTime { get; set; }

        public string wAgentCodeRoll { get; set; }

        public string wAgentCode_OldRoll { get; set; }

        public string wAgentCode_SrcRoll { get; set; }

        public string wAgentCNameRoll { get; set; }

        public string wCompCName { get; set; }

        public string wCompShortName { get; set; }

        public System.Nullable<decimal> wPendingAmount { get; set; }

        public System.Nullable<decimal> wPendingAmountHKD { get; set; }

        public string wAgentCode { get; set; }

        public string wAgentCode_Old { get; set; }

        public string wAgentCode_Src { get; set; }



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

        public string wAgentCode_Display { get; set; }

        public string wUpLvlAgentCodeIn { get; set; }

        public string wAllLevelAgentCodeIn { get; set; }

        public string wLineGrp { get; set; }

        public string wViewGrp { get; set; }

        public string wGuarantorCode { get; set; }

        public string wGuarantorCode_Old { get; set; }

        public string wGuarantorCode_Src { get; set; }

        public string wGuarantorCName { get; set; }

        public string wGuarantorEName { get; set; }

        public string wUserName { get; set; }

        public string wUsrID { get; set; }

        public System.Nullable<decimal> wAgentSelfTotalAmount { get; set; }

        public System.Nullable<decimal> wAgentSelfTotalAmountHKD { get; set; }

        public string wSMSSelected { get; set; }

        public System.Nullable<long> wCustomerRowID { get; set; }

        public string wAuthUsrID { get; set; }

        public string wAuthCName { get; set; }

        public string wIDNo { get; set; }

        public System.Nullable<decimal> wPenaltyAmount { get; set; }

        public System.Nullable<decimal> wPenaltyRtnAmount { get; set; }

        public System.Nullable<long> wPenaltyRtnRid { get; set; }

        public System.Nullable<decimal> wPenaltyAmountHKD { get; set; }

        public System.Nullable<decimal> wPenaltyRtnAmountHKD { get; set; }

        public string wBadDebt { get; set; }

        public string wIOUContractNo { get; set; }

        public string wIOUContractNoAgentCodeIn { get; set; }

        public string wCashIOUContractNo { get; set; }

        public string wBPlayRefNo { get; set; }

        public string wFBPlayRefNo { get; set; }

        public string wTelbSessionID { get; set; }
    }
}