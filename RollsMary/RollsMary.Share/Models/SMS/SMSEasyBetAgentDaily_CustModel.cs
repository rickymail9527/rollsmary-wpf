namespace RollsMary.Share.Models.SMS {

    public class SMSEasyBetAgentDaily_CustModel {
        public string wAgentCodeIn { get; set; }
        public long wCustomerRid { get; set; }
        public string wTelbCustomerID { get; set; }
        public string wCustCName { get; set; }
        public string wCurrCode { get; set; }
        public decimal wTotWinLoss_Date { get; set; }
        public decimal wTotRolling_Date { get; set; }
        public decimal wTotWinLoss_Mth { get; set; }
        public decimal wTotRolling_Mth { get; set; }
    }
}