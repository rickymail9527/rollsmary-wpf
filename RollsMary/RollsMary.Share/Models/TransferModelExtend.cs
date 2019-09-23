namespace RollsMary.Share.Models {

    public class TransferModelExtend {
        /// <summary>
        /// Transfer Detail
        /// </summary>
        public EasybetDataModel wEasybetData { get; set; }

        public long wTelebetWalletRowID { get; set; }

        public string FlowCd { get; set; }

        public long TelebetTranDtlRowID { get; set; }

        public string ActionType { get; set; }

        public string FinancialTranType { get; set; }
        public long BPlayRefRowID { get; set; }
        public string BPlayRefNo { get; set; }
        public long PokerTranCentreRowID { get; set; }
        public string RecType { get; set; }
        public string IsFundInComplete { get; set; }
        public long RowID { get; set; }
        public string RefNo { get; set; }
        public string CardCode { get; set; }
    }

    public class EasybetDataModel {
        private long _wTelebetTranDtlRowID = 0;
        /// <summary>
        /// EasyBet FundIn Record RowID
        /// </summary>
        public long wTelebetTranDtlRowID { get { return _wTelebetTranDtlRowID; } set { _wTelebetTranDtlRowID = value; } }

    }
}