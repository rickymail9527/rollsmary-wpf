namespace RollsMary.Base.Model.Messages {

    public class PrintPreviewMarker_AustMessage : PrintMessageBase {
        public string wIOUType { get; set; }
        public string wIOUContractNo { get; set; }
        public string wCashIOUContractNo { get; set; }
        public string wTranType { get; set; }
        public decimal? wAmount { get; set; }
        public decimal? wPenaltyRtnAmountHKD { get; set; }
        public decimal wPenaltyRtnAmount { get; set; }
        public string wReturnType { get; set; }
        public string wRemark { get; set; }
        public bool w__isIOURefNo_AutoGen { get; set; }
        public string w__isEnablePrintContractNo { get; set; }
        public string w__isEnableContractNo { get; set; }
    }
}