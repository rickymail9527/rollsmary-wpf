using System;

namespace RollsMary.Base.Model.Messages {

    public class PrintPreviewMarkerMessage : PrintMessageBase {
        public string wReturnType { get; set; }
        public string wIOUType { get; set; }
        public string wIOUContractNo { get; set; }
        public string wCashIOUContractNo { get; set; }
        public string wTranType { get; set; }
        public string wRefNo { get; set; }
        public string wIDNo { get; set; }
        public string wBorrower { get; set; }
        public decimal wAmount { get; set; }
        public decimal wPenaltyRtnAmountHKD { get; set; }
        public DateTime wCurDateTime { get; set; }
        public string wRemark { get; set; }
        public string wAgentStaff { get; set; }
        public string wAgentCodeIn { get; set; }
        public long DataRowID { get; set; }
        public string wCompCName_IOU { get; set; }
    }
}